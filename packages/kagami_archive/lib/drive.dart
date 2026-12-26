/// Il client REST di Google Drive: elenchi, ricerche, download e caricamenti.
///
/// Niente pacchetto `googleapis`: all'app servono tre chiamate — elencare,
/// cercare, scaricare — e `dart:io` le fa senza portarsi dietro la
/// descrizione di tutte le API di Google.
///
/// Drive non ha percorsi, ha identificativi: `Serie/chapters/0001/0001.webp`
/// è una catena di quattro cartelle da elencare. Chi usa questo client tiene
/// da parte gli elenchi (vedere `drive_library.dart`), perché ripagare quella
/// catena a ogni tavola vorrebbe dire aspettare la rete quattro volte prima
/// di cominciare a scaricare.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:meta/meta.dart';

import 'transport.dart';

/// Il permesso chiesto all'utente.
///
/// Sola lettura: le cartelle le scrive rclone dal server, e a un lettore
/// basta leggerle. Lo scope è "restricted" per Google — le cartelle non le ha
/// create l'app, quindi `drive.file` non le vedrebbe — e va dichiarato nella
/// schermata di consenso del progetto Firebase, dove è dichiarato anche
/// quello completo: chiederlo qui sarebbe chiedere di poter
/// cancellare tutto il Drive dell'utente per mostrargli delle tavole.
const String driveScope = 'https://www.googleapis.com/auth/drive.readonly';

/// Il permesso di scrivere, chiesto solo a chi accende una sincronizzazione
/// che carica su Drive (`folder_sync.dart`). Deve essere quello completo: le
/// cartelle della libreria le ha create rclone, e `drive.file` lascerebbe
/// scrivere solo nei file creati dall'app.
const String driveWriteScope = 'https://www.googleapis.com/auth/drive';

const String folderMimeType = 'application/vnd.google-apps.folder';

/// Un file o una cartella di Drive, con quanto serve a riconoscerlo.
class DriveItem {
  const DriveItem({
    required this.id,
    required this.name,
    this.folder = false,
    this.size,
    this.md5,
    this.modified,
    this.parents = const [],
    this.ownedByMe,
    this.canTrash,
    this.canEdit,
  });

  factory DriveItem.fromJson(Map<String, Object?> json) {
    final capabilities = json['capabilities'];
    final capMap = capabilities is Map<String, Object?> ? capabilities : null;
    return DriveItem(
      id: json['id'] as String,
      name: json['name'] as String? ?? '',
      folder: json['mimeType'] == folderMimeType || json['folder'] == true,
      size: int.tryParse('${json['size']}'),
      md5: json['md5Checksum'] as String?,
      modified: DateTime.tryParse('${json['modifiedTime']}'),
      parents: (json['parents'] as List? ?? const [])
          .whereType<String>()
          .toList(growable: false),
      ownedByMe: json['ownedByMe'] is bool ? json['ownedByMe'] as bool : null,
      canTrash: capMap?['canTrash'] is bool ? capMap!['canTrash'] as bool : null,
      canEdit: capMap?['canEdit'] is bool ? capMap!['canEdit'] as bool : null,
    );
  }

  final String id;
  final String name;
  final bool folder;
  final int? size;
  final String? md5;
  final DateTime? modified;
  final List<String> parents;
  final bool? ownedByMe;
  final bool? canTrash;
  final bool? canEdit;

  Map<String, Object?> toJson() => {
        'id': id,
        'name': name,
        if (folder) 'folder': true,
        'size': ?size,
        'md5Checksum': ?md5,
        'modifiedTime': ?modified?.toIso8601String(),
        if (parents.isNotEmpty) 'parents': parents,
        'ownedByMe': ?ownedByMe,
        if (canTrash != null || canEdit != null)
          'capabilities': {
            'canTrash': ?canTrash,
            'canEdit': ?canEdit,
          },
      };

  /// Il nome con cui il contenuto si ritrova in cache: l'impronta quando
  /// Drive la dà, perché due versioni dello stesso file non si confondano.
  String get contentKey =>
      md5 ?? '$id-${modified?.millisecondsSinceEpoch ?? 0}';
}

/// Chi può arrivare a un file o a una cartella, per Drive.
///
/// [expiresAt] è la scadenza che **Drive** tiene: `null` vuol dire che Drive
/// non toglierà il permesso da solo, e se un termine c'è lo fa valere Kagami
/// (docs/drive.md, «La libreria condivisa»).
class DrivePermission {
  const DrivePermission({
    required this.id,
    this.type = 'user',
    this.role = 'reader',
    this.email,
    this.expiresAt,
  });

