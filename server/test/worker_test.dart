import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:kagami_archive/http.dart';
import 'package:kagami_archive/jobs.dart';
import 'package:kagami_archive/model.dart';
import 'package:kagami_archive/providers.dart' show SuppliedPages;
import 'package:kagami_archive/runner.dart';
import 'package:kagami_archive/stores.dart';
import 'package:kagami_archive/tracking.dart';
import 'package:kagami_server/kagami_server.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

/// Un sito irraggiungibile: la rete del server è caduta.
class _Offline implements ProviderHttp {
  int calls = 0;

  @override
  Future<HttpResult> get(String url, {int limit = 2000000, String? referer}) async {
    calls++;
    throw const ProviderOffline();
  }

  @override
  Future<bool> imageExists(String url, {required String referer}) async => throw const ProviderOffline();

  @override
  Future<Map<String, Object?>> json(String url) async {
    calls++;
    throw const ProviderOffline();
  }
}

/// Un sito che risponde solo con la verifica di Cloudflare.
class _Challenged implements ProviderHttp {
  @override
  Future<HttpResult> get(String url, {int limit = 2000000, String? referer}) async =>
      throw const CloudflareChallenge();

  @override
  Future<bool> imageExists(String url, {required String referer}) async => throw const CloudflareChallenge();

  @override
  Future<Map<String, Object?>> json(String url) async => throw const CloudflareChallenge();
}

/// Un sito che risponde a tutto con la pagina della serie.
class _Page implements ProviderHttp {
  @override
  Future<HttpResult> get(String url, {int limit = 2000000, String? referer}) async =>
      (body: Uint8List.fromList(utf8.encode(_manhwaPage)), contentType: 'text/html');

  @override
  Future<bool> imageExists(String url, {required String referer}) async => true;

  @override
  Future<Map<String, Object?>> json(String url) async => throw const ProviderOffline();
}

/// Un sito che non risponde e non dà errore: la richiesta resta appesa.
class _Hanging implements ProviderHttp {
  _Hanging(this.answer);

  final Future<HttpResult> answer;

  @override
  Future<HttpResult> get(String url, {int limit = 2000000, String? referer}) => answer;

  @override
  Future<bool> imageExists(String url, {required String referer}) => Completer<bool>().future;

  @override
  Future<Map<String, Object?>> json(String url) => answer.then((_) => const {});
}

/// Un sito lento che chiede la verifica: ogni serie della passata «Su altri
/// siti» dura abbastanza perché un lavoro possa entrare a metà.
class _Slow implements ProviderHttp {
  _Slow({this.delay = const Duration(milliseconds: 25)});

  /// Quanto dura ogni richiesta: il test che conta le serie viste prima dello stop lo alza,
  /// così sotto carico la passata non fa in tempo a finirle tutte.
  final Duration delay;
  int calls = 0;

  @override
  Future<HttpResult> get(String url, {int limit = 2000000, String? referer}) async {
    calls++;
    await Future<void>.delayed(delay);
    throw const CloudflareChallenge();
  }

  @override
  Future<bool> imageExists(String url, {required String referer}) async => throw const CloudflareChallenge();

  @override
  Future<Map<String, Object?>> json(String url) async {
    calls++;
    await Future<void>.delayed(delay);
    throw const CloudflareChallenge();
  }
}

const _manhwa = 'https://manhwaread.com/manhwa/disfarming/';

/// La pagina della serie come la vede chi ha passato la verifica.
const _manhwaPage = '''<html><head><meta property="og:image" content="https://mancover.xyz/cover/d.webp"></head>
<body class="postid-508"><h1 class="text-3xl text-primary">Disfarming</h1><div id="chaptersList">
<a class="chapter-item" data-id="2" href="${_manhwa}chapter-02/"><span class="chapter-item__name">Chapter 02</span></a>
<a class="chapter-item" data-id="1" href="${_manhwa}chapter-01/"><span class="chapter-item__name">Chapter 01</span></a>
</div></body></html>''';

