/// Dove l'archiviatore scrive: una cartella del telefono o la cartella di
/// Drive della libreria.
///
/// Il motore ([Archiver]) lavora sempre su una cartella del telefono, una
/// per capitolo, come fa il server nella sua; la destinazione decide cosa
/// vuol dire «capitolo finito». In locale è rinominare la cartella di
/// lavoro; su Drive è caricare i file, confrontare l'MD5 con quello che
/// Drive risponde e solo allora togliere le tavole dal telefono — la stessa
/// ricevuta del server, perché un errore di rete deve lasciare il capitolo
/// da ritentare e non perso.
library;

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;

import 'drive.dart';
import 'indexes.dart';
import 'model.dart';
import 'transport.dart' show isIndexPath;

const String seriesManifestFile = 'series.json';
const String chapterManifestFile = 'chapter.json';
const String libraryFile = 'library.json';
const String seriesIndexName = 'index.json';
const String pagesIndexName = 'pages.json';
const String readingFolder = 'reading';
const String downloadsName = 'downloads.json';
const String nomediaFile = '.nomedia';

/// Il suffisso della cartella di un capitolo ancora da finire: sul telefono
/// un capitolo compare solo intero, come quelli scaricati da Drive.
const String workSuffix = '.part';

var _temporaries = 0;

Future<void> writeAtomically(File file, List<int> bytes) async {
  await file.parent.create(recursive: true);
  // Un nome per scrittura: due scritture dello stesso file che si
  // sovrappongono non devono rinominare l'una il temporaneo dell'altra.
  final temporary = File('${file.path}.${_temporaries++}.tmp');
  await temporary.writeAsBytes(bytes, flush: true);
  await temporary.rename(file.path);
}

/// Sposta [from] in [to]. `rename` non attraversa i volumi (scheda SD, memoria
/// condivisa): allora si copia accanto alla destinazione, si confronta, e
/// l'originale si toglie solo a copia riuscita. Non si guarda il codice
/// d'errore, diverso fra i sistemi: se la causa è un'altra fallisce anche la
/// copia.
Future<void> _move(File from, String to, Future<void> Function(File from, String to) rename) async {
  try {
    await rename(from, to);
    return;
  } on FileSystemException {
    // Si ripiega sulla copia.
  }
  // Un nome fisso: il resto di un'interruzione lo riscrive il tentativo dopo.
  final temporary = File('$to$workSuffix');
  try {
    await temporary.writeAsBytes(await from.readAsBytes(), flush: true);
    if (await md5.bind(temporary.openRead()).first != await md5.bind(from.openRead()).first) {
      throw FileSystemException('La copia non coincide con l’originale', to);
    }
    await temporary.rename(to);
  } on FileSystemException {
    if (await temporary.exists()) await temporary.delete();
    rethrow;
  }
  await from.delete();
}

Future<void> _rename(File from, String to) => from.rename(to);

Future<Map<String, Object?>?> readJsonFile(File file) async {
  try {
    final data = jsonDecode(await file.readAsString());
    return data is Map<String, Object?> ? data : null;
  } on IOException {
    return null;
  } on FormatException {
    return null;
  }
}

/// Come [readJsonFile], ma per chi poi riscrive il file: `null` solo se non
/// c'è. Una lettura fallita o un JSON corrotto lanciano, invece di sembrare
/// un file vuoto e farlo sovrascrivere.
Future<Map<String, Object?>?> readJsonFileStrict(File file) async {
  if (!await file.exists()) return null;
  final data = jsonDecode(await file.readAsString());
  if (data is! Map<String, Object?>) throw FormatException('${file.path}: non è un oggetto JSON');
  return data;
}

/// La cartella con il nome che si voleva dare a un'altra c'è già: su Drive
/// due cartelle con lo stesso nome spezzerebbero la libreria.
class FolderConflict implements Exception {
  const FolderConflict(this.path);
  final String path;

  @override
  String toString() => 'C’è già una cartella «$path».';
}

/// Spostare nel cestino di Drive in una cartella che non è dell'account, o
/// di cui non si è potuto leggere il proprietario: Kagami cancella solo dove
/// l'utente possiede (`not_owner` del protocollo del server).
class FolderNotOwned implements Exception {
  const FolderNotOwned(this.folderId, {this.unknown = false});
  final String folderId;