  factory DrivePermission.fromJson(Map<String, Object?> json) => DrivePermission(
        id: json['id'] as String,
        type: json['type'] as String? ?? '',
        role: json['role'] as String? ?? '',
        email: (json['emailAddress'] as String?)?.toLowerCase(),
        expiresAt: DateTime.tryParse('${json['expirationTime']}'),
      );

  final String id;

  /// `user`, `group`, `domain` o `anyone`: solo i primi due hanno un indirizzo.
  final String type;

  /// `owner`, `organizer`, `fileOrganizer`, `writer`, `commenter`, `reader`.
  final String role;

  /// L'indirizzo come lo scrive Drive, minuscolo: può non essere quello
  /// digitato da chi ha condiviso.
  final String? email;
  final DateTime? expiresAt;
}

class DriveException implements Exception {
  const DriveException(this.message, {this.status, this.reason});

  final String message;
  final int? status;
  final String? reason;

  /// Vero se lo spazio di archiviazione dell'account su Drive è esaurito.
  bool get isStorageQuotaExceeded =>
      status == HttpStatus.forbidden && reason == 'storageQuotaExceeded';

  @override
  String toString() => message;
}

/// La rete non c'è, o non ce la fa. Non è un guasto: è uno stato che passa,
/// e chi lo riceve aspetta che passi invece di arrendersi.
class DriveOffline extends DriveException {
  const DriveOffline([super.message = 'Nessuna connessione']);
}

/// Se un errore passerà da solo quando torna la rete: anche una sorgente
/// per percorsi che non risponde, perché la cache ne tenga il `.part`.
bool isNetworkFailure(Object? error) =>
    error is DriveOffline || error is TransportOffline;

/// L'utente non ha ancora dato il permesso di leggere Drive, o l'ha tolto:
/// serve un suo gesto, e l'interfaccia deve offrirglielo invece di un errore.
class DriveAuthRequired extends DriveException {
  const DriveAuthRequired()
      : super('Serve il permesso di leggere Google Drive');
}

/// Se c'è rete, per chi parla con Drive. Nell'app è il monitor del
/// telefono (`NetworkMonitor`); un'interfaccia perché il client non dipenda
/// da Flutter.
abstract interface class NetworkState {
  bool get isOnline;

  /// Una richiesta è fallita per la rete: vale la pena ricontrollare.
  void failed();

  /// Una richiesta è riuscita: la rete c'è.
  void succeeded();

  /// Controlla adesso se c'è rete.
  Future<bool> check();
}

/// Le chiamate a Drive. [connections] sono le connessioni insieme verso
/// Drive: 8 bastano al telefono, su una rete mobile non se ne sono misurate
/// di più; un server su una rete fissa ne regge molte di più, e il tempo di
/// un capitolo è la latenza per file divisa per le corsie.
class DriveClient {
  DriveClient(
    this._token, {
    required this.network,
    @visibleForTesting Uri Function(String path, Map<String, String> query)?
        endpoint,
    @visibleForTesting this.stall = const Duration(seconds: 20),
    @visibleForTesting this.answer = const Duration(seconds: 20),
    @visibleForTesting this.multipartLimit = 5 * 1024 * 1024,
    @visibleForTesting this.resumableChunkSize = _defaultResumableChunkSize,
    @visibleForTesting this.textLimit = textLimitBytes,
    int connections = 8,
  })  : assert(
          resumableChunkSize > 0 &&
              resumableChunkSize % _chunkGranularityBytes == 0,
          'resumableChunkSize deve essere un multiplo positivo di 256 KiB',
        ),
        _endpoint = endpoint ?? _drive,
        _http = HttpClient() {
    _http
      ..connectionTimeout = const Duration(seconds: 10)
      // Le tavole si scaricano in parallelo: con la stessa connessione si
      // risparmiano le strette di mano TLS, che su una rete mobile sono la
      // parte lenta.
      ..maxConnectionsPerHost = connections
      ..idleTimeout = const Duration(seconds: 30);
  }

  final Future<String> Function({bool refresh}) _token;
  final NetworkState network;
  final HttpClient _http;

  final Uri Function(String path, Map<String, String> query) _endpoint;

  /// Quanto silenzio di una connessione aperta vale un'interruzione.
  final Duration stall;

  /// Quanto si aspetta la risposta a una richiesta già mandata, e il posto
  /// libero per mandarla.
  final Duration answer;

  /// Fin qui un file sale in una richiesta sola: è la misura che Google
  /// indica per il caricamento multipart.
  final int multipartLimit;

  /// Dimensione dei chunk nel caricamento riprendibile (multiplo di 256 KiB).
  final int resumableChunkSize;

  /// Granularità obbligatoria dei chunk resumable di Google Drive (256 KiB).
  static const int _chunkGranularityBytes = 256 * 1024;

  /// Dimensione predefinita del chunk resumable (1 MiB, multiplo di 256 KiB).
  static const int _defaultResumableChunkSize = 1024 * 1024;

