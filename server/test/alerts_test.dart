// Gli eventi che il server fa degli esiti: lavori, verifica del sito, sonda.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:kagami_archive/audit.dart';
import 'package:kagami_archive/catalog.dart';
import 'package:kagami_archive/declarative.dart';
import 'package:kagami_archive/http.dart';
import 'package:kagami_archive/jobs.dart';
import 'package:kagami_archive/model.dart' show SiteFault;
import 'package:kagami_archive/providers.dart';
import 'package:kagami_archive/runner.dart';
import 'package:kagami_archive/stores.dart';
import 'package:kagami_server/kagami_server.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import 'reporter_fakes.dart';

void main() {
  late List<SentEnvelope> sent;
  Future<int> post(Uri url, Map<String, String> headers, List<int> body) async {
    sent.add(SentEnvelope(url, headers, body));
    return 200;
  }

  ErrorReporter reporter() => ErrorReporter.fromEnvironment({'KAGAMI_SENTRY_DSN': testDsn}, post: post, log: (_) {})!;

  setUp(() => sent = []);

  group('eventi del server', () {
    late Directory dir;
    setUp(() async => dir = await Directory.systemTemp.createTemp('kagami-alerts-'));
    tearDown(() async {
      installCatalogProviders(const []);
      await dir.delete(recursive: true);
    });

    test('un lavoro su un sito rotto è un evento con sito, fase e campo del guasto', () async {
      installCatalogProviders([
        DeclarativeProvider.fromJson(_brokenSite,
            catalog: const CatalogSite(id: 'examplescans', state: CatalogSiteState.ok, variants: [])),
      ]);
      final files = ArchiveFiles(dir.path);
      // La pagina della serie senza il titolo che la definizione cerca.
      final http = _MapHttp({'https://examplescans.com/manga/long': '<h2>Long</h2><ul class="chapters"></ul>'});
      final worker = ServerWorker(
        files,
        ArchiveEnvironment(
          scratch: Directory(p.join(dir.path, 'scratch')),
          storeFor: (_) => LocalStore(p.join(dir.path, 'libreria')),
          httpFor: (provider, {userAgent, cookies = const {}}) => http,
        ),
        blocked: () async => null,
        alerts: ServerAlerts(reporter(), files.directory),
        retryAfter: const Duration(hours: 1),
        log: (_) {},
      );
      worker.start();
      for (final id in ['uno', 'due']) {
        await files.enqueue(ArchiveJob(
          id: id,
          url: 'https://examplescans.com/manga/long',
          title: 'Long',
          target: const ArchiveTarget(destination: ArchiveDestination.drive, folderId: 'f'),
        ));
      }
      worker.wake();
      for (var i = 0; i < 200 && (await files.history()).length < 2; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
      await worker.close();
      expect((await files.history()).every((outcome) => !outcome.ok), isTrue);
      // Due lavori falliti nello stesso modo: un evento solo.
      final event = sent.single.event;
      expect(sent.single.fingerprint, ['job', 'examplescans', 'series', 'series.title']);
      expect(event['tags'], containsPair('site', 'examplescans'));
      expect((event['extra'] as Map)['series'], 'Long');
    });

    test('un lavoro con capitoli falliti senza guasto è nella fase chapter', () async {
      await ServerAlerts(reporter(), dir).jobFailed(ArchiveOutcome(
        title: 'Solo Leveling',
        ok: false,
        message: 'Capitolo 3: HTTP 500. Ripeti il download per ritentare.',
        finishedAt: DateTime.now(),
        seriesKey: 'mangak:solo-leveling',
        url: 'https://mangak.io/solo-leveling',
      ));
      expect(sent.single.fingerprint, ['job', 'mangak', 'chapter', '-']);
      await ServerAlerts(reporter(), dir).jobFailed(ArchiveOutcome(
        title: 'X',
        ok: false,
        message: 'm',
        finishedAt: DateTime.now(),
        url: 'https://mangak.io/x',
      ), fault: SiteFault('pages', field: 'chapter.pages.url'));
      expect(sent.last.fingerprint, ['job', 'mangak', 'pages', 'chapter.pages.url']);
    });

    test('il capitolo monco: tavole rifiutate da una riserva e monchi del campione, impronta chapter', () async {
      await ServerAlerts(reporter(), dir).jobFailed(ArchiveOutcome(
        title: 'X',
        ok: false,
        message: 'm',
        finishedAt: DateTime.now(),
        url: 'https://mangak.io/x',
      ), fault: SiteFault('pages', field: 'chapter#2'));
      expect(sent.single.fingerprint, ['chapter', 'mangak', 'pages']);
      expect(sent.single.event['tags'], containsPair('kind', 'chapter'));
      sent.clear();
      await ServerAlerts(reporter(), dir).shortChapters([
        AuditOutcome('mangak:a', 'A')..short.add(const ShortChapter('C1', 'Chapter 1', stored: 3, site: 13)),
        AuditOutcome('mangak:b', 'B'),
      ]);
      expect(sent.single.fingerprint, ['chapter', 'mangak', 'pages']);
      expect((sent.single.event['extra'] as Map)['series'], ['A: Chapter 1 3/13']);
    });

    test('verifica del sito: niente prima di due giorni, poi un evento per sito', () async {
      final alerts = ServerAlerts(reporter(), dir);
      const series = [
        GatedSeries(key: 'manhwaread:a', title: 'A', url: 'https://manhwaread.com/manhwa/a/'),
        GatedSeries(key: 'manhwaread:b', title: 'B', url: 'https://manhwaread.com/manhwa/b/'),
      ];
      final start = DateTime(2026, 12, 1);
      await alerts.gated(series, now: start);
      await alerts.gated(series, now: start.add(const Duration(days: 1)));
      expect(sent, isEmpty);
      await alerts.gated(series, now: start.add(const Duration(days: 2, hours: 1)));
      expect(sent.single.fingerprint, ['gated', 'manhwaread']);
      expect((sent.single.event['extra'] as Map)['series'], ['A', 'B']);
      // Sbloccata e ferma di nuovo: il conto riparte.
      sent.clear();
      await alerts.gated(const [], now: start.add(const Duration(days: 3)));
      await alerts.gated(series, now: start.add(const Duration(days: 3, hours: 1)));
      final again = ServerAlerts(reporter(), dir);
      await again.gated(series, now: start.add(const Duration(days: 4)));
      expect(sent, isEmpty);
    });

    test('probe: changed e degradato sono eventi, ok no', () async {
      await reportProbe(reporter(), [
        const SiteProbe(site: 'a', status: ProbeStatus.ok, duration: Duration.zero),
        SiteProbe(
            site: 'b',
            status: ProbeStatus.changed,
            duration: Duration.zero,
            phase: 'pages',
            fault: SiteFault('pages', field: 'chapter.pages.url')),
        const SiteProbe(site: 'c', status: ProbeStatus.ok, duration: Duration.zero, degraded: ['series.title#2']),
      ]);
      expect(sent.map((one) => one.fingerprint), [
        ['probe', 'b', 'changed', 'pages', 'chapter.pages.url'],
        ['probe', 'c', 'degraded', '-', 'series.title#2'],
      ]);
    });
  });
}

const _brokenSite = {
  'format': 1,
  'id': 'examplescans',
  'name': 'Example Scans',
  'version': 1,
  'home': 'https://examplescans.com',
  'hosts': ['examplescans.com'],
  'series': {
    'path': r'^/manga/([a-z0-9-]+)/?$',
    'url': 'https://examplescans.com/manga/{id}',
    'title': 'h1.title',
    'chapters': {
      'items': 'ul.chapters li',
      'url': {'css': 'a', 'attr': 'href'},
      'title': 'a',
    },
  },
  'chapter': {
    'path': r'^/manga/([a-z0-9-]+)/chapter-[a-z0-9-]+/?$',
    'pages': {'items': 'img', 'url': {'attr': 'src'}},
  },
};

class _MapHttp implements ProviderHttp {
  _MapHttp(this.pages);

  final Map<String, String> pages;

  @override
  Future<HttpResult> get(String url, {int limit = 2000000, String? referer}) async {
    final page = pages[url];
    if (page == null) throw HttpStatusError(404);
    return (body: Uint8List.fromList(utf8.encode(page)), contentType: 'text/html');
  }

  @override
  Future<bool> imageExists(String url, {required String referer}) async => true;

  @override
  Future<Map<String, Object?>> json(String url) async => decodeJsonObject((await get(url)).body);
}