  /// Il proprietario non è stato letto, invece di essere un altro.
  final bool unknown;

  static const String code = 'not_owner';

  @override
  String toString() => unknown
      ? 'Non so ancora se la cartella della libreria è tua: non sposto niente nel cestino di Drive.'
      : 'La cartella della libreria non è tua: non sposto niente nel cestino di Drive.';
}

/// Il suffisso `[provider-id]` di una cartella di serie, o `null`.
String? folderSuffix(String name) => RegExp(r'\[([^\[\]]+)\]$').firstMatch(name)?[1];

/// Un file già nella destinazione, come la destinazione lo conosce.
typedef StoredFile = ({int? size, String? md5});

abstract class ArchiveStore {
  /// Il nome della cartella di una serie già presente con questa chiave: una
  /// serie del server si allunga nella sua cartella, anche se il titolo sul
  /// sito nel frattempo è cambiato.
  Future<String?> existingFolder(Series series);

  Future<Map<String, Object?>?> readJson(String relative);

  /// I file già nella cartella [relative] della destinazione.
  Future<Map<String, StoredFile>> filesIn(String relative);

  /// La cartella del telefono dove si prepara un capitolo. Su disco è la
  /// cartella vera se c'è già — un capitolo del server da completare — o
  /// `<capitolo>.part`; per Drive una cartella di lavoro fuori dalla libreria.
  Future<Directory> workspace(String chapterPath);

  /// Il capitolo preparato in [work] diventa parte della libreria. [files]
  /// sono i file da consegnare, `chapter.json` per ultimo.
  Future<void> commitChapter(String chapterPath, Directory work, List<String> files);

  /// Scrive i file della serie (manifest, indici, copertine).
  Future<void> writeSeriesFiles(String folder, Map<String, Uint8List> files);

  /// I capitoli che hanno una cartella nella serie, per id.
  Future<Map<String, ArchivedChapter>> archivedChapters(
    String folder,
    Map<String, Object?> manifest,
  );

  /// La riga della serie nella libreria.
  Future<void> writeLibraryRow(Map<String, Object?> row);

  /// Toglie la serie [key], che sta in [folder]: la cartella e la sua riga.
  /// Quello che non c'è già più non è un errore.
  Future<void> removeSeries(String folder, String key);

  /// Dà alla cartella [relative] il nome [name], nella stessa cartella madre.
  /// Se c'è già solo quella col nome nuovo la rinomina è fatta (una
  /// riparazione interrotta che riprende); se ci sono tutte e due,
  /// [FolderConflict].
  Future<void> renameFolder(String relative, String name);

  /// Riscrive il `chapter.json` di un capitolo già consegnato.
  Future<void> writeChapterManifest(String chapterPath, Map<String, Object?> manifest);

  /// Toglie il file [relative]; se non c'è già più non è un errore.
  Future<void> removeFile(String relative);
}

/// L'id del capitolo nel nome della sua cartella: `… [id]`.
String? _chapterIdOf(String name) {
  final match = RegExp(r'\[([^\[\]]+)\]$').firstMatch(name);
  return match?[1];
}

/// L'archivio in una cartella del telefono: quella scelta dall'utente o lo
/// spazio privato dell'app.
///
/// `library.json` non si tocca: se la cartella è una copia di quella del
/// server, una versione scritta qui la sovrascriverebbe o verrebbe
/// sovrascritta. Le serie archiviate dall'app si annotano in
/// `reading/downloads.json`, che la sorgente locale già unisce a
/// `library.json` — è lo spazio del client per contratto MALF.
class LocalStore extends ArchiveStore {
  LocalStore(this.root, {this.hideFromGallery = true});

  final String root;

  /// Una cartella scelta dall'utente sta dove la galleria guarda; lo spazio
  /// privato dell'app no.
  final bool hideFromGallery;

  File _file(String relative) => File(p.joinAll([root, ...p.posix.split(relative)]));

  Directory _directory(String relative) =>
      Directory(p.joinAll([root, ...p.posix.split(relative)]));

