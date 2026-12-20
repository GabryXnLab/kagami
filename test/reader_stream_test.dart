// Il tocco su un capitolo solo del sito (FASE-B6, punto 3a): dal capitolo
// della scheda agli indirizzi `site:` che il lettore mette nelle fasce, sulla
// cassetta MangaK del capitolo 132 di Infinite Mage (13 tavole).
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:kagami/src/data/site_stream.dart';
import 'package:kagami/src/format/malf.dart';
import 'package:kagami/src/ui/archive_flow.dart' show InspectedSeries;
import 'package:kagami/src/ui/browser_check_page.dart' show BrowserPass;
import 'package:kagami/src/ui/reader_stream.dart';
import 'package:kagami_archive/cassette.dart';
import 'package:kagami_archive/declarative.dart';
import 'package:kagami_archive/http.dart';
import 'package:kagami_archive/model.dart';

const _cassette = 'packages/kagami_archive/test/fixtures/sites/mangak/2026-12-19-tx-hosts';
const _seriesUrl = 'https://mangak.io/titles/Z8akwoDd-infinite-mage';

/// Il 133, che la cassetta non ha: si risponde con la pagina del 132 rinominata.
const _next = '9YrNERVY';
const _nextUrl = 'https://mangak.io/titles/Z8akwoDd-infinite-mage/9YrNERVY-chapter-133';
const _currentUrl = 'https://mangak.io/titles/Z8akwoDd-infinite-mage/j81vxA6Y-chapter-132';

ChapterEntry _row(String id, int order, {bool readable = false}) => ChapterEntry(
      id: id,
      order: order,
      archived: readable,
      complete: readable,
      pageCount: readable ? 13 : 0,
      bytes: 0,
      path: readable ? 'chapters/$id' : null,
    );

SeriesIndex _index(List<ChapterEntry> chapters) => SeriesIndex(
      key: 'mangak:Z8akwoDd',
      title: 'Infinite Mage',
      releaseStatus: ReleaseStatus.ongoing,
      signature: '',
      chapters: chapters,
    );

/// Le tavole, che la cassetta non ha: un PNG di 1×1.
final Uint8List _png = Uint8List.fromList([
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52, //
  0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01, 0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4,
  0x89, 0x00, 0x00, 0x00, 0x0D, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0x60, 0x60, 0x60, 0xF8,
  0x0F, 0x00, 0x01, 0x04, 0x01, 0x00, 0x5F, 0xE5, 0xC3, 0x4B, 0x00, 0x00, 0x00, 0x00, 0x49, 0x45,
  0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82,
]);

class _Net implements ProviderHttp {
  _Net(this.replay);

  final ReplayHttp replay;
  bool offline = false;

  /// Se c'è, le tavole aspettano che si completi.
  Completer<void>? gate;

  @override
  Future<HttpResult> get(String url, {int limit = 2000000, String? referer}) async {
    if (offline) throw const ProviderOffline();
    if (url == _nextUrl) {
      final page = await replay.get(_currentUrl, limit: limit, referer: referer);
      final html = utf8
          .decode(page.body)
          .replaceAll('j81vxA6Y', _next)
          .replaceAll('chapter-132', 'chapter-133')
          .replaceAll('Chapter 132', 'Chapter 133');
      return (body: Uint8List.fromList(utf8.encode(html)), contentType: page.contentType);
    }
    if (replay.cassette.entries.containsKey(url)) return replay.get(url, limit: limit, referer: referer);
    await gate?.future;
    return (body: _png, contentType: 'image/png');
  }

  @override
  Future<bool> imageExists(String url, {required String referer}) => throw UnimplementedError();

