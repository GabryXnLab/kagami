import 'dart:io';

import 'package:kagami_server/src/config.dart' show writeSecret;
import 'package:kagami_server/src/users.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import 'fakes.dart';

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

  test('una lettura fallita non resta in memoria al posto dell\'elenco', () async {
    final dir = Directory.systemTemp.createTempSync('accounts');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File(p.join(dir.path, 'users.json'))..writeAsStringSync('{"users": [');
    final accounts = Accounts(file, owner: 'owner@example.com', open: (_) async => throw UnimplementedError());
    expect(await accounts.find('amico@example.com'), isNull);
    file.writeAsStringSync('{"users": [{"email": "amico@example.com"}]}');
    expect(await accounts.find('amico@example.com'), isNotNull);
  });

  test('uno spazio che non si apre si riprova alla richiesta dopo', () async {
    final dir = Directory.systemTemp.createTempSync('accounts');
    addTearDown(() => dir.deleteSync(recursive: true));
    var attempts = 0;
    final accounts = Accounts(
      File(p.join(dir.path, 'users.json')),
      owner: 'owner@example.com',
      open: (_) async {
        if (attempts++ == 0) throw const FileSystemException('disco pieno');
        return FakeSpace(dir);
      },
    );
    await expectLater(accounts.space('owner@example.com'), throwsA(isA<FileSystemException>()));
    expect(await accounts.space('owner@example.com'), isA<FakeSpace>());
    await accounts.close();
  });

  test('due scritture insieme dello stesso segreto riescono e lasciano un file intero', () async {
    final dir = Directory.systemTemp.createTempSync('secret');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File(p.join(dir.path, 'drive.json'));
    final contents = [for (var i = 0; i < 8; i++) '$i' * 100000];
    await Future.wait([for (final value in contents) writeSecret(file, value)]);
    expect(contents, contains(file.readAsStringSync()));
    expect(dir.listSync(), hasLength(1));
  });
}