  File get _downloads => File(p.join(root, readingFolder, downloadsName));

  @override
  Future<String?> existingFolder(Series series) async {
    for (final file in [File(p.join(root, libraryFile)), _downloads]) {
      final rows = (await readJsonFile(file))?['series'];
      if (rows is! List) continue;
      for (final row in rows.whereType<Map>()) {
        final path = row['path'];
        if (row['key'] == series.key && path is String && isIndexPath(path)) return path;
      }
    }
    // Come su Drive: una serie la cui riga non c'è, o porta ancora il
    // percorso di prima di una rinomina, si riconosce dal suffisso.
    final directory = Directory(root);
    if (!await directory.exists()) return null;
    await for (final entity in directory.list()) {
      final name = p.basename(entity.path);
      if (entity is Directory && folderSuffix(name) == '${series.provider}-${series.id}') return name;
    }
    return null;
  }

  @override
  Future<Map<String, Object?>?> readJson(String relative) => readJsonFile(_file(relative));

  @override
  Future<Map<String, StoredFile>> filesIn(String relative) async {
    final directory = _directory(relative);
    if (!await directory.exists()) return const {};
    return {
      await for (final entity in directory.list())
        if (entity is File) p.basename(entity.path): (size: await entity.length(), md5: null),
    };
  }

  @override
  Future<Directory> workspace(String chapterPath) async {
    final done = _directory(chapterPath);
    if (await done.exists()) return done;
    final work = Directory('${done.path}$workSuffix');
    await work.create(recursive: true);
    return work;
  }

  @override
  Future<void> commitChapter(String chapterPath, Directory work, List<String> files) async {
    final done = _directory(chapterPath);
    if (work.path != done.path) await work.rename(done.path);
  }

  @override
  Future<void> writeSeriesFiles(String folder, Map<String, Uint8List> files) async {
    for (final MapEntry(key: name, value: bytes) in files.entries) {
      await writeAtomically(_file(p.posix.join(folder, name)), bytes);
    }
  }

  @override
  Future<Map<String, ArchivedChapter>> archivedChapters(
    String folder,
    Map<String, Object?> manifest,
  ) async {
    final chapters = _directory(p.posix.join(folder, 'chapters'));
    if (!await chapters.exists()) return const {};
    final names = [
      await for (final entity in chapters.list())
        if (entity is Directory && !entity.path.endsWith(workSuffix)) p.basename(entity.path),
    ]..sort();
    final result = <String, ArchivedChapter>{};
    for (final name in names) {
      final id = _chapterIdOf(name);
      if (id == null || result.containsKey(id)) continue;
      final path = 'chapters/$name';
      final stored = await readJson(p.posix.join(folder, path, chapterManifestFile));
      result[id] = ArchivedChapter.fromManifest(path, stored ?? const {});
    }
    return result;
  }

  @override
  Future<void> writeLibraryRow(Map<String, Object?> row) async {
    final previous = await readJsonFileStrict(_downloads);
    final replaced = replacedKeys(row);
    final rows = [
      for (final entry in (previous?['series'] as List? ?? const []).whereType<Map<String, Object?>>())
        if (!replaced.contains(entry['key'])) entry,
      row,
    ];
    await writeAtomically(
      _downloads,
      utf8.encode(jsonEncode({'format': malfFormatName, 'formatVersion': malfVersion, 'series': rows})),
    );
    if (hideFromGallery) {
      final nomedia = File(p.join(root, nomediaFile));
      if (!await nomedia.exists()) await nomedia.create(recursive: true);
    }
  }

  /// La riga sta in `reading/downloads.json`; quella di `library.json`, se
  /// la cartella è una copia di Drive, la toglie chi toglie la serie da lì.
  @override
  Future<void> removeSeries(String folder, String key) async {
    final directory = _directory(folder);
    if (folder.isNotEmpty && await directory.exists()) await directory.delete(recursive: true);
    final previous = await readJsonFile(_downloads);
    if (previous == null) return;
    final rows = (previous['series'] as List? ?? const []).whereType<Map<String, Object?>>().toList();
    if (!rows.any((row) => row['key'] == key)) return;
    await writeAtomically(
      _downloads,
      utf8.encode(jsonEncode({
        'format': malfFormatName,
        'formatVersion': malfVersion,
        'series': [for (final row in rows) if (row['key'] != key) row],
      })),
    );
  }