  @override
  Future<Map<String, Object?>> json(String url) {
    if (offline) throw const ProviderOffline();
    return replay.json(url);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final provider = DeclarativeProvider.parse(File('catalog/sites/mangak.json').readAsStringSync());
  late Directory root;
  late _Net net;
  late SiteChapterStore store;
  var asked = 0;

  Future<Series> series() {
    asked++;
    return provider.fetchSeries(_seriesUrl, net);
  }

  setUp(() async {
    root = await Directory.systemTemp.createTemp('reader-stream');
    net = _Net(ReplayHttp.load(Directory(_cassette)));
    store = SiteChapterStore(root, httpFor: (_, _) => net);
    asked = 0;
  });

  tearDown(() async {
    await store.idle();
    await root.delete(recursive: true);
  });

  Future<StreamedChapter> target() => streamTarget(
        store: store,
        provider: provider,
        seriesKey: 'mangak:Z8akwoDd',
        chapterId: 'j81vxA6Y',
        series: series,
      );

  test('un capitolo solo del sito si apre con gli indirizzi site: delle sue tavole', () async {
    final opened = await openStreamed(store, await target());
    expect(asked, 1);
    expect(opened.files, hasLength(13));
    expect(opened.files, everyElement(startsWith('site:mangak/Z8akwoDd/j81vxA6Y/')));
    expect(opened.files.first, 'site:mangak/Z8akwoDd/j81vxA6Y/0');
    expect([for (final page in opened.pages) page.file], opened.files);
    // Il lettore li risolve dal capitolo aperto.
    SiteChapterStore.instance = store;
    addTearDown(() => SiteChapterStore.instance = null);
    expect(await File(await siteFileOf(opened.files[5])).readAsBytes(), _png);
  });

  test('un capitolo tutto in cache si riapre senza chiedere la serie al sito', () async {
    final opened = await openStreamed(store, await target());
    await Future.wait([for (var i = 0; i < opened.files.length; i++) store.page(opened.chapter, i)]);
    net.offline = true;
    store = SiteChapterStore(root, httpFor: (_, _) => net);
    final again = await openStreamed(store, await target());
    expect(asked, 1);
    expect(again.files, opened.files);
  });

  test('le tavole di un sito ci sono per definizione, come quelle di Drive', () async {
    expect(await pagesArrived('site:mangak/Z8akwoDd/j81vxA6Y/0'), isTrue);
    expect(await pagesArrived('${root.path}/manca.png'), isFalse);
  });

  test('un errore del sito sulla tavola dice il sito, non «non sincronizzata»', () {
    expect(
      siteProblemText(const ProviderChanged('tavola fuori dai domini'), provider: provider),
      'Il sito ${provider.name} non funziona: è cambiato e Kagami va aggiornato.\ntavola fuori dai domini',
    );
    expect(siteProblemText(HttpStatusError(404)), HttpStatusError(404).message);
    expect(siteProblemText(const SiteStreamOffline()), 'Nessuna connessione: il sito non risponde.');
  });

  group('avanti e indietro, precarico e tetto (punto 3b1)', () {
    StreamSource source() => StreamSource(
          store: store,
          provider: provider,
          seriesKey: 'mangak:Z8akwoDd',
          seriesUrl: _seriesUrl,
          series: () async => InspectedSeries(await series(), const {}),
        );

    StreamReading reading({int maxBytes = 1 << 30, bool Function()? may}) =>
        StreamReading(source(), maxBytes: maxBytes, mayPrefetch: may ?? () => true);

    final current = _row('j81vxA6Y', 1);
    final downloaded = _row('oDbBWjxD', 0, readable: true);
    final next = _row(_next, 2);

    bool opened(String chapterId) =>
        File('${root.path}/${SiteChapterStore.keyOf('mangak', 'Z8akwoDd', chapterId)}/pages.json').existsSync();

    test('con un sito si va fra tutti i capitoli, e lo scaricato si legge dal telefono', () {
      final index = _index([next, current, downloaded]);
      final order = readingOrder(index, streaming: true);
      expect([for (final row in order) row.id], ['oDbBWjxD', 'j81vxA6Y', _next]);
      // Dal 131 scaricato al 132 e al 133, che non lo sono: dal sito.
      expect(readsFromSite(order[0], streaming: true), isFalse);
      expect(readsFromSite(order[1], streaming: true), isTrue);
      expect(readsFromSite(order[2], streaming: true), isTrue);
      // Senza sito restano i leggibili, e il numero si conta su quelli.
      expect([for (final row in readingOrder(index, streaming: false)) row.id], ['oDbBWjxD']);
      expect(readsFromSite(current, streaming: false), isFalse);
    });

    test('il capitolo dopo, non scaricato, si apre in streaming dal sito', () async {
      final stream = reading();
      final pages = await stream.open(_next);
      expect(pages.files, everyElement(startsWith('site:mangak/Z8akwoDd/$_next/')));
      expect(pages.files, hasLength(13));
      // Aperto, il capitolo mette in coda tutte le tavole: arrivano tutte. Si
      // aspetta che finiscano, altrimenti la pulizia della cartella del test
      // corre contro le loro scritture.
      await store.settled(pages.chapter);
      expect(store.isCachedOffline('mangak', 'Z8akwoDd', _next), isTrue);
    });

    test('il precarico parte solo alla soglia e col capitolo aperto finito', () async {
      net.gate = Completer<void>();
      final stream = reading();
      final pages = await stream.open(current.id);
      expect(pages.files, hasLength(13));

      stream.onPage(current.id, page: 8, count: 13, next: next);
      await pumpEventQueue();
      expect(stream.ahead, isNull);
      expect(opened(_next), isFalse);

      // Alla soglia, ma con le tavole del 132 ancora in arrivo: si aspetta.
      stream.onPage(current.id, page: 9, count: 13, next: next);
      await pumpEventQueue();
      expect(stream.ahead, isNull);
      expect(opened(_next), isFalse);

      net.gate!.complete();
      await store.settled(pages.chapter);
      await pumpEventQueue();
      expect(stream.ahead, _next);
      final ahead = await stream.open(_next);
      expect(opened(_next), isTrue);
      await store.settled(ahead.chapter);
    });

    test('niente precarico di uno scaricato, né quando non è permesso', () async {
      final stream = reading();
      await stream.open(current.id);
      stream.onPage(current.id, page: 12, count: 13, next: downloaded);
      await pumpEventQueue();
      expect(stream.ahead, isNull);

      final blocked = reading(may: () => false);
      final pages = await blocked.open(current.id);
      blocked.onPage(current.id, page: 12, count: 13, next: next);
      await store.settled(pages.chapter);
      await pumpEventQueue();
      expect(blocked.ahead, isNull);
      expect(opened(_next), isFalse);
    });

    test('aperto da uno scaricato, il capitolo dopo non scaricato si apre dal sito', () async {
      final index = _index([next, current, downloaded]);
      final order = readingOrder(index, streaming: true);
      // Dal 131 scaricato il successivo è il 132, che si legge dal sito.
      expect(order[1].id, current.id);
      expect(readsFromSite(order[1], streaming: true), isTrue);

      final stream = reading();
      await stream.start(downloaded.id);
      // In fondo allo scaricato si precarica il 132 senza far comparire la
      // verifica: la serie la chiede lo store, non la scheda.
      stream.onPage(downloaded.id, page: 12, count: 13, next: current);
      await pumpEventQueue();
      expect(stream.ahead, current.id);
      final pages = await stream.open(current.id);
      expect(pages.files, everyElement(startsWith('site:mangak/Z8akwoDd/j81vxA6Y/')));
      expect(asked, 0);
      await store.settled(pages.chapter);
    });

    test('la verifica superata nella scheda passa alle tavole', () async {
      final passes = <SitePass?>[];
      store = SiteChapterStore(root, httpFor: (_, pass) {
        passes.add(pass);
        return net;
      });
      final stream = StreamReading(
        StreamSource(
          store: store,
          provider: provider,
          seriesKey: 'mangak:Z8akwoDd',
          seriesUrl: _seriesUrl,
          series: () async => InspectedSeries(
            await provider.fetchSeries(_seriesUrl, net),
            const {},
            pass: BrowserPass(html: Uint8List(0), userAgent: 'WebView', cookies: const {'mangak.io': 'cf=1'}),
          ),
        ),
        maxBytes: 1 << 30,
        mayPrefetch: () => true,
      );
      final pages = await stream.open(current.id);
      await store.page(pages.chapter, 0);
      expect(passes.last, (userAgent: 'WebView', cookies: const {'mangak.io': 'cf=1'}));
      await store.settled(pages.chapter);
    });

    test('su rete a consumo si precarica solo con «anche con i dati»', () {
      expect(mayPrefetchAhead(onData: false), isTrue);
      expect(mayPrefetchAhead(metered: false, onData: false), isTrue);
      expect(mayPrefetchAhead(metered: true, onData: false), isFalse);
      expect(mayPrefetchAhead(metered: true, onData: true), isTrue);
    });

    test('il tetto butta i capitoli vecchi, mai quello aperto né il successivo in precarico', () async {
      final old = Directory('${root.path}/${SiteChapterStore.keyOf('mangak', 'Z8akwoDd', 'vecchio')}')
        ..createSync(recursive: true);
      File('${old.path}/0.png').writeAsBytesSync(_png);
      File('${old.path}/pages.json')
        ..writeAsStringSync('{"referer":"x","pages":[]}')
        ..setLastModifiedSync(DateTime(2020));

      final stream = reading(maxBytes: 0);
      await stream.start(current.id);
      expect(old.existsSync(), isFalse);

      final pages = await stream.open(current.id);
      stream.onPage(current.id, page: 12, count: 13, next: next);
      await store.settled(pages.chapter);
      await pumpEventQueue();
      final ahead = await stream.open(_next);
      await store.settled(ahead.chapter);

      // Si chiude il 132 andando al 131 scaricato: restano il 131 (non in
      // cache) e il 133 in precarico, il 132 va.
      await stream.leave(current.id, to: downloaded.id);
      expect(opened(current.id), isFalse);
      expect(opened(_next), isTrue);

      // Si chiude il lettore sul 133: lui resta, anche oltre il tetto.
      final last = reading(maxBytes: 0);
      await last.open(_next);
      await last.leave(_next);
      expect(opened(_next), isTrue);
    });
  });
}
