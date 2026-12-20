import 'dart:io';

import 'package:kagami_server/src/users.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  test('un elenco utenti corrotto non si riscrive con il solo nuovo', () async {
    final dir = Directory.systemTemp.createTempSync('accounts');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File(p.join(dir.path, 'users.json'))..writeAsStringSync('{"users": [');
    final accounts = Accounts(file, owner: 'owner@example.com', open: (_) async => throw UnimplementedError());
    // Anche dopo una lettura che ha lasciato la memoria vuota.
    expect(await accounts.list(), hasLength(1));
    await expectLater(accounts.add('amico@example.com'), throwsFormatException);
    expect(file.readAsStringSync(), '{"users": [');
  });
}