  @override
  Future<void> renameFolder(String relative, String name) async {
    final from = _directory(relative);
    final to = Directory(p.join(from.parent.path, name));
    if (from.path == to.path) return;
    final exists = await from.exists();
    if (await to.exists()) {
      if (exists) throw FolderConflict(p.posix.join(p.posix.dirname(relative), name));
      return;
    }
    if (exists) await from.rename(to.path);
  }

  /// Solo se il capitolo è qui: una copia di Drive a cui manca non deve
  /// ritrovarsi una ricevuta senza tavole.
  @override
  Future<void> writeChapterManifest(String chapterPath, Map<String, Object?> manifest) async {
    if (!await _directory(chapterPath).exists()) return;
    await writeAtomically(_file(p.posix.join(chapterPath, chapterManifestFile)), utf8.encode(prettyJson(manifest)));
  }

  @override
  Future<void> removeFile(String relative) async {
    final file = _file(relative);
    if (await file.exists()) await file.delete();
  }
}

/// L'archivio direttamente nella cartella di Drive della libreria.
///
/// Drive non ha percorsi ma cartelle con un id: gli elenchi si tengono qui
/// per la durata di un giro, e una cartella si crea solo dopo aver visto che
/// manca — Drive accetta due cartelle con lo stesso nome, e una seconda
/// `chapters/` o un secondo `library.json` spezzerebbero la libreria per il
/// server e per il lettore.
class DriveStore extends ArchiveStore {
  DriveStore({
    required this.remote,
    required this.folderId,
    required this.staging,
    this.mirror,
    this.uploads = 8,
    this.owned = true,
    this.rename = _rename,
  });

  /// Come un file passa dalla cartella di lavoro a [mirror]. Cambia solo nei
  /// test, che non hanno un secondo volume.
  final Future<void> Function(File from, String to) rename;

  final SyncRemote remote;
  final String folderId;

  /// Se [folderId] è dell'account: `null` non letto. Con altro che `true`
  /// [removeSeries] e [removeFile] lanciano [FolderNotOwned] prima di
  /// toccare Drive. Il telefono decide da sé prima di chiamarli (vero di
  /// partenza), il server passa ciò che ha letto.
  final bool? owned;

  void _mayTrash() {
    if (owned != true) throw FolderNotOwned(folderId, unknown: owned == null);
  }

  /// Dove si preparano i capitoli prima di caricarli: nello spazio dell'app,
  /// così un giro interrotto riprende dalle tavole già scaricate.
  final String staging;

  /// Se c'è, i capitoli caricati restano anche sul telefono, in questa
  /// libreria: «Drive e telefono».
  final LocalStore? mirror;

  /// Per ogni percorso di cartella, i suoi figli per nome. Si tiene la
  /// richiesta e non il risultato: i file di un capitolo salgono in
  /// parallelo, e due elenchi della stessa cartella chiesti insieme ne
  /// farebbero due mappe, con una sola aggiornata dai caricamenti.
  final Map<String, Future<Map<String, DriveItem>>> _listings = {};
  final Map<String, Future<String>> _creating = {};
  final Map<String, String> _folders = {};

  /// I capitoli consegnati da questo archivio, per percorso: gli
  /// indici li prendono da qui invece che da Drive.
  final Map<String, ArchivedChapter> _committed = {};

  String _parentPath(String relative) {
    final parent = p.posix.dirname(relative);
    return parent == '.' ? '' : parent;
  }

  Future<String?> _folderId(String relative) async {
    if (relative.isEmpty) return folderId;
    final known = _folders[relative];
    if (known != null) return known;
    final item = (await _list(_parentPath(relative)))[p.posix.basename(relative)];
    if (item == null || !item.folder) return null;
    return _folders[relative] = item.id;
  }

  Future<Map<String, DriveItem>> _list(String relative) =>
      _listings[relative] ??= _fetchList(relative).catchError((Object error) {
        _listings.remove(relative);
        throw error;
      });