  /// Il tetto di [text]: un indice altrui enorme è un errore, non memoria
  /// piena.
  final int textLimit;

  /// Fino a quando Drive ha chiesto di rallentare: vedere [_send].
  DateTime _calm = DateTime.fromMillisecondsSinceEpoch(0);
  final Random _random = Random();

  /// Ogni quanti byte ricevuti si scrive sul disco.
  static const int _writeBlock = 256 * 1024;

  static Uri _drive(String path, Map<String, String> query) =>
      Uri.https('www.googleapis.com', path, query);
  static const String _fields =
      'nextPageToken,files(id,name,mimeType,size,md5Checksum,modifiedTime,parents,ownedByMe,capabilities(canTrash,canEdit))';

  /// Una ricerca, con tutte le sue pagine.
  Future<List<DriveItem>> query(String q, {String orderBy = 'name'}) async {
    final items = <DriveItem>[];
    String? page;
    do {
      final response = await _get(_endpoint('/drive/v3/files', {
        'q': q,
        'fields': _fields,
        'pageSize': '1000',
        'orderBy': orderBy,
        'supportsAllDrives': 'true',
        'includeItemsFromAllDrives': 'true',
        'pageToken': ?page,
      }));
      // Una pagina può essere mille voci: decodificarla qui toglieva
      // fotogrammi alla schermata che si stava aprendo.
      final source = await utf8.decodeStream(_watch(response));
      final result = await Isolate.run(() => _parsePage(source));
      // `null` anche per ciò che non è JSON: la pagina di un captive portal.
      if (result == null) {
        throw const DriveException('Risposta di Drive non valida');
      }
      items.addAll(result.items);
      page = result.next;
    } while (page != null);
    return items;
  }

  static Object? _decode(String source) {
    try {
      return jsonDecode(source);
    } on FormatException {
      return null;
    }
  }

  static ({List<DriveItem> items, String? next})? _parsePage(String source) {
    final json = _decode(source);
    if (json is! Map<String, Object?>) return null;
    return (
      items: (json['files'] as List? ?? const [])
          .whereType<Map<String, Object?>>()
          .where((row) => row['id'] is String)
          .map(DriveItem.fromJson)
          .toList(growable: false),
      next: json['nextPageToken'] as String?,
    );
  }

  Future<List<DriveItem>> children(String folderId) =>
      query("'${quote(folderId)}' in parents and trashed = false");

  Future<List<DriveItem>> folders(String parentId) => query(
        "'${quote(parentId)}' in parents and mimeType = '$folderMimeType' "
        'and trashed = false',
      );

  /// Le cartelle che altri hanno condiviso: la libreria sta spesso sul
  /// Drive di chi fa girare il server, non su quello di chi legge.
  Future<List<DriveItem>> sharedFolders() => query(
        "sharedWithMe and mimeType = '$folderMimeType' and trashed = false",
      );

  /// Il contenuto di un file come testo.
  Future<String> text(String id) async {
    final builder = BytesBuilder(copy: false);
    await for (final chunk in _watch(await _get(_media(id)))) {
      if (builder.length + chunk.length > textLimit) {
        throw DriveException('Il file supera $textLimit byte');
      }
      builder.add(chunk);
    }
    return utf8.decode(builder.takeBytes());
  }

  /// Scarica un file a flusso: una tavola non passa mai intera dalla memoria.
  ///
  /// Se [target] c'è già, è l'inizio di un tentativo andato male, e si chiede
  /// a Drive solo il resto. Su una rete che cade ogni trenta secondi è la
  /// differenza fra una tavola che arriva e una che ricomincia da capo per
  /// sempre.
  Future<void> download(String id, File target) async {
    final have = await target.exists() ? await target.length() : 0;
    final HttpClientResponse response;
    try {
      response = await _get(_media(id), from: have);
    } on DriveException catch (error) {
      // Il pezzo che c'era è già tutto il file: il tentativo di prima era
      // finito, ma non era stato rinominato. Si ricomincia pulito.
      if (error.status == 416 && have > 0) {
        await target.delete();
        return download(id, target);
      }
      rethrow;
    }
    // Pezzo per pezzo e non con un `IOSink`: se la connessione cade, quello
    // che era arrivato deve essere già sul disco, perché è da lì che il
    // prossimo tentativo riparte. Un `IOSink` che riceve un errore può
    // chiudersi buttando ciò che aveva ancora in mano.
    final RandomAccessFile file;
    try {
      file = await target.open(
        mode: response.statusCode == HttpStatus.partialContent
            ? FileMode.append
            : FileMode.write,
      );
    } on Object {
      // La risposta non letta terrebbe la connessione: vedere [_abandon].
      unawaited(response.detachSocket().then((socket) => socket.destroy(), onError: (Object _) {}));
      rethrow;
    }
    // I pezzi della rete sono di pochi kilobyte, e ognuno scritto da solo è
    // un giro sul thread dell'interfaccia: con tre tavole in arrivo sono
    // centinaia al secondo, e si vedono come scatti nello scorrimento. Si
    // scrive a blocchi, e quello che resta si scrive comunque prima di
    // chiudere, anche quando la connessione cade.
    final pending = BytesBuilder(copy: false);
    try {
      await for (final chunk in _watch(response)) {
        pending.add(chunk);
        if (pending.length >= _writeBlock) await file.writeFrom(pending.takeBytes());
      }
    } on DriveException {
      rethrow;
    } on Object {
      network.failed();
      throw const DriveOffline('La connessione si è interrotta');
    } finally {
      if (pending.isNotEmpty) await file.writeFrom(pending.takeBytes());
      await file.close();
    }
  }

