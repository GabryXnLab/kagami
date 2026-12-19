// Lettura in streaming dai siti (FASE-B6): le tavole di un capitolo non
// scaricato arrivano dal sito in una cache per capitolo, che resta leggibile
// offline finché il tetto non la butta.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:kagami_archive/archiver.dart' show fetchImage;
import 'package:kagami_archive/http.dart';
import 'package:kagami_archive/model.dart';
import 'package:kagami_archive/providers.dart';
import 'package:kagami_archive/stores.dart' show writeAtomically;
import 'package:kagami_archive/transport.dart' show TransportOffline;
import 'package:path/path.dart' as p;

/// Il sito non risponde: un [TransportOffline], perché `isNetworkFailure` lo
/// riconosca e il lettore riprovi da sé al ritorno della rete.
class SiteStreamOffline extends TransportOffline {
  const SiteStreamOffline() : super('Il sito non risponde');
}

/// Il prefisso degli indirizzi delle tavole in streaming:
/// `site:<sito>/<serie>/<capitolo>/<n>`, con gli id come in [SiteChapterStore.keyOf].
/// Il decodificatore e le fasce li risolvono in un file con [siteFileOf].
const String sitePrefix = 'site:';

bool isSiteAddress(String address) => address.startsWith(sitePrefix);

/// Il file della tavola [address], dal [SiteChapterStore.instance].
Future<String> siteFileOf(String address) {
  final store = SiteChapterStore.instance;
  if (store == null) return Future.error(StateError('Lettura dai siti non disponibile'));
  return store.fileOf(address);
}

/// User agent e cookie (per host) della WebView che ha superato la verifica
/// anti-bot del sito: le tavole passano solo con questi, come per «Scarica».
typedef SitePass = ({String userAgent, Map<String, String> cookies});

/// Il client dell'archiviatore per [provider], con la verifica [pass] se c'è.
ProviderHttp siteHttpFor(Provider provider, SitePass? pass) => pass == null
    ? SiteHttp(provider.allowedHost, publicOnly: !provider.builtIn)
    : SiteHttp(
        provider.allowedHost,
        publicOnly: !provider.builtIn,
        userAgent: pass.userAgent,
        cookies: (uri) => pass.cookies[uri.host],
      );

/// Un capitolo aperto: le sue tavole come il sito le elenca e la cartella
/// della cache dove arrivano.
class SiteChapter {
  SiteChapter._(this.provider, this.chapterId, this.key, this.directory, this.referer, this.pages, {required bool cached})
      : _stale = cached;

  final Provider provider;
  final String chapterId;

  /// Il nome del capitolo per [SiteChapterStore.trim]: `keep` lo contiene.
  final String key;
  final Directory directory;

  /// La pagina del capitolo sul sito, mandata come `Referer` con le tavole.
  final String referer;
  List<Page> pages;

  /// L'elenco viene da `pages.json` e non è ancora stato riletto: i suoi
  /// indirizzi possono essere scaduti.
  bool _stale;
  Future<void>? _relisting;

  /// Gli indirizzi `site:` delle tavole, nell'ordine del capitolo: sono i
  /// percorsi delle fasce.
  List<String> get addresses => [for (var i = 0; i < pages.length; i++) '$sitePrefix$key/$i'];
}

class SiteChapterStore {
  /// [root] è la cartella della cache (`<cache>/site-stream`); [httpFor] per
  /// le prove, di norma il client dell'archiviatore.
  SiteChapterStore(this.root, {ProviderHttp Function(Provider provider, SitePass? pass)? httpFor})
      : _httpFor = httpFor ?? siteHttpFor;

  /// Quello dell'app, per [siteFileOf]: lo imposta chi la avvia.
  static SiteChapterStore? instance;

  static const String pagesFile = 'pages.json';
  static const int parallel = 3;

  final Directory root;
  final ProviderHttp Function(Provider provider, SitePass? pass) _httpFor;
  final Map<String, ProviderHttp> _clients = {};