  Future<Map<String, DriveItem>> _fetchList(String relative) async {
    final id = await _folderId(relative);
    if (id == null) return {};
    final items = await remote.childrenOf([id]);
    final listing = <String, DriveItem>{};
    for (final item in items) {
      // Se Drive ha già due voci con lo stesso nome, vale la prima: è quella
      // che trova anche il lettore.
      listing.putIfAbsent(item.name, () => item);
    }
    return listing;
  }

  Future<String> _ensureFolder(String relative) async {
    final existing = await _folderId(relative);
    if (existing != null) return existing;
    return _creating[relative] ??= () async {
      final parent = await _ensureFolder(_parentPath(relative));
      final created = await remote.createFolder(p.posix.basename(relative), parent);
      (await _list(_parentPath(relative)))[created.name] = created;
      _listings[relative] = Future.value({});
      return _folders[relative] = created.id;
    }();
  }

  Future<DriveItem?> _item(String relative) async =>
      (await _list(_parentPath(relative)))[p.posix.basename(relative)];

  /// Carica [file] come [relative], al posto di quello che c'è già se c'è, e
  /// controlla che Drive abbia ricevuto esattamente quei byte.
  Future<void> _put(String relative, File file) async {
    final existing = await _item(relative);
    final digest = (await md5.bind(file.openRead()).first).toString();
    if (existing != null && existing.md5 == digest) return;
    final parent = await _ensureFolder(_parentPath(relative));
    final item = await remote.upload(
      file,
      id: existing?.id,
      name: existing == null ? p.posix.basename(relative) : null,
      parentId: existing == null ? parent : null,
    );
    if (item.md5 != null && item.md5 != digest) {
      throw DriveException('Drive ha ricevuto un file diverso: $relative');
    }
    (await _list(_parentPath(relative)))[p.posix.basename(relative)] = item;
  }

  /// Un file di passaggio per [relative] in [folder]: un nome corto, perché il
  /// percorso appiattito di un capitolo dal titolo lungo supera i 255 byte.
  File _temporary(String folder, String relative) =>
      File(p.join(staging, folder, '${md5.convert(utf8.encode(relative))}${p.extension(relative)}'));

  Future<void> _putBytes(String relative, Uint8List bytes) async {
    final file = _temporary('.upload', relative);
    await writeAtomically(file, bytes);
    try {
      await _put(relative, file);
    } finally {
      await file.delete().catchError((_) => file);
    }
  }

  @override
  Future<String?> existingFolder(Series series) async {
    final library = await readJson(libraryFile);
    for (final row in (library?['series'] as List? ?? const []).whereType<Map>()) {
      final path = row['path'];
      // La libreria si condivide: un percorso che ne esce non si segue.
      if (row['key'] == series.key && path is String && isIndexPath(path)) return path;
    }
    // Una serie del server la cui riga si è persa si riconosce dal nome: la
    // cartella finisce sempre con `[provider-id]`.
    for (final item in (await _list('')).values) {
      if (item.folder && folderSuffix(item.name) == '${series.provider}-${series.id}') return item.name;
    }
    return null;
  }

  @override
  Future<Map<String, Object?>?> readJson(String relative) => _readJson(relative, readJsonFile);

  Future<Map<String, Object?>?> _readJson(
    String relative,
    Future<Map<String, Object?>?> Function(File file) read,
  ) async {
    final item = await _item(relative);
    if (item == null || item.folder) return null;
    final file = _temporary('.read', relative);
    await file.parent.create(recursive: true);
    if (await file.exists()) await file.delete();
    try {
      await remote.download(item.id, file);
      return await read(file);
    } finally {
      await file.delete().catchError((_) => file);
    }
  }

  /// `library.json` per riscriverlo: `null` solo se non c'è. Uno che c'è e
  /// non si capisce non si riscrive, o resterebbe la sola serie di adesso.
  Future<Map<String, Object?>?> _libraryForWrite() async {
    try {
      final library = await _readJson(libraryFile, readJsonFileStrict);
      final rows = library?['series'];
      if (rows == null || rows is List) return library;
    } on FormatException {
      // Sotto, con lo stesso errore.
    }
    throw const DriveException('library.json su Drive è rovinato: non lo riscrivo.');
  }