  Uri _media(String id) => _endpoint('/drive/v3/files/$id', {
        'alt': 'media',
        'supportsAllDrives': 'true',
      });

  /// Una connessione che resta aperta senza portare niente è peggio di una
  /// che cade: non dà errore, aspetta. Dopo un po' di silenzio la si chiude
  /// e ci pensa chi riprova — dal punto in cui era arrivata. Una che cade a
  /// metà del corpo è la stessa rete che manca.
  Stream<List<int>> _watch(Stream<List<int>> body) => body.timeout(
        stall,
        onTimeout: (sink) {
          network.failed();
          sink
            ..addError(const DriveOffline('La connessione si è fermata'))
            ..close();
        },
      ).handleError(
        (Object _) {
          network.failed();
          throw const DriveOffline('La connessione si è interrotta');
        },
        test: (error) => error is HttpException || error is SocketException,
      );

  Future<HttpClientResponse> _get(Uri uri, {int from = 0}) =>
      _send('GET', uri, from: from);

  /// L'attesa per una richiesta col suo corpo: [answer], più il tempo di
  /// mandare i byte a 32 KB/s. Un caricamento grande su una rete lenta non è
  /// una connessione ferma.
  Duration _sending(int length) => answer + Duration(milliseconds: max(0, length) ~/ 32);

  static void _abandon(HttpClientRequest request) {
    // Senza chi la ascolta, la risposta interrotta sarebbe un errore non
    // gestito, e sul server un errore non gestito chiude il processo.
    request.done.ignore();
    request.abort();
  }