  /// L'ultima verifica superata per sito, per id.
  final Map<String, SitePass> _passes = {};

  final List<_Job> _queue = [];
  final Map<String, _Job> _jobs = {};

  /// I capitoli aperti, per chiave: è da qui che un indirizzo `site:` trova
  /// sito, elenco e `Referer`.
  final Map<String, SiteChapter> _opened = {};
  int _running = 0;

  ProviderHttp _http(Provider provider) => _clients[provider.id] ??= _httpFor(provider, _passes[provider.id]);

  /// Da qui in poi le richieste a [provider] passano con la verifica [pass].
  /// Il client vecchio non si chiude: le tavole in volo finiscono con lui, e
  /// le sue connessioni scadono da sole.
  void usePass(Provider provider, SitePass pass) {
    _passes[provider.id] = pass;
    _clients.remove(provider.id);
  }

  /// Un nome di cartella da un id del sito: un id con `/` o `..` resta dentro.
  static String _segment(String id) {
    final encoded = Uri.encodeComponent(id);
    return encoded.startsWith('.') ? '%2E${encoded.substring(1)}' : encoded;
  }

  static String keyOf(String siteId, String seriesId, String chapterId) =>
      p.posix.join(_segment(siteId), _segment(seriesId), _segment(chapterId));

  Directory _dir(String key) => Directory(p.joinAll([root.path, ...p.posix.split(key)]));

  /// Apre [chapter]: l'elenco delle tavole dalla cache se c'è, altrimenti dal
  /// sito, salvato in `pages.json`. Segna il capitolo come letto adesso.
  Future<SiteChapter> open(Provider provider, String seriesId, Chapter chapter) async {
    final key = keyOf(provider.id, seriesId, chapter.id);
    final dir = _dir(key);
    final list = File(p.join(dir.path, pagesFile));
    var cached = await _readPages(list);
    final fromCache = cached != null;
    if (cached == null) {
      final ChapterContent content;
      try {
        content = await provider.fetchPages(chapter, _http(provider));
      } on ProviderOffline {
        throw const SiteStreamOffline();
      }
      cached = (referer: chapter.url, pages: content.pages);
      await _writePages(list, chapter.url, content.pages);
    } else {
      await list.setLastModified(DateTime.now());
    }
    return _opened[key] =
        SiteChapter._(provider, chapter.id, key, dir, cached.referer, cached.pages, cached: fromCache);
  }

  static Future<void> _writePages(File list, String referer, List<Page> pages) =>
      writeAtomically(list, utf8.encode(jsonEncode({
        'referer': referer,
        'pages': [
          for (final page in pages) {'url': page.url, 'width': page.width, 'height': page.height},
        ],
      })));

  /// Rilegge dal sito l'elenco di [chapter], una volta sola anche se più
  /// tavole lo chiedono insieme: un sito che firma gli indirizzi delle tavole
  /// li fa scadere, e quelli di `pages.json` rispondono 403 o 404.
  Future<void> _relist(SiteChapter chapter) => chapter._relisting ??= () async {
        chapter._stale = false;
        final ChapterContent content;
        try {
          content = await chapter.provider.fetchPages(
            Chapter(chapter.chapterId, '', '', chapter.referer),
            _http(chapter.provider),
          );
        } on ProviderOffline {
          // Senza rete la rilettura non è stata fatta: si potrà rifare.
          chapter._stale = true;
          chapter._relisting = null;
          throw const SiteStreamOffline();
        }
        chapter.pages = content.pages;
        await _writePages(File(p.join(chapter.directory.path, pagesFile)), chapter.referer, content.pages);
      }();

  /// La pagina della serie [url] col client del sito, senza WebView: lancia
  /// [CloudflareChallenge] se il sito vuole la verifica.
  Future<Series> fetchSeries(Provider provider, String url) async {
    try {
      return await provider.fetchSeries(url, _http(provider));
    } on ProviderOffline {
      throw const SiteStreamOffline();
    }
  }

