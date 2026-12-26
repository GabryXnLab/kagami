// Stato del server alterato o a metà: ciò che non si capisce non si riscrive.
// E la cartella dei dati di partenza dove non c'è `HOME` (Windows).
import 'dart:io';

import 'package:kagami_archive/jobs.dart';
import 'package:kagami_archive/runner.dart';
import 'package:kagami_archive/stores.dart';
import 'package:kagami_server/kagami_server.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  late Directory dir;

  setUp(() async => dir = await Directory.systemTemp.createTemp('kagami-damaged-'));
  tearDown(() => dir.delete(recursive: true));

  group('check.json rovinato', () {
    const damaged = '{"enabled":false,"unfollowed":["mangak:S1"';

    Future<(ServerWorker, File)> worker() async {
      final files = ArchiveFiles(dir.path);
      final file = File(p.join(files.directory.path, checkFileName));
      await file.create(recursive: true);
      await file.writeAsString(damaged);
      final worker = ServerWorker(
        files,
        ArchiveEnvironment(
          scratch: Directory(p.join(dir.path, 'scratch')),
          storeFor: (_) => LocalStore(p.join(dir.path, 'libreria')),
        ),
        blocked: () async => null,
        log: (_) {},
      );
      return (worker, file);
    }

    test('cambiare una scelta non lo riscrive', () async {
      final (server, file) = await worker();
      await expectLater(server.configureCheck(library: false), throwsFormatException);
      expect(await file.readAsString(), damaged);
      await server.close();
    });

    test('il controllo va avanti e non lo riscrive', () async {
      final (server, file) = await worker();
      await server.checkNow();
      expect(await file.readAsString(), damaged);
      await server.close();
    });
  });

  test('shares.json che si rovina durante la passata non diventa un elenco vuoto', () async {
    final file = File(p.join(dir.path, 'shares.json'));
    final keeper = ShareKeeper(file);
    final now = DateTime.utc(2026, 12, 1);
    await keeper.replace([
      HeldShare(folderId: 'f', permissionId: 'scaduta', expiresAt: now),
      HeldShare(folderId: 'f', permissionId: 'viva', expiresAt: now.add(const Duration(days: 1))),
    ]);
    await expectLater(
      keeper.sweep(now, (_, _) async => file.writeAsString('{"shares":[')),
      throwsFormatException,
    );
    expect(await file.readAsString(), '{"shares":[');
  });

  group('la cartella dei dati di partenza', () {
    String root(Map<String, String> env, {required bool windows}) =>
        ServerPaths.resolve(null, environment: env, windows: windows).root.path;

    test('su Linux resta quella di sempre', () {
      expect(root({'HOME': 'casa'}, windows: false), p.join('casa', '.local', 'share', 'kagami-server'));
      expect(root({'XDG_DATA_HOME': 'dati', 'LOCALAPPDATA': 'x'}, windows: false), p.join('dati', 'kagami-server'));
      expect(root({}, windows: false), p.join('.', '.local', 'share', 'kagami-server'));
    });

    test('su Windows sta nel profilo, non nella cartella da cui si avvia', () {
      expect(root({'LOCALAPPDATA': 'locale', 'USERPROFILE': 'u'}, windows: true), p.join('locale', 'kagami-server'));
      expect(root({'USERPROFILE': 'u'}, windows: true), p.join('u', 'AppData', 'Local', 'kagami-server'));
      expect(root({'KAGAMI_DATA': 'scelta', 'LOCALAPPDATA': 'locale'}, windows: true), 'scelta');
    });
  });
}
