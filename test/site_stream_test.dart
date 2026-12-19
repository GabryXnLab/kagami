// SiteChapterStore sulla cassetta MangaK del capitolo 132 di Infinite Mage
// (13 tavole): le tavole, che la cassetta non ha, le dà la rete finta.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:kagami/src/data/network.dart';
import 'package:kagami/src/data/page_decoder.dart';
import 'package:kagami/src/data/site_stream.dart';
import 'package:kagami/src/ui/page_bands.dart';
import 'package:kagami/src/ui/reader_stream.dart' show siteProblemText;
import 'package:kagami_archive/cassette.dart';
import 'package:kagami_archive/declarative.dart';
import 'package:kagami_archive/drive.dart' show isNetworkFailure;
import 'package:kagami_archive/http.dart';
import 'package:kagami_archive/model.dart';
import 'package:path/path.dart' as p;

const _cassette = 'packages/kagami_archive/test/fixtures/sites/mangak/2026-12-19-tx-hosts';
/// Una tavola vera, larga il doppio che alta: le fasce la decodificano.
late final Uint8List _png;

Future<Uint8List> _encodePng(int width, int height) async {
  final recorder = ui.PictureRecorder();
  ui.Canvas(recorder).drawRect(
    ui.Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
    ui.Paint()..color = const ui.Color(0xFF336699),
  );
  final image = await recorder.endRecording().toImage(width, height);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return data!.buffer.asUint8List();
}

class _Net implements ProviderHttp {
  _Net(this.replay);

  final ReplayHttp replay;
  bool offline = false;
  final Set<String> failing = {};

  /// Tavole che il sito rifiuta: un errore del sito, non della rete.
  final Set<String> refused = {};
  final List<String> asked = [];

  /// Le pagine della cassetta chieste: quella del capitolo dà l'elenco.
  final List<String> listed = [];

  /// Tavole dietro la verifica anti-bot; indirizzi scaduti (403).
  final Set<String> challenged = {};
  final Set<String> expired = {};
  Completer<void>? gate;

