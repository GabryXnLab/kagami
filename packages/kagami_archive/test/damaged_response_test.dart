// Risposte di Drive alterate o interrotte a metà, e immagini troncate.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:kagami_archive/drive.dart';
import 'package:kagami_archive/images.dart';
import 'package:kagami_archive/model.dart';
import 'package:test/test.dart';

import 'archive_fakes.dart';

class _Online implements NetworkState {
  @override
  bool get isOnline => true;
  @override
  void failed() {}
  @override
  void succeeded() {}
  @override
  Future<bool> check() async => true;
}

void main() {
  late HttpServer server;
  late DriveClient client;

  /// Il corpo mandato a ogni richiesta, e quanti byte dichiararne: più di
  /// quelli mandati è una connessione caduta a metà.
  var body = '';
  int? declared;

  setUp(() async {
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) async {
      final bytes = utf8.encode(body);
      final socket = await request.response.detachSocket(writeHeaders: false);
      socket.write('HTTP/1.1 200 OK\r\nContent-Length: ${declared ?? bytes.length}\r\n'
          'Connection: close\r\n\r\n');
      socket.add(bytes);
      await socket.flush();
      await socket.close();
    });
    client = DriveClient(
      ({bool refresh = false}) async => 'token',
      network: _Online(),
      endpoint: (path, query) => Uri(scheme: 'http', host: server.address.address, port: server.port, path: path),
    );
    declared = null;
  });
  tearDown(() async {
    client.close();
    await server.close(force: true);
  });

  final calls = <String, Future<Object?> Function()>{
    'elenco': () => client.query('x'),
    'file': () => client.file('id'),
    'proprietario': () => client.owned('id'),
    'permessi': () => client.sharedWith('id'),
  };

  for (final MapEntry(key: name, value: call) in calls.entries) {
    test('$name: una pagina che non è JSON è una risposta non valida', () async {
      body = '<html>accedi alla rete</html>';
      await expectLater(call(), throwsA(isA<DriveException>()));
    });

    test('$name: una risposta interrotta a metà è rete che manca', () async {
      body = '{"files":[';
      declared = 500;
      await expectLater(call(), throwsA(isA<DriveOffline>()));
    });
  }

  test('il testo di un file interrotto a metà è rete che manca', () async {
    body = 'mezzo';
    declared = 500;
    await expectLater(client.text('id'), throwsA(isA<DriveOffline>()));
  });

  test('un’immagine troncata a qualunque lunghezza non fa cadere chi la misura', () {
    final jpeg = Uint8List.fromList(
        [0xFF, 0xD8, 0xFF, 0xE0, 0, 4, 0, 0, 0xFF, 0xC0, 0, 11, 8, 0, 120, 0, 80, 1, 0, 0]);
    final gif = Uint8List.fromList([...ascii.encode('GIF89a'), 80, 0, 120, 0]);
    final avif = Uint8List.fromList([0, 0, 0, 24, ...ascii.encode('ftypavif'), 0, 0, 0, 0,
      ...ascii.encode('ispe'), 0, 0, 0, 0, 0, 0, 0, 80, 0, 0, 0, 120]);
    for (final full in [webp(80, 120), png(80, 120), jpeg, gif, avif]) {
      expect(imageSize(full), (80, 120));
      for (var length = 0; length < full.length; length++) {
        final cut = full.sublist(0, length);
        expect(() => imageSize(cut), returnsNormally, reason: '$length');
        try {
          imageExtension(cut);
        } on ProviderError {
          // È il rifiuto atteso.
        }
      }
    }
  });
}