  /// Una richiesta a Drive, con tutto quello che serve a farla riuscire:
  /// token rinnovato, attese quando Drive rallenta, rete che manca.
  ///
  /// [write] scrive il corpo, e a ogni tentativo da capo: un file da caricare
  /// si rilegge dal disco invece di restare in memoria.
  Future<HttpClientResponse> _send(
    String method,
    Uri uri, {
    int from = 0,
    Set<int> acceptedStatuses = const {
      HttpStatus.ok,
      HttpStatus.created,
      HttpStatus.noContent,
      HttpStatus.partialContent,
    },
    Map<String, String> headers = const {},
    Future<void> Function(HttpClientRequest request)? write,
  }) async {
    // Senza rete non si prova nemmeno: la risposta la si sa già, e darla
    // subito è ciò che fa comparire l'avviso sulla tavola invece di un
    // cerchio che gira.
    if (!network.isOnline) throw const DriveOffline();
    var refreshed = false;
    var refresh = false;
    for (var attempt = 0;; attempt++) {
      final calm = _calm.difference(DateTime.now());
      if (calm > Duration.zero) await Future<void>.delayed(calm);
      final String token;
      try {
        token = await _token(refresh: refresh);
      } on DriveAuthRequired {
        // Senza rete il sistema non sa rinnovare il permesso, e dirlo come
        // "serve il permesso" manderebbe l'utente a cercare il guasto sbagliato.
        if (!await network.check()) throw const DriveOffline();
        rethrow;
      }
      refresh = false;
      final HttpClientResponse response;
      HttpClientRequest? request;
      try {
        // Le connessioni per host sono poche: una richiesta che aspetta il
        // suo posto non dà errore, aspetta. Il posto che arriva dopo la
        // scadenza va restituito subito, o resta preso.
        final opening = _http.openUrl(method, uri);
        request = await opening.timeout(answer, onTimeout: () {
          unawaited(opening.then(_abandon, onError: (Object _) {}));
          throw TimeoutException('Nessuna connessione libera', answer);
        });
        request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
        if (from > 0) request.headers.set(HttpHeaders.rangeHeader, 'bytes=$from-');
        headers.forEach(request.headers.set);
        if (write != null) {
          // Chi scrive mette la lunghezza prima di cominciare: la si legge
          // dopo averlo avviato.
          final writing = write(request);
          await writing.timeout(_sending(request.contentLength));
        } else if (method != 'GET') {
          request.contentLength = 0;
        }
        response = await request.close().timeout(_sending(request.contentLength));
      } on Object catch (error) {
        // Una richiesta lasciata a metà tiene la sua connessione finché la
        // risposta non arriva e qualcuno non la legge: cioè per sempre. Otto
        // così, e il client non mandava più niente.
        if (request != null) _abandon(request);
        if (error is SocketException) {
          network.failed();
          throw const DriveOffline();
        }
        if (error is HandshakeException) {
          network.failed();
          throw const DriveOffline();
        }
        if (error is HttpException) {
          network.failed();
          throw const DriveOffline('La connessione si è interrotta');
        }
        if (error is TimeoutException) {
          network.failed();
          throw const DriveOffline('La rete è troppo lenta');
        }
        rethrow;
      }
      final status = response.statusCode;
      if (acceptedStatuses.contains(status)) {
        network.succeeded();
        return response;
      }
      final body = await utf8.decodeStream(_watch(response)).catchError((_) => '');
      final reason = _parseErrorReason(body);
      if (status == HttpStatus.unauthorized && !refreshed) {
        refreshed = true;
        refresh = true;
        continue;
      }
      // Drive rallenta chi chiede troppo in fretta, e il lettore chiede
      // sessanta tavole in un colpo, l'archiviatore centinaia di file:
      // aspettare è la risposta giusta, arrendersi no. L'attesa vale per
      // tutte le richieste di questo client, non solo per quella respinta,
      // altrimenti le altre corsie continuano a sbattere contro lo stesso
      // limite e lo allungano. Lo spazio esaurito (`storageQuotaExceeded`)
      // non si risolve ritentando.
      final isStorageQuotaExceeded =
          status == HttpStatus.forbidden && reason == 'storageQuotaExceeded';
      final throttled = !isStorageQuotaExceeded &&
          (status == 429 ||
              status >= 500 ||
              (status == HttpStatus.forbidden &&
                  (reason == 'rateLimitExceeded' ||
                      reason == 'userRateLimitExceeded' ||
                      body.contains('ateLimitExceeded'))));
      if (throttled && attempt < 7) {
        final backoff = Duration(milliseconds: (500 << attempt) * (0.75 + _random.nextDouble() / 2) ~/ 1);
        final seconds = int.tryParse(response.headers.value(HttpHeaders.retryAfterHeader)?.trim() ?? '');
        final asked = seconds == null ? null : Duration(seconds: seconds.clamp(0, 120));
        final until = DateTime.now().add(asked != null && asked > backoff ? asked : backoff);
        if (until.isAfter(_calm)) _calm = until;
        continue;
      }
      if (status == HttpStatus.unauthorized ||
          (status == HttpStatus.forbidden &&
              (reason == 'insufficientPermissions' ||
                  body.contains('insufficientPermissions')))) {
        throw const DriveAuthRequired();
      }
      throw DriveException(
        status == HttpStatus.notFound
            ? 'File non trovato su Drive'
            : 'Drive ha risposto $status',
        status: status,
        reason: reason,
      );
    }
  }