  @override
  Future<Map<String, StoredFile>> filesIn(String relative) async => {
        for (final item in (await _list(relative)).values)
          if (!item.folder) item.name: (size: item.size, md5: item.md5),
      };

  @override
  Future<Directory> workspace(String chapterPath) async {
    final work = Directory(p.joinAll([staging, ...p.posix.split(chapterPath)]));
    await work.create(recursive: true);
    return work;
  }

  /// Quanti file di un capitolo salgono insieme. Uno alla volta, un
  /// capitolo di un manhwa — decine di tavole, ognuna con le sue tessere —
  /// erano minuti di richieste in fila. Il limite vero lo dà Drive: quando
  /// rallenta, il client fa aspettare tutte le corsie insieme. Il server ne
  /// usa di più del telefono.
  final int uploads;

  @override
  Future<void> commitChapter(String chapterPath, Directory work, List<String> files) async {
    // `chapter.json` è la ricevuta del capitolo: sale per ultimo, quando le
    // tavole che elenca sono già tutte su Drive.
    final pending = [for (final name in files) if (name != chapterManifestFile) name];
    var next = 0;
    Future<void> lane() async {
      while (next < pending.length) {
        final name = pending[next++];
        await _put(p.posix.join(chapterPath, name), File(p.join(work.path, name)));
      }
    }

    await Future.wait([for (var i = 0; i < uploads; i++) lane()]);
    if (files.contains(chapterManifestFile)) {
      final manifest = File(p.join(work.path, chapterManifestFile));
      await _put(p.posix.join(chapterPath, chapterManifestFile), manifest);
      _committed[chapterPath] = ArchivedChapter.fromManifest(
        'chapters/${p.posix.basename(chapterPath)}',
        await readJsonFile(manifest) ?? const {},
      );
    }
    final mirror = this.mirror;
    if (mirror != null) {
      final local = await mirror.workspace(chapterPath);
      for (final name in files) {
        // Al posto di quello che c'è: un capitolo rifatto sostituisce la
        // copia vecchia, ricevuta compresa.
        await _move(File(p.join(work.path, name)), p.join(local.path, name), rename);
      }
      await mirror.commitChapter(chapterPath, local, files);
    }
    // Solo adesso: fino alla ricevuta le tavole restano qui, e il capitolo
    // si riprende da dove era.
    await work.delete(recursive: true);
  }

  @override
  Future<void> writeSeriesFiles(String folder, Map<String, Uint8List> files) async {
    await Future.wait([
      for (final MapEntry(key: name, value: bytes) in files.entries) _putBytes(p.posix.join(folder, name), bytes),
    ]);
    await mirror?.writeSeriesFiles(folder, files);
  }

  @override
  Future<Map<String, ArchivedChapter>> archivedChapters(
    String folder,
    Map<String, Object?> manifest,
  ) async {
    final result = <String, ArchivedChapter>{};
    final folders = {
      for (final item in (await _list(p.posix.join(folder, 'chapters'))).values)
        if (item.folder) item.name: item,
    };
    // I capitoli consegnati in questo giro si conoscono dal loro manifest.
    for (final name in folders.keys) {
      final stored = _committed[p.posix.join(folder, 'chapters', name)];
      final id = _chapterIdOf(name);
      if (stored != null && id != null) result[id] = stored;
    }
    // Gli indici di prima dicono già tutto dei capitoli che conoscono, ma
    // solo di quelli che allora erano finiti e con le loro tavole: una voce
    // scritta a metà — un capitolo che stava salendo, un `pages.json` che
    // non le aveva — copiata di indice in indice resterebbe a metà per
    // sempre, anche dopo che il capitolo è stato completato. Le altre
    // cartelle si aprono: quelle scritte da un altro, server o telefono,
    // dopo l'ultimo indice, e quelle che l'indice dava incomplete.
    final index = await readJson(p.posix.join(folder, seriesIndexName));
    final pages = (await readJson(p.posix.join(folder, pagesIndexName)))?['pages'] as Map? ?? const {};
    for (final entry in (index?['chapters'] as List? ?? const []).whereType<Map<String, Object?>>()) {
      final id = entry['id'];
      final path = entry['path'];
      if (id is! String || path is! String || result.containsKey(id)) continue;
      if (!folders.containsKey(p.posix.basename(path))) continue;
      final stored = ArchivedChapter.fromIndex(entry, pages[id] as List?);
      if (stored != null && stored.complete && stored.pages.isNotEmpty) result[id] = stored;
    }
    for (final name in folders.keys.toList()..sort()) {
      final id = _chapterIdOf(name);
      if (id == null || result.containsKey(id)) continue;
      final path = 'chapters/$name';
      final stored = await readJson(p.posix.join(folder, path, chapterManifestFile));
      result[id] = ArchivedChapter.fromManifest(path, stored ?? const {});
    }
    return result;
  }