  /// La tavola e il capitolo di un indirizzo `site:`, se il capitolo è stato
  /// aperto con [open].
  (SiteChapter, int)? _locate(String address) {
    final body = address.substring(sitePrefix.length);
    final slash = body.lastIndexOf('/');
    if (slash < 0) return null;
    final index = int.tryParse(body.substring(slash + 1));
    final chapter = _opened[body.substring(0, slash)];
    if (index == null || chapter == null || index < 0 || index >= chapter.pages.length) return null;
    return (chapter, index);
  }

  /// Il file della tavola [address], scaricandola se serve (come [page]).
  Future<String> fileOf(String address) async {
    final (chapter, index) = _locate(address) ?? (throw StateError('Tavola di un capitolo non aperto: $address'));
    return (await page(chapter, index)).path;
  }

  /// Il file della tavola [address] se è già arrivata, senza aspettare.
  String? peek(String address) {
    final found = _locate(address);
    return found == null ? null : _ready(found.$1.directory, found.$2)?.path;
  }

  static Future<({String referer, List<Page> pages})?> _readPages(File file) async {
    final Object? data;
    try {
      data = jsonDecode(await file.readAsString());
    } on IOException {
      return null;
    } on FormatException {
      return null;
    }
    if (data is! Map || data['referer'] is! String || data['pages'] is! List) return null;
    return (
      referer: data['referer'] as String,
      pages: [
        for (final page in data['pages'] as List)
          if (page is Map && page['url'] is String)
            Page(page['url'] as String, page['width'] as int?, page['height'] as int?),
      ],
    );
  }

  /// La tavola già arrivata, se c'è: `<index>.<estensione>`.
  static File? _ready(Directory dir, int index) {
    if (!dir.existsSync()) return null;
    final prefix = '$index.';
    for (final entry in dir.listSync()) {
      final name = p.basename(entry.path);
      if (entry is File && name.startsWith(prefix) && !name.endsWith('.tmp')) {
        return entry;
      }
    }
    return null;
  }

  /// La tavola [index] (da 0) di [chapter], dalla cache o dal sito: passa
  /// davanti a quelle in coda.
  Future<File> page(SiteChapter chapter, int index) {
    if (_ready(chapter.directory, index) case final file?) return Future.value(file);
    final job = _job(chapter, index);
    _queue.remove(job);
    if (!job.started) _queue.insert(0, job);
    _pump();
    return job.done.future;
  }

  /// Mette in coda, dietro alle tavole chieste, quelle che mancano di
  /// [chapter]: da [from] alla fine, poi le precedenti a ritroso.
  void prefetch(SiteChapter chapter, {int from = 0}) {
    final order = [
      for (var i = from; i < chapter.pages.length; i++) i,
      for (var i = from - 1; i >= 0; i--) i,
    ];
    for (final index in order) {
      if (_ready(chapter.directory, index) != null) continue;
      final job = _job(chapter, index);
      if (!job.started && !_queue.contains(job)) _queue.add(job);
    }
    _pump();
  }

  /// Quando nessuna tavola di [chapter] è più in coda o in arrivo: ognuna
  /// è pronta o è finita in errore.
  Future<void> settled(SiteChapter chapter) async {
    while (true) {
      final pending = [
        for (final job in _jobs.values)
          if (job.chapter.key == chapter.key && !job.done.isCompleted) job.done.future.then<void>((_) {}, onError: (_) {}),
      ];
      if (pending.isEmpty) return;
      await Future.wait(pending);
    }
  }

  /// Quando nessuna tavola di nessun capitolo è più in coda o in arrivo: il
  /// precarico del capitolo dopo continua a scrivere anche a lettura finita.
  Future<void> idle() async {
    while (true) {
      final pending = [
        for (final job in _jobs.values)
          if (!job.done.isCompleted) job.done.future.then<void>((_) {}, onError: (_) {}),
      ];
      if (pending.isEmpty) return;
      await Future.wait(pending);
    }
  }

