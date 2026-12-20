// La salute per chi sorveglia: somme sugli account senza email né titoli,
// `ok` falso solo col controllo giornaliero fermo, e `GET /v2/health` senza token.
import 'dart:convert';
import 'dart:io';

import 'package:kagami_archive/jobs.dart';
import 'package:kagami_server/kagami_server.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  late Directory dir;
  setUp(() async => dir = await Directory.systemTemp.createTemp('kagami-health-'));
  tearDown(() => dir.delete(recursive: true));

  final now = DateTime.utc(2026, 12, 19, 12);

  Future<Directory> user(String name, {Map<String, Object?>? check, Map<String, Object?>? audit, Map<String, Object?>? integrity}) async {
    final directory = await Directory(p.join(dir.path, name)).create(recursive: true);
    for (final (file, json) in [(checkFileName, check), (auditFileName, audit), (integrityFileName, integrity)]) {
      // Dove li scrive il worker: nella cartella `archive` dell'account.
      final archive = await ArchiveFiles(directory.path).directory.create(recursive: true);
      if (json != null) await File(p.join(archive.path, file)).writeAsString(jsonEncode(json));
    }
    return directory;
  }

  test('somme sugli account, il controllo più indietro, nessun dato personale', () async {
    final a = await user('a@example.com',
        check: {'checkedAt': now.subtract(const Duration(hours: 3)).toIso8601String()},
        audit: {'short': 3, 'finishedAt': '2026-12-18T21:10:00Z', 'series': [{'title': 'Segreta', 'key': 'mangak:x'}]},
        integrity: {'last': {'at': '2026-12-19T04:02:40Z', 'short': 1}});
    await ArchiveFiles(a.path).remember(ArchiveOutcome(title: 'Uno', ok: false, message: 'm', finishedAt: now.subtract(const Duration(hours: 1))));
    await ArchiveFiles(a.path).remember(ArchiveOutcome(title: 'Due', ok: true, message: 'm', finishedAt: now.subtract(const Duration(hours: 2))));
    await ArchiveFiles(a.path).remember(ArchiveOutcome(title: 'Vecchio', ok: false, message: 'm', finishedAt: now.subtract(const Duration(days: 2))));
    final b = await user('b@example.com',
        check: {'checkedAt': now.subtract(const Duration(hours: 20)).toIso8601String()},
        audit: {'short': 2, 'finishedAt': '2026-12-19T01:00:00Z'});
    final c = await user('c@example.com');
    final d = await user('d@example.com', check: {'enabled': false});
    final health = await serverHealth([a, b, c, d], now: now);
    expect(health['ok'], isTrue);
    expect(health['accounts'], 4);
    expect(health['check'], {'lastOk': now.subtract(const Duration(hours: 20)).toIso8601String(), 'stale': false, 'never': 1});
    expect(health['jobs'], {'failed24h': 1, 'ok24h': 1});
    expect(health['short'], {'audit': 5, 'auditAt': '2026-12-19T01:00:00.000Z', 'sample': 1, 'sampleAt': '2026-12-19T04:02:40.000Z'});
    final text = jsonEncode(health);
    for (final secret in ['example.com', 'Segreta', 'mangak:x', 'Uno']) {
      expect(text, isNot(contains(secret)));
    }
  });

  test('un controllo fermo da più di 26 ore fa ok falso', () async {
    final a = await user('a', check: {'checkedAt': now.subtract(const Duration(hours: 27)).toIso8601String()});
    final health = await serverHealth([a], now: now);
    expect([health['ok'], (health['check'] as Map)['stale']], [false, true]);
    expect((health['short'] as Map)['audit'], isNull);
  });

  test('GET /v2/health risponde senza token', () async {
    final api = ServerApi(
      name: 'x',
      identity: null,
      accounts: null,
      images: false,
      log: (_) {},
      health: () async => {'service': 'kagami-server', 'ok': false},
    );
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen(api.handle);
    final http = HttpClient();
    try {
      final response = await (await http.getUrl(Uri.parse('http://127.0.0.1:${server.port}/v2/health'))).close();
      expect(response.statusCode, 200);
      expect(jsonDecode(await utf8.decodeStream(response)), {'service': 'kagami-server', 'ok': false});
    } finally {
      http.close(force: true);
      await server.close(force: true);
    }
  });
}