  @override
  Future<void> writeLibraryRow(Map<String, Object?> row) async {
    final previous = await _libraryForWrite();
    await _putBytes(libraryFile, Uint8List.fromList(utf8.encode(prettyJson(libraryWith(previous, row)))));
    // Chi archivia scrive anche `.nomedia`, se la libreria nasce qui: senza,
    // la galleria di un telefono che la sincronizza si riempie di album.
    if (await _item(nomediaFile) == null) await _putBytes(nomediaFile, Uint8List(0));
    await mirror?.writeLibraryRow(row);
  }

  /// La cartella va nel cestino di Drive, non sparisce: si recupera da lì
  /// per trenta giorni.
  @override
  Future<void> removeSeries(String folder, String key) async {
    _mayTrash();
    // Prima di toccare la cartella: con l'indice rovinato non si fa niente.
    final previous = await _libraryForWrite();
    if (folder.isNotEmpty) {
      final item = await _item(folder);
      if (item != null) {
        await remote.trash(item.id);
        (await _list(_parentPath(folder))).remove(p.posix.basename(folder));
        _listings.remove(folder);
        _folders.remove(folder);
      }
    }
    if (previous != null &&
        (previous['series'] as List? ?? const []).whereType<Map<String, Object?>>().any((row) => row['key'] == key)) {
      await _putBytes(libraryFile, Uint8List.fromList(utf8.encode(prettyJson(libraryWithout(previous, key)))));
    }
    await mirror?.removeSeries(folder, key);
  }

  @override
  Future<void> renameFolder(String relative, String name) async {
    final parent = _parentPath(relative);
    final target = parent.isEmpty ? name : p.posix.join(parent, name);
    if (target == relative) return;
    final item = await _item(relative);
    if (await _item(target) != null) {
      if (item != null) throw FolderConflict(target);
    } else if (item != null) {
      final renamed = await remote.rename(item.id, name);
      final siblings = await _list(parent);
      siblings.remove(p.posix.basename(relative));
      siblings[name] = renamed;
      // Gli elenchi sotto il percorso vecchio non valgono più: si rileggono
      // col nome nuovo alla prima richiesta.
      bool under(String key) => key == relative || key.startsWith('$relative/');
      _listings.removeWhere((key, _) => under(key));
      _folders.removeWhere((key, _) => under(key));
      _creating.removeWhere((key, _) => under(key));
      _committed.removeWhere((key, _) => under(key));
    }
    await mirror?.renameFolder(relative, name);
  }

  @override
  Future<void> writeChapterManifest(String chapterPath, Map<String, Object?> manifest) async {
    await _putBytes(p.posix.join(chapterPath, chapterManifestFile), Uint8List.fromList(utf8.encode(prettyJson(manifest))));
    await mirror?.writeChapterManifest(chapterPath, manifest);
  }

  @override
  Future<void> removeFile(String relative) async {
    _mayTrash();
    final item = await _item(relative);
    if (item != null && !item.folder) {
      await remote.trash(item.id);
      (await _list(_parentPath(relative))).remove(p.posix.basename(relative));
    }
    await mirror?.removeFile(relative);
  }

  /// Dimentica gli elenchi: al giro seguente si rileggono da Drive.
  void forget() {
    _listings.clear();
    _folders.clear();
    _creating.clear();
  }
}
