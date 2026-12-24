import 'dart:io';

import 'package:kagami_server/kagami_server.dart';
import 'package:test/test.dart';

void main() {
  late ServerPaths paths;
  setUp(() async => paths = ServerPaths(await Directory.systemTemp.createTemp('kagami-config-')));
  tearDown(() => paths.root.delete(recursive: true));

  test('config.json e setup.json assenti valgono i predefiniti, rovinati fermano', () async {
    expect((await ServerConfig.load(paths)).host, '0.0.0.0');
    expect(await AppliedSetup.load(paths), isNull);
    await paths.config.writeAsString('{"host": "127.0.0.1",');
    await paths.setup.writeAsString('[]');
    await expectLater(ServerConfig.load(paths), throwsFormatException);
    await expectLater(AppliedSetup.load(paths), throwsFormatException);
  });

  test('il backend è un indirizzo http o https', () {
    SetupBackend? of(String url) => SetupBackend.fromJson({'url': url, 'anonKey': 'k'});
    expect(of('https://db.example.com'), isNotNull);
    expect(of('http://192.168.1.2:8000'), isNotNull);
    expect(of('file://host/etc'), isNull);
    expect(of('ftp://db.example.com'), isNull);
  });
}