  _Job _job(SiteChapter chapter, int index) {
    final id = '${chapter.key}#$index';
    return _jobs[id] ??= _Job(id, chapter, index)..done.future.ignore();
  }

  void _pump() {
    while (_running < parallel && _queue.isNotEmpty) {
      final job = _queue.removeAt(0)..started = true;
      _running++;
      unawaited(_download(job).then(job.done.complete, onError: job.done.completeError).whenComplete(() {
        _running--;
        _jobs.remove(job.id);
        _pump();
      }));
    }
  }

  Future<({Uint8List body, String extension})> _fetch(SiteChapter chapter, int index) async {
    final page = chapter.pages[index];
    chapter.provider.validateUrl(page.url);
    try {
      return await fetchImage(_http(chapter.provider), page.url, chapter.referer);
    } on ProviderOffline {
      throw const SiteStreamOffline();
    }
  }

  Future<File> _download(_Job job) async {
    final chapter = job.chapter;
    final asked = chapter.pages[job.index].url;
    ({Uint8List body, String extension}) image;
    try {
      image = await _fetch(chapter, job.index);
    } on HttpStatusError catch (error) {
      if ((error.status != 403 && error.status != 404) || (!chapter._stale && chapter._relisting == null)) rethrow;
      await _relist(chapter);
      // Un indirizzo che l'elenco nuovo non cambia non si richiede.
      if (job.index >= chapter.pages.length || chapter.pages[job.index].url == asked) rethrow;
      image = await _fetch(chapter, job.index);
    }
    final file = File(p.join(chapter.directory.path, '${job.index}${image.extension}'));
    await writeAtomically(file, image.body);
    return file;
  }

  /// Se [chapter] si apre senza rete: elenco e tutte le tavole in cache.
  bool isCachedOffline(String siteId, String seriesId, String chapterId) {
    final dir = _dir(keyOf(siteId, seriesId, chapterId));
    final File list = File(p.join(dir.path, pagesFile));
    if (!list.existsSync()) return false;
    final Object? data;
    try {
      data = jsonDecode(list.readAsStringSync());
    } on FormatException {
      return false;
    }
    if (data is! Map || data['pages'] is! List) return false;
    final count = (data['pages'] as List).length;
    for (var i = 0; i < count; i++) {
      if (_ready(dir, i) == null) return false;
    }
    return true;
  }

  /// Butta capitoli interi, il meno recentemente aperto per primo, finché la
  /// cache non sta in [maxBytes]; mai quelli in [keep] (chiavi di [SiteChapter.key]).
  Future<void> trim({required int maxBytes, Set<String> keep = const {}}) async {
    if (!await root.exists()) return;
    final chapters = <({String key, Directory dir, DateTime used, int bytes})>[];
    var total = 0;
    for (final site in root.listSync().whereType<Directory>()) {
      for (final series in site.listSync().whereType<Directory>()) {
        for (final dir in series.listSync().whereType<Directory>()) {
          var bytes = 0;
          for (final file in dir.listSync().whereType<File>()) {
            bytes += file.lengthSync();
          }
          final list = File(p.join(dir.path, pagesFile));
          final used = list.existsSync() ? list.lastModifiedSync() : dir.statSync().modified;
          final key = p.posix.joinAll(p.split(p.relative(dir.path, from: root.path)));
          chapters.add((key: key, dir: dir, used: used, bytes: bytes));
          total += bytes;
        }
      }
    }
    chapters.sort((a, b) => a.used.compareTo(b.used));
    for (final chapter in chapters) {
      if (total <= maxBytes) break;
      if (keep.contains(chapter.key)) continue;
      await chapter.dir.delete(recursive: true);
      total -= chapter.bytes;
    }
  }

  void close() {
    for (final client in _clients.values) {
      if (client is SiteHttp) client.close();
    }
    _clients.clear();
  }
}

class _Job {
  _Job(this.id, this.chapter, this.index);

  final String id;
  final SiteChapter chapter;
  final int index;
  final Completer<File> done = Completer<File>();
  bool started = false;
}