void main() {
  late Directory dir;
  late ArchiveFiles files;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('kagami-worker-');
    files = ArchiveFiles(dir.path);
  });
  tearDown(() => dir.delete(recursive: true));

  ArchiveEnvironment environment() => ArchiveEnvironment(
        scratch: Directory(p.join(dir.path, 'scratch')),
        storeFor: (_) => LocalStore(p.join(dir.path, 'libreria')),
      );

  ArchiveJob job(String id, String url) => ArchiveJob(
        id: id,
        url: url,
        title: id,
        target: const ArchiveTarget(destination: ArchiveDestination.drive, folderId: 'f'),
      );

  Future<void> until(Future<bool> Function() condition) async {
    for (var i = 0; i < 200; i++) {
      if (await condition()) return;
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    fail('la condizione non si è avverata');
  }

  Future<(String, String)> seedLibrary() async {
    final root = p.join(dir.path, 'libreria');
    const folder = 'Disfarming [manhwaread-disfarming]';
    await Directory(p.join(root, folder)).create(recursive: true);
    await File(p.join(root, folder, 'series.json')).writeAsString(jsonEncode({
      'schemaVersion': 3,
      'provider': 'manhwaread',
      'id': 'disfarming',
      'title': 'Vecchio titolo',
      'source': _manhwa,
      'metadata': const {},
      'chapters': const <Object?>[],
    }));
    await File(p.join(root, 'library.json')).writeAsString(jsonEncode({
      'series': [
        {'key': 'manhwaread:disfarming', 'path': folder, 'source': _manhwa, 'title': 'Vecchio titolo'},
      ],
    }));
    return (root, folder);
  }

  ServerWorker repairWorker(String root, ProviderHttp http) => ServerWorker(
        files,
        ArchiveEnvironment(
          scratch: Directory(p.join(dir.path, 'scratch')),
          storeFor: (_) => LocalStore(root),
          httpFor: (provider, {userAgent, cookies = const {}}) => http,
        ),
        blocked: () async => null,
        folder: () => 'f',
        browser: SuppliedPages(const {}),
        repairWatch: const Duration(milliseconds: 30),
        retryAfter: const Duration(hours: 1),
        log: (_) {},
      );

  test('il giro prende quello che arriva mentre dorme, e la coda si svuota', () async {
    final worker = ServerWorker(files, environment(), blocked: () async => null, log: (_) {});
    worker.start();
    await files.enqueue(job('uno', 'https://example.com/non-un-sito'));
    worker.wake();
    // L'esito si scrive dopo aver tolto il lavoro dalla coda: si aspetta lui.
    await until(() async => (await files.history()).isNotEmpty);
    expect(await files.jobs(), isEmpty);
    final outcome = (await files.history()).single;
    expect(outcome.ok, isFalse);
    expect(outcome.message, contains('Link non supportato'));

    // Arrivato dopo, a giro addormentato.
    await files.enqueue(job('due', 'https://example.com/altro'));
    worker.wake();
    await until(() async => (await files.history()).length == 2);
    await worker.close();
  });

  test('con Drive non pronto i lavori restano in coda, e lo stato dice perché', () async {
    await files.enqueue(job('uno', 'https://example.com/x'));
    final worker = ServerWorker(
      files,
      environment(),
      blocked: () async => 'Manca la cartella della libreria.',
      retryAfter: const Duration(milliseconds: 50),
      log: (_) {},
    );
    worker.start();
    await until(() async => (await files.status()).state == ArchiveState.waiting);
    expect((await files.status()).message, 'Manca la cartella della libreria.');
    expect(await files.jobs(), hasLength(1));
    await worker.close();
  });

  test('il controllo quotidiano: ora da config.json, poi quella scelta dall\'app, e com\'è andato', () async {
    final worker = ServerWorker(files, environment(), blocked: () async => null, checkMinutes: 300,
        folder: () => 'f', log: (_) {});
    expect(((await worker.checkSettings()).enabled, (await worker.checkSettings()).minutes), (true, 300));
    await worker.configureCheck(minutes: 60, library: false);
    final again = ServerWorker(files, environment(), blocked: () async => null, log: (_) {});
    final settings = await again.checkSettings();
    expect((settings.enabled, settings.minutes, settings.library), (true, 60, false));
    await worker.configureCheck(library: true);
    // La libreria è vuota: niente in coda, ma il controllo resta annotato.
    await worker.checkNow();
    expect((await worker.checkSettings()).checkedAt, isNotNull);
    expect(await files.jobs(), isEmpty);
    await worker.close();
    expect((await ServerWorker(files, environment(), blocked: () async => null).checkSettings()).minutes, 60);
  });

  test('senza rete il controllo si riprova presto, non il giorno dopo', () async {
    final offline = _Offline();
    await files.ongoing.parent.create(recursive: true);
    await Tracking(files.ongoing).record(
      Series(provider: 'mangak', id: 'S1', title: 'S', url: 'https://mangak.io/s', coverUrl: null,
          metadata: const {}, chapters: const []),
      const ArchiveTarget(destination: ArchiveDestination.drive, folderId: 'f'),
      settled: const [],
      metadata: const {'releaseStatus': 'ongoing'},
    );
    final worker = ServerWorker(
      files,
      ArchiveEnvironment(
        scratch: Directory(p.join(dir.path, 'scratch')),
        storeFor: (_) => LocalStore(p.join(dir.path, 'libreria')),
        httpFor: (provider, {userAgent, cookies = const {}}) => offline,
      ),
      blocked: () async => null,
      checkRetry: const Duration(milliseconds: 50),
      log: (_) {},
    );
    await worker.checkNow();
    final first = offline.calls;
    expect(first, greaterThan(0));
    await until(() async => offline.calls > first);
    await worker.close();
  });

  test('una serie che l\'utente ha smesso di seguire non si chiede al sito', () async {
    final offline = _Offline();
    await files.ongoing.parent.create(recursive: true);
    await Tracking(files.ongoing).record(
      Series(provider: 'mangak', id: 'S1', title: 'S', url: 'https://mangak.io/s', coverUrl: null,
          metadata: const {}, chapters: const []),
      const ArchiveTarget(destination: ArchiveDestination.drive, folderId: 'f'),
      settled: const [],
      metadata: const {'releaseStatus': 'ongoing'},
    );
    final worker = ServerWorker(
      files,
      ArchiveEnvironment(
        scratch: Directory(p.join(dir.path, 'scratch')),
        storeFor: (_) => LocalStore(p.join(dir.path, 'libreria')),
        httpFor: (provider, {userAgent, cookies = const {}}) => offline,
      ),
      blocked: () async => null,
      log: (_) {},
    );
    await worker.configureCheck(unfollowed: {'mangak:S1'});
    await worker.checkNow();
    expect(offline.calls, 0);
    expect((await worker.checkSettings()).unfollowed, {'mangak:S1'});
    await worker.close();
  });

  test('una serie ferma alla verifica aspetta la pagina dal telefono, poi scende', () async {
    await files.ongoing.parent.create(recursive: true);
    await Tracking(files.ongoing).record(
      const Series(provider: 'manhwaread', id: 'disfarming', title: 'Disfarming', url: _manhwa, coverUrl: null,
          metadata: {}, chapters: []),
      const ArchiveTarget(destination: ArchiveDestination.drive, folderId: 'f'),
      settled: const ['chapter-01'],
      metadata: const {'releaseStatus': 'ongoing'},
    );
    final worker = ServerWorker(
      files,
      ArchiveEnvironment(
        scratch: Directory(p.join(dir.path, 'scratch')),
        storeFor: (_) => LocalStore(p.join(dir.path, 'libreria')),
        httpFor: (provider, {userAgent, cookies = const {}}) => _Challenged(),
      ),
      blocked: () async => null,
      log: (_) {},
    );
    await worker.configureCheck(enabled: false);
    await worker.checkNow();
    expect([for (final entry in await worker.gated()) entry.key], ['manhwaread:disfarming']);
    expect(await files.jobs(), isEmpty);
    // Una pagina che non è di nessuna serie ferma non cambia niente.
    expect((await worker.checkPages({'https://manhwaread.com/manhwa/altra/': _manhwaPage})).checked, 0);
    final report = await worker.checkPages({_manhwa: _manhwaPage});
    expect(report.checked, 1);
    expect(await worker.gated(), isEmpty);
    final queued = (await files.jobs()).single;
    expect(queued.ids, {'chapter-02'});
    expect(queued.snapshot, isNotNull);
    await worker.close();
  });

  test('spento in config.json (check.minutes null), il controllo parte spento', () async {
    final worker = ServerWorker(files, environment(), blocked: () async => null, log: (_) {});
    expect((await worker.checkSettings()).enabled, isFalse);
  });

  test('un giro che aspetta per sempre si vede, e uno che lavora no', () async {
    final hanging = Completer<HttpResult>();
    final worker = ServerWorker(
      files,
      ArchiveEnvironment(
        scratch: Directory(p.join(dir.path, 'scratch')),
        storeFor: (_) => LocalStore(p.join(dir.path, 'libreria')),
        httpFor: (_, {userAgent, cookies = const {}}) => _Hanging(hanging.future),
      ),
      blocked: () async => null,
      log: (_) {},
    );
    expect(worker.stuck(run: Duration.zero, check: Duration.zero), isNull);
    await files.enqueue(job('a', 'https://mangak.io/chronicle-of-runes'));
    worker.start();
    await until(() async => (await files.status()).state == ArchiveState.running);
    expect(worker.stuck(run: const Duration(hours: 1), check: const Duration(hours: 4)), isNull);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(worker.stuck(run: const Duration(milliseconds: 10), check: const Duration(hours: 4)),
        contains('segni di vita'));
    hanging.completeError(const ProviderOffline());
    await worker.close();
    expect(worker.stuck(run: Duration.zero, check: Duration.zero), isNull);
  });

  test('un lavoro in attesa si toglie dalla coda', () async {
    final worker = ServerWorker(files, environment(), blocked: () async => 'fermo', log: (_) {});
    await files.enqueue(job('uno', 'https://example.com/x'));
    await worker.cancel('uno');
    expect(await files.jobs(), isEmpty);
  });

  test('la riparazione rilegge la serie, lascia l\'esito in storia e viene prima del lavoro in coda', () async {
    final (root, folder) = await seedLibrary();
    final worker = ServerWorker(
      files,
      ArchiveEnvironment(
        scratch: Directory(p.join(dir.path, 'scratch')),
        storeFor: (_) => LocalStore(root),
        httpFor: (provider, {userAgent, cookies = const {}}) => _Page(),
      ),
      blocked: () async => null,
      folder: () => 'f',
      browser: SuppliedPages(const {}),
      log: (_) {},
    );
    await files.enqueue(job('uno', 'https://example.com/non-un-sito'));
    worker.repair(keys: {'manhwaread:disfarming'});
    worker.repair(site: 'manhwaread');
    worker.start();
    await until(() async => (await files.history()).length == 2);
    await worker.close();
    final history = await files.history();
    // Dal più recente: prima la riparazione, poi il lavoro.
    final repaired = history.last;
    expect(repaired.seriesKey, 'manhwaread:disfarming');
    expect(repaired.repair?['titleChanged'], isTrue);
    expect(history.first.title, 'uno');
    expect(jsonDecode(await File(p.join(root, folder, 'series.json')).readAsString())['title'], 'Disfarming');
  });

  test('repairPages ripara solo le serie delle pagine date, con la pagina data al posto del sito', () async {
    final (root, folder) = await seedLibrary();
    final worker = repairWorker(root, _Challenged());
    final none = await worker.repairPages({'https://manhwaread.com/manhwa/altra/': _manhwaPage});
    expect(none.repaired, 0);
    expect(none.failed, isEmpty);
    expect(await files.history(), isEmpty);
    final done = await worker.repairPages({_manhwa: _manhwaPage});
    expect(done.repaired, 1);
    expect(done.failed, isEmpty);
    expect((await files.history()).single.seriesKey, 'manhwaread:disfarming');
    expect(jsonDecode(await File(p.join(root, folder, 'series.json')).readAsString())['title'], 'Disfarming');
    // Con una riparazione in attesa il server non è libero.
    worker.repair(site: 'manhwaread');
    await expectLater(worker.repairPages({_manhwa: _manhwaPage}), throwsA(isA<WorkerBusy>()));
    await worker.close();
  });

  test('una riparazione scritta su file da un altro processo viene eseguita e il file sparisce', () async {
    final (root, _) = await seedLibrary();
    final worker = repairWorker(root, _Page())..start();
    await Future<void>.delayed(const Duration(milliseconds: 50));
    await queueRepair(files, RepairRequest(null, {'manhwaread:disfarming'}));
    await until(() async => (await files.history()).length == 1);
    await worker.close();
    expect(File(p.join(files.directory.path, 'repair.json')).existsSync(), isFalse);
  });

  test('un audit dal file conta senza scrivere: audit.json, niente storia, file della richiesta tolto', () async {
    final (root, folder) = await seedLibrary();
    final lines = <String>[];
    final worker = ServerWorker(
      files,
      ArchiveEnvironment(
        scratch: Directory(p.join(dir.path, 'scratch')),
        storeFor: (_) => LocalStore(root),
        httpFor: (provider, {userAgent, cookies = const {}}) => _Page(),
      ),
      blocked: () async => null,
      folder: () => 'f',
      browser: SuppliedPages(const {}),
      repairWatch: const Duration(milliseconds: 30),
      retryAfter: const Duration(hours: 1),
      log: lines.add,
    )..start();
    await queueRepair(files, RepairRequest(null, null, RepairMode.audit));
    final result = File(p.join(files.directory.path, auditFileName));
    final request = File(p.join(files.directory.path, 'repair.json'));
    // La richiesta si toglie dopo audit.json: chiudere fra le due cose la lascia
    // (di proposito, un worker che chiude non la dimentica), quindi si aspettano entrambe.
    await until(() async => result.existsSync() && !request.existsSync());
    await worker.close();
    final audit = jsonDecode(await result.readAsString()) as Map;
    expect([audit['repair'], audit['seriesChecked'], audit['short'], audit['errors']], [false, 1, 0, 0]);
    expect(lines, contains(startsWith('Capitoli monchi: 0')));
    expect(await files.history(), isEmpty);
    expect(jsonDecode(await File(p.join(root, folder, 'series.json')).readAsString())['title'], 'Vecchio titolo');
    expect(request.existsSync(), isFalse);
  });

  test('dopo il controllo un campione a rotazione delle serie in corso passa dall\'audit, col suo costo', () async {
    final (root, _) = await seedLibrary();
    await files.ongoing.parent.create(recursive: true);
    for (final id in ['disfarming', 'altra']) {
      await Tracking(files.ongoing).record(
        Series(provider: 'manhwaread', id: id, title: id, url: 'https://manhwaread.com/manhwa/$id/', coverUrl: null,
            metadata: const {}, chapters: const []),
        const ArchiveTarget(destination: ArchiveDestination.drive, folderId: 'f'),
        settled: const [],
        metadata: const {'releaseStatus': 'ongoing'},
      );
    }
    final lines = <String>[];
    ServerWorker make() => ServerWorker(
          files,
          ArchiveEnvironment(
            scratch: Directory(p.join(dir.path, 'scratch')),
            storeFor: (_) => LocalStore(root),
            httpFor: (provider, {userAgent, cookies = const {}}) => _Page(),
          ),
          blocked: () async => null,
          folder: () => 'f',
          browser: SuppliedPages(const {_manhwa: _manhwaPage}),
          auditSample: 1,
          log: lines.add,
        );
    final worker = make();
    await worker.configureCheck(library: false);
    await worker.checkNow();
    final file = File(p.join(files.directory.path, integrityFileName));
    var state = jsonDecode(await file.readAsString()) as Map;
    // Mai controllate tutte e due: tocca alla prima in ordine.
    expect((state['checkedAt'] as Map).keys, ['manhwaread:disfarming']);
    expect((state['last'] as Map)['series'], 1);
    expect((state['last'] as Map)['short'], 0);
    expect(lines, contains(startsWith('Integrità: 1 serie, ')));
    await worker.checkNow();
    await worker.close();
    state = jsonDecode(await file.readAsString()) as Map;
    // Poi all'altra, che nella libreria non c'è: il giro passa oltre lo stesso.
    expect((state['checkedAt'] as Map).keys, unorderedEquals(['manhwaread:disfarming', 'manhwaread:altra']));
    expect((state['last'] as Map)['series'], 0);
  });

  test('RepairRequest: il modo va nel file, e due modi diversi diventano una riparazione che conta', () {
    final audit = RepairRequest('mangak', null, RepairMode.audit);
    expect(audit.toJson(), {'site': 'mangak', 'mode': 'audit'});
    expect(RepairRequest.fromJson(audit.toJson())!.sameAs(audit), isTrue);
    expect(audit.sameAs(RepairRequest('mangak', null)), isFalse);
    final merged = audit.merge(RepairRequest('mangak', null));
    expect([merged.site, merged.mode], ['mangak', RepairMode.pages]);
    expect(audit.merge(RepairRequest('mangak', null, RepairMode.audit)).mode, RepairMode.audit);
    expect(RepairRequest.fromJson({'keys': ['a']})!.mode, RepairMode.repair);
  });

  test('una riparazione fermata dalla rete resta nel file, e un worker nuovo la riprende', () async {
    final (root, _) = await seedLibrary();
    final file = File(p.join(files.directory.path, 'repair.json'));
    var worker = repairWorker(root, _Offline());
    worker.repair(site: 'manhwaread');
    worker.start();
    await Future<void>.delayed(const Duration(milliseconds: 300));
    await worker.close();
    expect(jsonDecode(await file.readAsString()), {'site': 'manhwaread'});

    worker = repairWorker(root, _Page())..start();
    await until(() async => (await files.history()).length == 1);
    await worker.close();
    expect(file.existsSync(), isFalse);
  });

  group('Su altri siti', () {
    Future<String> seedSeries(int count) async {
      final root = p.join(dir.path, 'libreria');
      await Directory(root).create(recursive: true);
      await File(p.join(root, 'library.json')).writeAsString(jsonEncode({
        'series': [
          for (var i = 0; i < count; i++)
            {'key': 'manhwaread:s$i', 'path': 'S$i', 'source': 'https://manhwaread.com/manhwa/s$i/', 'title': 'Serie $i'},
        ],
      }));
      return root;
    }

    ServerWorker elsewhereWorker(String root, ProviderHttp http) => ServerWorker(
          files,
          ArchiveEnvironment(
            scratch: Directory(p.join(dir.path, 'scratch')),
            storeFor: (_) => LocalStore(root),
            httpFor: (provider, {userAgent, cookies = const {}}) => http,
          ),
          blocked: () async => null,
          folder: () => 'f',
          browser: SuppliedPages(const {}),
          elsewhereDelay: Duration.zero,
          retryAfter: const Duration(milliseconds: 50),
          log: (_) {},
        );

    Future<bool> finished(ServerWorker worker) async =>
        ((await worker.elsewhere())['pass'] as Map)['finishedAt'] != null;

    test('dopo il controllo la passata scrive elsewhere.json e il suo stato', () async {
      final root = await seedSeries(2);
      final worker = elsewhereWorker(root, _Slow())..start();
      await worker.checkNow();
      await until(() => finished(worker));
      final body = await worker.elsewhere();
      final series = body['series'] as Map;
      expect(series.keys, {'manhwaread:s0', 'manhwaread:s1'});
      expect(((series['manhwaread:s0'] as Map)['sites'] as Map)['mangak'], containsPair('state', 'gated'));
      final pass = body['pass'] as Map;
      expect((pass['running'], pass['checked'], pass['pending']), (false, 2, 0));
      expect(File(p.join(files.directory.path, 'elsewhere.json')).existsSync(), isTrue);
      expect(((await worker.elsewhere(keys: {'manhwaread:s1'}))['series'] as Map).keys, ['manhwaread:s1']);
      await worker.close();
    });

    test('con elsewhere spento il controllo non fa la passata', () async {
      final root = await seedSeries(1);
      final http = _Slow();
      final worker = elsewhereWorker(root, http)..start();
      await worker.configureCheck(elsewhere: false);
      expect((await worker.checkSettings()).elsewhere, isFalse);
      await worker.checkNow();
      await Future<void>.delayed(const Duration(milliseconds: 200));
      expect(((await worker.elsewhere())['series'] as Map), isEmpty);
      expect(File(p.join(files.directory.path, 'elsewhere.json')).existsSync(), isFalse);
      await worker.close();
    });

    test('le serie chieste si rileggono anche se non sono da riguardare', () async {
      final root = await seedSeries(2);
      final worker = elsewhereWorker(root, _Slow())..start();
      await worker.checkNow();
      await until(() => finished(worker));
      Future<DateTime> seen(String key) async => DateTime.parse(
          (((await worker.elsewhere())['series'] as Map)[key] as Map)['checkedAt'] as String);
      final before = await seen('manhwaread:s1');
      final other = await seen('manhwaread:s0');
      worker.lookElsewhere({'manhwaread:s1'});
      await until(() async => (await seen('manhwaread:s1')).isAfter(before));
      expect(await seen('manhwaread:s0'), other);
      await worker.close();
    });

    test('un lavoro che entra ferma la passata, che riprende a coda vuota', () async {
      final root = await seedSeries(3);
      final http = _Slow(delay: const Duration(milliseconds: 300));
      final worker = elsewhereWorker(root, http)..start();
      await worker.checkNow();
      await until(() async => http.calls > 0);
      expect(((await worker.elsewhere())['pass'] as Map)['running'], isTrue);
      await files.enqueue(job('uno', 'https://example.com/non-un-sito'));
      worker.wake();
      await until(() async => (await files.history()).isNotEmpty);
      expect(((await worker.elsewhere())['series'] as Map).length, lessThan(3));
      await until(() => finished(worker));
      final pass = (await worker.elsewhere())['pass'] as Map;
      expect((pass['running'], pass['checked']), (false, 3));
      expect(worker.stuck(run: const Duration(seconds: 1), check: const Duration(seconds: 1)), isNull);
      await worker.close();
    });

    test('senza rete la passata resta in attesa e si riprova', () async {
      final root = await seedSeries(1);
      final offline = _Offline();
      final worker = elsewhereWorker(root, offline)..start();
      worker.lookElsewhere({'manhwaread:s0'});
      await until(() async => offline.calls > 0);
      final first = offline.calls;
      await until(() async => offline.calls > first);
      expect(((await worker.elsewhere())['pass'] as Map)['running'], isTrue);
      await worker.close();
    });
  });
}