  static String? _parseErrorReason(String body) {
    if (body.isEmpty) return null;
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, Object?>) {
        final err = decoded['error'];
        if (err is Map<String, Object?>) {
          final errors = err['errors'];
          if (errors is List && errors.isNotEmpty) {
            final first = errors.first;
            if (first is Map<String, Object?>) {
              final reason = first['reason'];
              if (reason is String && reason.isNotEmpty) return reason;
            }
          }
        }
      }
    } on FormatException {
      // Corpo non JSON: nessun motivo strutturato.
    }
    return null;
  }

  static const String _itemFields =
      'id,name,mimeType,size,md5Checksum,modifiedTime,parents,ownedByMe,capabilities(canTrash,canEdit)';

  /// Un file o una cartella per identificativo: dice se c'è, se lo si vede
  /// e come si chiama.
  Future<DriveItem> file(String id) async => _item(await _get(_endpoint(
        '/drive/v3/files/${Uri.encodeComponent(id)}',
        {'fields': _itemFields, 'supportsAllDrives': 'true'},
      )));

  /// Se la cartella (o il file) [id] è dell'account (`ownedByMe`): Kagami
  /// sposta nel cestino solo lì (FASE-5b §5). Un elemento di un Drive
  /// condiviso non ha proprietario, e Drive non manda il campo: falso.
  /// Un errore esce: «non ho potuto chiedere» non è «non è mia».
  Future<bool> owned(String id) async {
    final response = await _get(_endpoint(
      '/drive/v3/files/${Uri.encodeComponent(id)}',
      {'fields': 'id,ownedByMe', 'supportsAllDrives': 'true'},
    ));
    final json = _decode(await utf8.decodeStream(_watch(response)));
    if (json is! Map<String, Object?>) {
      throw const DriveException('Risposta di Drive non valida');
    }
    return json['ownedByMe'] == true;
  }

  /// Crea una cartella dentro [parentId].
  Future<DriveItem> createFolder(String name, String parentId) => _json(
        'POST',
        _endpoint('/drive/v3/files', {
          'fields': _itemFields,
          'supportsAllDrives': 'true',
        }),
        {
          'name': name,
          'mimeType': folderMimeType,
          'parents': [parentId],
        },
      );

  /// Carica [file]: nuovo dentro [parentId], o al posto del contenuto di
  /// [id]. La data di modifica è quella del telefono, così chi confronta le
  /// due copie confronta le date giuste e non quella del caricamento.
  ///
  /// Un file piccolo — una tavola, una tessera, un indice — sale in una
  /// richiesta sola, metadati e byte insieme: Drive conta le richieste, non
  /// i byte, e un capitolo sono centinaia di file. Uno grande sale col
  /// caricamento riprendibile, in due tempi — prima i metadati, poi i byte a
  /// flusso — perché è l'unico che accetti file di qualunque misura senza
  /// tenerli in memoria. Se si interrompe si ricomincia il file.
  Future<DriveItem> upload(
    File file, {
    String? id,
    String? name,
    String? parentId,
    DateTime? modified,
  }) async {
    assert(id != null || (name != null && parentId != null));
    final length = await file.length();
    final metadata = <String, Object?>{
      'name': ?name,
      if (parentId != null && id == null) 'parents': [parentId],
      'modifiedTime': ?modified?.toUtc().toIso8601String(),
    };
    final path = id == null ? '/upload/drive/v3/files' : '/upload/drive/v3/files/$id';
    if (length <= multipartLimit) {
      final bytes = await file.readAsBytes();
      final boundary = 'kagami-${_random.nextInt(1 << 32)}-${DateTime.now().microsecondsSinceEpoch}';
      final head = utf8.encode('--$boundary\r\n'
          'Content-Type: application/json; charset=UTF-8\r\n\r\n'
          '${jsonEncode(metadata)}\r\n'
          '--$boundary\r\n'
          'Content-Type: application/octet-stream\r\n\r\n');
      final tail = utf8.encode('\r\n--$boundary--\r\n');
      return _item(await _send(
        id == null ? 'POST' : 'PATCH',
        _endpoint(path, {
          'uploadType': 'multipart',
          'supportsAllDrives': 'true',
          'fields': _itemFields,
        }),
        write: (request) async {
          request.headers.set(HttpHeaders.contentTypeHeader, 'multipart/related; boundary=$boundary');
          request.contentLength = head.length + bytes.length + tail.length;
          request
            ..add(head)
            ..add(bytes)
            ..add(tail);
        },
      ));
    }
    const maxSessionRecreations = 2;
    for (var recreation = 0; ; recreation++) {
      final session = await _send(
        id == null ? 'POST' : 'PATCH',
        _endpoint(path, {
          'uploadType': 'resumable',
          'supportsAllDrives': 'true',
        }),
        headers: {'X-Upload-Content-Length': '$length'},
        write: _jsonBody(metadata),
      );
      await _watch(session).drain<void>();
      final location = session.headers.value(HttpHeaders.locationHeader);
      if (location == null || location.isEmpty) {
        throw const DriveException('Drive non ha aperto il caricamento');
      }
      final target = Uri.parse(location);
      final sessionUri = target.replace(queryParameters: {
        ...target.queryParameters,
        'fields': _itemFields,
      });
      try {
        return await _uploadResumableChunks(sessionUri, file, length);
      } on DriveException catch (error) {
        final expired = error.status == HttpStatus.notFound ||
            error.status == HttpStatus.gone;
        if (expired && recreation < maxSessionRecreations) {
          continue;
        }
        rethrow;
      }
    }
  }

  static int _parseCommittedBytes(String? rangeHeader) {
    if (rangeHeader == null || rangeHeader.isEmpty) return 0;
    final match = RegExp(r'bytes=\d+-(\d+)').firstMatch(rangeHeader);
    if (match == null) return 0;
    final end = int.tryParse(match.group(1)!);
    if (end == null || end < 0) return 0;
    return end + 1;
  }

  Future<Uint8List> _readChunk(File file, int offset, int maxBytes) async {
    final builder = BytesBuilder(copy: false);
    await for (final data in file.openRead(offset, offset + maxBytes)) {
      builder.add(data);
    }
    return builder.takeBytes();
  }

  Future<DriveItem> _uploadResumableChunks(
    Uri sessionUri,
    File file,
    int totalSize,
  ) async {
    var offset = 0;
    while (offset < totalSize) {
      final remaining = totalSize - offset;
      final targetLength =
          remaining < resumableChunkSize ? remaining : resumableChunkSize;
      final chunk = await _readChunk(file, offset, targetLength);
      if (chunk.isEmpty) {
        throw DriveException(
          'File troncato durante il caricamento all\'offset $offset su $totalSize',
        );
      }
      final end = offset + chunk.length - 1;
      final response = await _send(
        'PUT',
        sessionUri,
        acceptedStatuses: const {200, 201, 308},
        headers: {
          HttpHeaders.contentRangeHeader: 'bytes $offset-$end/$totalSize',
        },
        write: (request) async {
          request.contentLength = chunk.length;
          request.add(chunk);
        },
      );
      if (response.statusCode == HttpStatus.ok ||
          response.statusCode == HttpStatus.created) {
        return _item(response);
      }
      // HTTP 308 Resume Incomplete: avanza fino all'ultimo byte confermato.
      await _watch(response).drain<void>();
      final committed =
          _parseCommittedBytes(response.headers.value(HttpHeaders.rangeHeader));
      offset = committed > offset ? committed : offset + chunk.length;
    }

    // Se l'ultimo chunk ha risposto 308, interroga lo stato finale.
    final probe = await _send(
      'PUT',
      sessionUri,
      acceptedStatuses: const {200, 201},
      headers: {
        HttpHeaders.contentRangeHeader: 'bytes */$totalSize',
      },
    );
    return _item(probe);
  }

  /// Cambia il nome di un file o di una cartella, lasciandolo dov'è.
  Future<DriveItem> rename(String id, String name) => _json(
        'PATCH',
        _endpoint('/drive/v3/files/${Uri.encodeComponent(id)}', {
          'fields': _itemFields,
          'supportsAllDrives': 'true',
        }),
        {'name': name},
      );

  /// Sposta nel cestino: da lì si recupera per trenta giorni, ed è l'unico
  /// modo in cui l'app toglie qualcosa da Drive.
  Future<void> trash(String id) async {
    await _json(
      'PATCH',
      _endpoint('/drive/v3/files/$id', {
        'fields': 'id',
        'supportsAllDrives': 'true',
      }),
      {'trashed': true},
    );
  }

  static const String _permissionFields = 'id,type,role,emailAddress,expirationTime';

  Uri _permissions(String fileId, [String? permissionId, Map<String, String> query = const {}]) => _endpoint(
        '/drive/v3/files/$fileId/permissions${permissionId == null ? '' : '/$permissionId'}',
        {'supportsAllDrives': 'true', ...query},
      );

  /// Lascia leggere [folderId], e tutto ciò che contiene, a [email]. Serve
  /// lo scope completo ([driveWriteScope]).
  ///
  /// Nessuna email da Google: l'invito lo porta Kagami. Con [expiresAt] si
  /// chiede a Drive di togliere il permesso da solo; se Drive rifiuta la
  /// scadenza (non la concede a tutti gli account né a tutte le cartelle) il
  /// permesso si crea senza, e chi chiama lo vede da
  /// [DrivePermission.expiresAt] vuoto: il termine resta da far valere.
  Future<DrivePermission> share(String folderId, String email, {DateTime? expiresAt}) =>
      _expiring(expiresAt, (expiry) => _send(
            'POST',
            _permissions(folderId, null, const {
              'fields': _permissionFields,
              'sendNotificationEmail': 'false',
            }),
            write: _jsonBody({
              'type': 'user',
              'role': 'reader',
              'emailAddress': email,
              'expirationTime': ?expiry,
            }),
          ));

  /// Sposta la scadenza di un permesso che c'è già, o la toglie con
  /// [expiresAt] vuoto. Se il permesso non c'è più (Drive l'ha fatto scadere,
  /// o qualcuno l'ha tolto) è un [DriveException] con `status` 404, e chi
  /// chiama lo ricrea con [share]. La scadenza rifiutata vale come in [share].
  Future<DrivePermission> renewShare(String folderId, String permissionId, DateTime? expiresAt) =>
      _expiring(expiresAt, (expiry) => _send(
            'PATCH',
            _permissions(folderId, permissionId, {
              'fields': _permissionFields,
              if (expiry == null) 'removeExpiration': 'true',
            }),
            write: _jsonBody({'role': 'reader', 'expirationTime': ?expiry}),
          ));

  /// Una scrittura di permesso con la scadenza, e senza se Drive la rifiuta:
  /// un 400 o un 403 che non sia il permesso mancante dell'app
  /// ([DriveAuthRequired], che non ha `status`). Se il rifiuto era per altro,
  /// la seconda richiesta fallisce uguale ed è il suo errore a uscire.
  Future<DrivePermission> _expiring(
    DateTime? expiresAt,
    Future<HttpClientResponse> Function(String? expiry) write,
  ) async {
    Future<DrivePermission> run(String? expiry) async {
      final json = _decode(await utf8.decodeStream(_watch(await write(expiry))));
      if (json is! Map<String, Object?> || json['id'] is! String) {
        throw const DriveException('Risposta di Drive non valida');
      }
      return DrivePermission.fromJson(json);
    }

    if (expiresAt == null) return run(null);
    try {
      return await run(expiresAt.toUtc().toIso8601String());
    } on DriveException catch (error) {
      if (error.status != HttpStatus.badRequest && error.status != HttpStatus.forbidden) rethrow;
      return run(null);
    }
  }

  /// Ritira un permesso. Uno che non c'è più è già ritirato; ogni altro
  /// errore lancia, e allora il permesso va considerato ancora lì.
  Future<void> unshare(String folderId, String permissionId) async {
    try {
      await _watch(await _send('DELETE', _permissions(folderId, permissionId))).drain<void>();
    } on DriveException catch (error) {
      if (error.status != HttpStatus.notFound) rethrow;
    }
  }

  /// Tutti i permessi di [folderId], il proprietario compreso, come li
  /// elenca Drive: anche quelli dati a mano dal sito di Drive.
  Future<List<DrivePermission>> sharedWith(String folderId) async {
    final permissions = <DrivePermission>[];
    String? page;
    do {
      final json = _decode(await utf8.decodeStream(_watch(await _get(_permissions(folderId, null, {
        'fields': 'nextPageToken,permissions($_permissionFields)',
        'pageSize': '100',
        'pageToken': ?page,
      })))));
      if (json is! Map<String, Object?>) {
        throw const DriveException('Risposta di Drive non valida');
      }
      permissions.addAll((json['permissions'] as List? ?? const [])
          .whereType<Map<String, Object?>>()
          .where((row) => row['id'] is String)
          .map(DrivePermission.fromJson));
      page = json['nextPageToken'] as String?;
    } while (page != null);
    return permissions;
  }

  Future<DriveItem> _json(String method, Uri uri, Map<String, Object?> body) async =>
      _item(await _send(method, uri, write: _jsonBody(body)));

  static Future<void> Function(HttpClientRequest) _jsonBody(
    Map<String, Object?> json,
  ) =>
      (request) async {
        final bytes = utf8.encode(jsonEncode(json));
        request.headers.contentType = ContentType.json;
        request.contentLength = bytes.length;
        request.add(bytes);
      };

  Future<DriveItem> _item(HttpClientResponse response) async {
    final json = _decode(await utf8.decodeStream(_watch(response)));
    if (json is! Map<String, Object?> || json['id'] is! String) {
      throw const DriveException('Risposta di Drive non valida');
    }
    return DriveItem.fromJson(json);
  }

  void close() => _http.close(force: true);

  /// Le virgolette nelle ricerche di Drive: i titoli dei manga ne sono pieni.
  static String quote(String value) =>
      value.replaceAll(r'\', r'\\').replaceAll("'", r"\'");
}

