// Immagini ostili, con un vips finto: gira anche dove libvips non c'è.
@TestOn('posix')
library;

import 'dart:io';

import 'package:kagami_server/kagami_server.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  late Directory dir;
  setUp(() async => dir = await Directory.systemTemp.createTemp('kagami-vips-'));
  tearDown(() => dir.delete(recursive: true));

  Future<String> script(String name, String body) async {
    final file = File(p.join(dir.path, name));
    await file.writeAsString('#!/bin/sh\n$body\n');
    await Process.run('chmod', ['+x', file.path]);
    return file.path;
  }

  File page() => File(p.join(dir.path, 'page.webp'))..writeAsBytesSync([0]);

  test('una copertina enorme non arriva a vips', () async {
    final marker = File(p.join(dir.path, 'vips-chiamato'));
    final tools = VipsImageTools(Directory(p.join(dir.path, 'scratch')),
        vips: await script('vips', 'touch "${marker.path}"'), header: await script('header', 'echo 100000'));
    expect(await tools.thumbnail(page()), isNull);
    expect(marker.existsSync(), isFalse);
  });

  test('un vips o un vipsheader che non finisce si uccide', () async {
    final hang = await script('hang', 'exec sleep 60');
    final small = await script('header', 'echo 100');
    for (final (vips, header) in [(hang, small), (small, hang)]) {
      final tools = VipsImageTools(Directory(p.join(dir.path, 'scratch')),
          vips: vips, header: header, timeout: const Duration(milliseconds: 300));
      expect(await tools.tiles(page(), [100]).timeout(const Duration(seconds: 20)), isNull);
      expect(await tools.thumbnail(page()).timeout(const Duration(seconds: 20)), isNull);
    }
  });
}