  @override
  Future<HttpResult> get(String url, {int limit = 2000000, String? referer}) async {
    if (offline) throw const ProviderOffline();
    if (replay.cassette.entries.containsKey(url)) {
      listed.add(url);
      return replay.get(url, limit: limit, referer: referer);
    }
    asked.add(url);
    await gate?.future;
    if (failing.contains(url)) throw const ProviderOffline();
    if (refused.contains(url)) throw HttpStatusError(404);
    if (challenged.contains(url)) throw const CloudflareChallenge();
    if (expired.contains(url)) throw HttpStatusError(403);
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
  setUpAll(() async => _png = await _encodePng(4, 2));

  final provider = DeclarativeProvider.parse(File('catalog/sites/mangak.json').readAsStringSync());
  late Directory root;
  late _Net net;
  late SiteChapterStore store;
  late Chapter chapter;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('site-stream');
    net = _Net(ReplayHttp.load(Directory(_cassette)));
    store = SiteChapterStore(root, httpFor: (_, _) => net);
    final series = await provider.fetchSeries('https://mangak.io/titles/Z8akwoDd-infinite-mage', net);
    chapter = series.chapters.firstWhere((c) => c.id == 'j81vxA6Y');
  });

  tearDown(() async {
    await store.idle();
    await root.delete(recursive: true);
  });

  Future<void> readAll(SiteChapter opened) =>
      Future.wait([for (var i = 0; i < opened.pages.length; i++) store.page(opened, i)]);

  List<String> names(SiteChapter opened) => [for (final e in opened.directory.listSync()) p.basename(e.path)];

  test('apre il capitolo, le tavole arrivano in cache e non si riscaricano', () async {
    final opened = await store.open(provider, 'Z8akwoDd', chapter);
    expect(opened.pages, hasLength(13));
    expect(File(p.join(opened.directory.path, SiteChapterStore.pagesFile)).existsSync(), isTrue);
    expect(store.isCachedOffline('mangak', 'Z8akwoDd', 'j81vxA6Y'), isFalse);
    await readAll(opened);
    expect(net.asked, hasLength(13));
    expect(store.isCachedOffline('mangak', 'Z8akwoDd', 'j81vxA6Y'), isTrue);
    final again = await store.page(opened, 4);
    expect(p.basename(again.path), '4.png');
    expect(net.asked, hasLength(13));
  });

  test('offline dopo la lettura il capitolo si apre lo stesso', () async {
    await readAll(await store.open(provider, 'Z8akwoDd', chapter));
    net.offline = true;
    final fresh = SiteChapterStore(root, httpFor: (_, _) => net);
    final opened = await fresh.open(provider, 'Z8akwoDd', chapter);
    expect(opened.pages, hasLength(13));
    expect(await fresh.page(opened, 12).then((f) => f.readAsBytes()), _png);
  });

  test('senza rete e senza cache: un errore che isNetworkFailure riconosce', () async {
    net.offline = true;
    await expectLater(store.open(provider, 'Z8akwoDd', chapter), throwsA(predicate(isNetworkFailure)));
  });

  test('una tavola interrotta non lascia file monchi e si riprova', () async {
    final opened = await store.open(provider, 'Z8akwoDd', chapter);
    net.failing.add(opened.pages[3].url);
    await expectLater(store.page(opened, 3), throwsA(predicate(isNetworkFailure)));
    expect(names(opened).where((n) => n.startsWith('3.')), isEmpty);
    expect(names(opened).where((n) => n.endsWith('.tmp') || n.endsWith('.part')), isEmpty);
    net.failing.clear();
    expect(p.basename((await store.page(opened, 3)).path), '3.png');
  });

  test('la tavola chiesta passa davanti a quelle in coda, tre alla volta', () async {
    final opened = await store.open(provider, 'Z8akwoDd', chapter);
    net.gate = Completer<void>();
    store.prefetch(opened);
    // Prima delle richieste lo store tocca il disco davvero: un numero fisso
    // di giri della coda non basta sotto il carico della suite intera.
    await Future.doWhile(() async {
      if (net.asked.length >= 3) return false;
      await Future<void>.delayed(const Duration(milliseconds: 5));
      return true;
    }).timeout(const Duration(seconds: 10));
    await pumpEventQueue();
    expect(net.asked, [for (var i = 0; i < 3; i++) opened.pages[i].url]);
    final wanted = store.page(opened, 10);
    net.gate!.complete();
    await wanted;
    expect(net.asked[3], opened.pages[10].url);
    // Il precarico continua: si aspetta che finisca, o il tearDown cancella
    // la cartella mentre una tavola ci si sta scrivendo.
    await Future.wait([for (var i = 0; i < opened.pages.length; i++) store.page(opened, i)]);
  });

  test('il tetto butta il capitolo meno recente, mai quelli in keep', () async {
    final opened = <SiteChapter>[];
    for (final (i, series) in ['a', 'b', 'c'].indexed) {
      final one = await store.open(provider, series, chapter);
      await readAll(one);
      await File(p.join(one.directory.path, SiteChapterStore.pagesFile))
          .setLastModified(DateTime(2026, 12, 1 + i));
      opened.add(one);
    }
    int size(SiteChapter c) =>
        c.directory.listSync().whereType<File>().fold(0, (sum, f) => sum + f.lengthSync());
    // C'è posto per due: va via «b», perché «a», il più vecchio, è da tenere.
    await store.trim(maxBytes: size(opened[0]) * 2, keep: {opened[0].key});
    expect([for (final c in opened) c.directory.existsSync()], [true, false, true]);
    await store.trim(maxBytes: size(opened[0]));
    expect([for (final c in opened) c.directory.existsSync()], [false, false, true]);
  });

  test('una tavola fuori dai domini del sito è rifiutata senza chiederla', () async {
    final dir = Directory(p.join(root.path, 'mangak', 'Z8akwoDd', 'j81vxA6Y'))..createSync(recursive: true);
    File(p.join(dir.path, SiteChapterStore.pagesFile)).writeAsStringSync(jsonEncode({
      'referer': chapter.url,
      'pages': [
        {'url': 'https://evil.example/1.png'},
      ],
    }));
    final opened = await store.open(provider, 'Z8akwoDd', chapter);
    await expectLater(
      store.page(opened, 0),
      throwsA(isA<ProviderError>().having(isNetworkFailure, 'di rete', isFalse)),
    );
    expect(net.asked, isEmpty);
  });

  test('dopo la verifica le tavole passano con user agent e cookie della WebView', () async {
    final passes = <SitePass?>[];
    store = SiteChapterStore(root, httpFor: (provider, pass) {
      passes.add(pass);
      return net;
    });
    final opened = await store.open(provider, 'Z8akwoDd', chapter);
    await store.page(opened, 0);
    const pass = (userAgent: 'Mozilla/5.0 WebView', cookies: {'mangak.io': 'cf_clearance=abc'});
    store.usePass(provider, pass);
    await store.page(opened, 1);
    expect(passes, [null, pass]);

    // Il client vero, quello dell'archiviatore, li manda come «Scarica».
    final http = siteHttpFor(provider, pass) as SiteHttp;
    addTearDown(http.close);
    expect(http.userAgent, 'Mozilla/5.0 WebView');
    expect(http.cookies!(Uri.parse('https://mangak.io/x')), 'cf_clearance=abc');
    expect(http.cookies!(Uri.parse('https://altro.example/x')), isNull);
    expect((siteHttpFor(provider, null) as SiteHttp).cookies, isNull);
  });

  test('un elenco in cache con indirizzi scaduti si rilegge dal sito una volta', () async {
    final fresh = await store.open(provider, 'Z8akwoDd', chapter);
    final urls = [for (final page in fresh.pages) page.url];
    // L'elenco salvato ha indirizzi che il sito non accetta più.
    final dir = fresh.directory;
    File(p.join(dir.path, SiteChapterStore.pagesFile)).writeAsStringSync(jsonEncode({
      'referer': chapter.url,
      'pages': [
        for (final url in urls) {'url': '$url?scaduto'},
      ],
    }));
    net.expired.addAll([for (final url in urls) '$url?scaduto']);
    net.listed.clear();
    final again = SiteChapterStore(root, httpFor: (_, _) => net);
    final opened = await again.open(provider, 'Z8akwoDd', chapter);
    expect(net.listed, isEmpty);
    await Future.wait([for (var i = 0; i < 4; i++) again.page(opened, i)]);
    expect(net.listed, [chapter.url]);
    expect([for (final page in opened.pages) page.url], urls);
    expect(jsonDecode(File(p.join(dir.path, SiteChapterStore.pagesFile)).readAsStringSync())['pages'][0]['url'], urls[0]);

    // Un indirizzo che resta rifiutato anche nell'elenco nuovo non fa rileggere.
    net.expired.add(urls[5]);
    await expectLater(again.page(opened, 5), throwsA(isA<HttpStatusError>()));
    expect(net.listed, [chapter.url]);
    expect(net.asked.where((url) => url == urls[5]), hasLength(1));
  });

  test('un elenco appena letto non si rilegge per un 403', () async {
    final opened = await store.open(provider, 'Z8akwoDd', chapter);
    net.listed.clear();
    net.expired.add(opened.pages[2].url);
    await expectLater(store.page(opened, 2), throwsA(isA<HttpStatusError>()));
    expect(net.listed, isEmpty);
  });

  group('nelle fasce', () {
    late NetworkMonitor network;
    late PageBandCache cache;
    late SiteChapter opened;
    void nothing() {}

    setUp(() async {
      SiteChapterStore.instance = store;
      network = NetworkMonitor(channel: null, probe: () async => true);
      cache = PageBandCache(decoder: PageDecoder(native: false), network: network);
      opened = await store.open(provider, 'Z8akwoDd', chapter);
    });

    tearDown(() => SiteChapterStore.instance = null);

    // Senza dimensioni la tavola si chiede intera, come il lettore fa con
    // quelle di Drive che l'indice non misura (`ChapterStrip`).
    BandKey whole(int page) =>
        BandKey(path: opened.addresses[page], top: 0, height: 0, width: 1080, whole: true);

    /// Aspetta che la fascia arrivi o si fermi su un errore.
    Future<void> settle(Iterable<PageBand> bands) async {
      for (var i = 0; i < 400; i++) {
        if (bands.every((b) => b.ready || (b.error != null && !b.arriving && !b.loading))) return;
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }
    }

    test('le tavole arrivano dal sito come immagini decodificate', () async {
      final bands = [for (var i = 0; i < opened.pages.length; i++) cache.acquire(whole(i), nothing)];
      await settle(bands);
      expect([for (final b in bands) b.error], everyElement(isNull));
      expect([for (final b in bands) b.image?.width], everyElement(4));
      // Il rapporto vero arriva dal file: è quello che riposiziona le fasce sotto.
      expect([for (final b in bands) b.ratio], everyElement(2));
      expect(net.asked, hasLength(13));
    });

    test('con le dimensioni note si ritaglia la fascia dalla tavola', () async {
      final band = cache.acquire(BandKey(path: opened.addresses[0], top: 0, height: 1, width: 1080), nothing);
      await settle([band]);
      expect(band.error, isNull);
      expect(band.ratio, 4);
    });

    test('la rete che cade a metà lascia le altre in attesa, e tornata arrivano da sole', () async {
      final first = [for (var i = 0; i < 2; i++) cache.acquire(whole(i), nothing)];
      await settle(first);
      expect([for (final b in first) b.ready], [true, true]);

      net.offline = true;
      network.online.value = false;
      final rest = [for (var i = 2; i < opened.pages.length; i++) cache.acquire(whole(i), nothing)];
      await settle(rest);
      expect([for (final b in rest) isNetworkFailure(b.error)], everyElement(isTrue));

      net.offline = false;
      network.online.value = true;
      await settle(rest);
      expect([for (final b in rest) b.ready], everyElement(isTrue));
      expect(store.isCachedOffline('mangak', 'Z8akwoDd', 'j81vxA6Y'), isTrue);
    });

    test('un errore del sito resta sulla fascia e non si riprova da solo', () async {
      net.refused.add(opened.pages[5].url);
      final band = cache.acquire(whole(5), nothing);
      await settle([band]);
      expect(band.error, isA<HttpStatusError>());
      expect(isNetworkFailure(band.error), isFalse);
      expect(band.retry, isNull);

      network.online.value = false;
      network.online.value = true;
      await settle([band]);
      expect(band.error, isA<HttpStatusError>());
      expect(net.asked.where((url) => url == opened.pages[5].url), hasLength(1));
    });

    test('una tavola dietro la verifica la dice, non si ripete, e dopo la verifica arriva', () async {
      final url = opened.pages[3].url;
      net.challenged.add(url);
      final band = cache.acquire(whole(3), nothing);
      await settle([band]);
      expect(band.error, isA<CloudflareChallenge>());
      expect(band.retry, isNull);
      expect(siteProblemText(band.error!, provider: provider), 'Il sito chiede una verifica');

      // Né la rete che torna né «Riprova» la richiedono: solo la verifica.
      network.online.value = false;
      network.online.value = true;
      cache.retryFailed();
      await settle([band]);
      expect(net.asked.where((asked) => asked == url), hasLength(1));

      net.challenged.clear();
      store.usePass(provider, (userAgent: 'ua', cookies: const {}));
      cache.retryFailed((error) => error is CloudflareChallenge);
      await settle([band]);
      expect(band.ready, isTrue);
      expect(net.asked.where((asked) => asked == url), hasLength(2));
    });
  });
}
