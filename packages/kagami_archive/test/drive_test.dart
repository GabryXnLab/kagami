import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:kagami_archive/drive.dart';
import 'package:test/test.dart';

class _AlwaysOnline implements NetworkState {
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
  late Directory tempDir;

  setUp(() async {
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    tempDir = await Directory.systemTemp.createTemp('kagami_drive_test_');
  });

  tearDown(() async {
    await server.close(force: true);
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  DriveClient makeClient({
    int multipartLimit = 5 * 1024 * 1024,
    int resumableChunkSize = 1024 * 1024,
  }) =>
      DriveClient(
        ({bool refresh = false}) async => 'token',
        network: _AlwaysOnline(),
        endpoint: (path, query) => Uri(
          scheme: 'http',
          host: server.address.address,
          port: server.port,
          path: path,
          queryParameters: query.isEmpty ? null : query,
        ),
        multipartLimit: multipartLimit,
        resumableChunkSize: resumableChunkSize,
      );

  test('DriveItem parsing di ownedByMe e capabilities (retrocompatibile)', () {
    final full = DriveItem.fromJson({
      'id': 'f1',
      'name': 'serie.cbz',
      'size': '1024',
      'ownedByMe': true,
      'capabilities': {
        'canTrash': false,
        'canEdit': true,
      },
    });
    expect(full.ownedByMe, isTrue);
    expect(full.canTrash, isFalse);
    expect(full.canEdit, isTrue);
    expect(full.toJson()['ownedByMe'], isTrue);
    expect(full.toJson()['capabilities'], {'canTrash': false, 'canEdit': true});

    final minimal = DriveItem.fromJson({'id': 'f2', 'name': 'vecchio.cbz'});
    expect(minimal.ownedByMe, isNull);
    expect(minimal.canTrash, isNull);
    expect(minimal.canEdit, isNull);
    expect(minimal.toJson().containsKey('ownedByMe'), isFalse);
    expect(minimal.toJson().containsKey('capabilities'), isFalse);
  });

  test('storageQuotaExceeded espone reason e non viene mai ritentato', () async {
    var requests = 0;
    server.listen((req) async {
      requests++;
      req.response
        ..statusCode = HttpStatus.forbidden
        ..headers.contentType = ContentType.json
        ..write(jsonEncode({
          'error': {
            'code': 403,
            'message': 'The user has exceeded their Drive storage quota.',
            'errors': [
              {'reason': 'storageQuotaExceeded'},
            ],
          },
        }));
      await req.response.close();
    });

    final client = makeClient();
    addTearDown(client.close);

    DriveException? caught;
    try {
      await client.file('abc');
    } on DriveException catch (e) {
      caught = e;
    }

    expect(caught, isNotNull);
    expect(caught!.status, HttpStatus.forbidden);
    expect(caught.reason, 'storageQuotaExceeded');
    expect(caught.isStorageQuotaExceeded, isTrue);
    expect(requests, 1);
  });

  test('resumable upload invia chunk da 256 KiB e avanza su 308 con Range',
      () async {
    const chunkSize = 256 * 1024;
    const totalSize = chunkSize * 2 + 123;
    final data = Uint8List.fromList(List.generate(totalSize, (i) => i % 251));
    final file = File('${tempDir.path}/big.bin')..writeAsBytesSync(data);

    final received = BytesBuilder(copy: false);
    final contentRanges = <String?>[];
    String? fieldsRequested;

    server.listen((req) async {
      if (req.method == 'POST' && req.uri.path == '/upload/drive/v3/files') {
        expect(req.uri.queryParameters['uploadType'], 'resumable');
        await req.drain<void>();
        req.response
          ..statusCode = HttpStatus.ok
          ..headers.set(
            HttpHeaders.locationHeader,
            'http://${server.address.address}:${server.port}/upload-session/1',
          );
        await req.response.close();
        return;
      }

      if (req.method == 'PUT' && req.uri.path == '/upload-session/1') {
        fieldsRequested = req.uri.queryParameters['fields'];
        contentRanges.add(req.headers.value(HttpHeaders.contentRangeHeader));
        final chunk = await req.fold<BytesBuilder>(
          BytesBuilder(copy: false),
          (b, d) => b..add(d),
        );
        final bytes = chunk.takeBytes();
        if (received.length == 0) {
          // Simula un 308 che conferma solo la metà del primo chunk.
          final accepted = bytes.length ~/ 2;
          received.add(bytes.sublist(0, accepted));
          req.response
            ..statusCode = 308
            ..headers.set(HttpHeaders.rangeHeader, 'bytes=0-${accepted - 1}');
          await req.response.close();
          return;
        }
        received.add(bytes);
        if (received.length < totalSize) {
          req.response
            ..statusCode = 308
            ..headers.set(
              HttpHeaders.rangeHeader,
              'bytes=0-${received.length - 1}',
            );
          await req.response.close();
          return;
        }
        req.response
          ..statusCode = HttpStatus.ok
          ..headers.contentType = ContentType.json
          ..write(jsonEncode({
            'id': 'uploaded-1',
            'name': 'big.bin',
            'size': '$totalSize',
            'ownedByMe': true,
            'capabilities': {'canTrash': true, 'canEdit': true},
          }));
        await req.response.close();
        return;
      }

      req.response.statusCode = HttpStatus.notFound;
      await req.response.close();
    });

    final client = makeClient(
      multipartLimit: 1024,
      resumableChunkSize: chunkSize,
    );
    addTearDown(client.close);

    final item = await client.upload(file, name: 'big.bin', parentId: 'root');
    expect(item.id, 'uploaded-1');
    expect(item.ownedByMe, isTrue);
    expect(item.canTrash, isTrue);
    expect(item.canEdit, isTrue);
    expect(fieldsRequested, contains('ownedByMe'));
    expect(fieldsRequested, contains('capabilities(canTrash,canEdit)'));
    expect(received.takeBytes(), data);
    expect(contentRanges, [
      'bytes 0-${chunkSize - 1}/$totalSize',
      'bytes ${chunkSize ~/ 2}-${chunkSize ~/ 2 + chunkSize - 1}/$totalSize',
      'bytes ${chunkSize ~/ 2 + chunkSize}-${totalSize - 1}/$totalSize',
    ]);
  });

  test('resumable upload ricrea la sessione su 410 Gone', () async {
    const chunkSize = 256 * 1024;
    const totalSize = chunkSize + 10;
    final data = Uint8List.fromList(List.generate(totalSize, (i) => i % 199));
    final file = File('${tempDir.path}/retry.bin')..writeAsBytesSync(data);

    var sessions = 0;
    final received = BytesBuilder(copy: false);

    server.listen((req) async {
      if (req.method == 'POST' && req.uri.path == '/upload/drive/v3/files') {
        sessions++;
        await req.drain<void>();
        req.response
          ..statusCode = HttpStatus.ok
          ..headers.set(
            HttpHeaders.locationHeader,
            'http://${server.address.address}:${server.port}/upload-session/$sessions',
          );
        await req.response.close();
        return;
      }

      if (req.method == 'PUT' && req.uri.path == '/upload-session/1') {
        await req.drain<void>();
        req.response.statusCode = HttpStatus.gone;
        await req.response.close();
        return;
      }

      if (req.method == 'PUT' && req.uri.path == '/upload-session/2') {
        final chunk = await req.fold<BytesBuilder>(
          BytesBuilder(copy: false),
          (b, d) => b..add(d),
        );
        received.add(chunk.takeBytes());
        if (received.length < totalSize) {
          req.response
            ..statusCode = 308
            ..headers.set(
              HttpHeaders.rangeHeader,
              'bytes=0-${received.length - 1}',
            );
          await req.response.close();
          return;
        }
        req.response
          ..statusCode = HttpStatus.created
          ..headers.contentType = ContentType.json
          ..write(jsonEncode({'id': 'uploaded-2', 'name': 'retry.bin'}));
        await req.response.close();
        return;
      }

      req.response.statusCode = HttpStatus.notFound;
      await req.response.close();
    });

    final client = makeClient(
      multipartLimit: 1024,
      resumableChunkSize: chunkSize,
    );
    addTearDown(client.close);

    final item = await client.upload(file, name: 'retry.bin', parentId: 'root');
    expect(item.id, 'uploaded-2');
    expect(sessions, 2);
    expect(received.takeBytes(), data);
  });
}