/// La parte di Drive che serve alla sincronizzazione. Un'interfaccia perché
/// i test la fanno in memoria.
abstract interface class SyncRemote {
  /// I figli di più cartelle insieme.
  Future<List<DriveItem>> childrenOf(List<String> folderIds);

  Future<void> download(String id, File target);

  Future<DriveItem> upload(
    File file, {
    String? id,
    String? name,
    String? parentId,
    DateTime? modified,
  });

  Future<DriveItem> createFolder(String name, String parentId);

  Future<void> trash(String id);

  Future<DriveItem> rename(String id, String name);
}

/// [SyncRemote] con il client vero.
class DriveSyncRemote implements SyncRemote {
  const DriveSyncRemote(this.client);

  final DriveClient client;

  @override
  Future<List<DriveItem>> childrenOf(List<String> folderIds) => client.query(
        '(${folderIds.map((id) => "'${DriveClient.quote(id)}' in parents").join(' or ')}) '
        'and trashed = false',
      );

  @override
  Future<void> download(String id, File target) =>
      client.download(id, target);

  @override
  Future<DriveItem> upload(
    File file, {
    String? id,
    String? name,
    String? parentId,
    DateTime? modified,
  }) =>
      client.upload(
        file,
        id: id,
        name: name,
        parentId: parentId,
        modified: modified,
      );

  @override
  Future<DriveItem> createFolder(String name, String parentId) =>
      client.createFolder(name, parentId);

  @override
  Future<void> trash(String id) => client.trash(id);

  @override
  Future<DriveItem> rename(String id, String name) => client.rename(id, name);
}
