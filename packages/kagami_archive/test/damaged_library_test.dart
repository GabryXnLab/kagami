// File alterati o a metà, nomi oltre il limite del filesystem e percorsi che
// escono dalla libreria: i casi d'errore di `stores.dart`.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:kagami_archive/drive.dart';
import 'package:kagami_archive/model.dart';
import 'package:kagami_archive/names.dart';
import 'package:kagami_archive/stores.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import 'archive_fakes.dart';

Map<String, Object?> _row(String key, String path) => {'key': key, 'path': path, 'title': key};

Series _series({String title = 'Test', String id = 'S1'}) => Series(
    provider: 'mangak', id: id, title: title, url: 'https://mangak.io/x', coverUrl: null,
    metadata: const {}, chapters: const []);

void main() {
  late Directory temp;
  late FakeDrive drive;

  setUp(() async {
    temp = await Directory.systemTemp.createTemp('kagami-damaged');
    drive = FakeDrive();
  });
  tearDown(() => temp.delete(recursive: true));

  DriveStore store({LocalStore? mirror}) => DriveStore(
      remote: drive, folderId: FakeDrive.root, staging: p.join(temp.path, 'staging'), mirror: mirror);

  group('library.json di Drive illeggibile', () {
    const damaged = {
      'troncato': '{"format":"malf","series":[{"key":"mang',
      'non un oggetto': '[]',
      'series non è un elenco': '{"series":{"a":1}}',
    };
    for (final MapEntry(key: name, value: text) in damaged.entries) {
      test('$name: non si riscrive', () async {
        drive.place('library.json', utf8.encode(text));
        await expectLater(store().writeLibraryRow(_row('mangak:S1', 'A')), throwsA(isA<DriveException>()));
        expect(utf8.decode(drive.read('library.json')!), text);
      });
    }

    test('togliendo una serie non si riscrive', () async {
      drive.place('library.json', utf8.encode('{"series":['));
      await expectLater(store().removeSeries('', 'mangak:S1'), throwsA(isA<DriveException>()));
      expect(utf8.decode(drive.read('library.json')!), '{"series":[');
    });

    test('che manca resta una libreria nuova', () async {
      await store().writeLibraryRow(_row('mangak:S1', 'A'));
      expect((jsonDecode(utf8.decode(drive.read('library.json')!)) as Map)['seriesCount'], 1);
    });
  });

  group('nomi lunghi', () {
    final title = '漫' * 90;

    test('le cartelle stanno nei 255 byte e tengono il suffisso', () {
      final series = seriesFolderName(_series(title: title, id: 'i' * 40));
      final chapter = chapterFolderName(Chapter('c' * 40, title, '1', ''));
      for (final name in [series, chapter]) {
        expect(utf8.encode('$name$workSuffix').length, lessThanOrEqualTo(255));
      }
      expect(series, endsWith('[mangak-${'i' * 30}]'));
      expect(chapter, endsWith('[${'c' * 30}]'));
      expect(chapter, startsWith('0001 - 漫'));
    });

    test('un titolo che ci sta resta com’è', () {
      expect(seriesFolderName(_series(title: 'a' * 70)), '${'a' * 70} [mangak-S1]');
      expect(chapterFolderName(Chapter('C1', '漫' * 40, '2', '')), '0002 - ${'漫' * 40} [C1]');
    });

    test('su Drive si scrivono e si rileggono i file di un capitolo dal percorso lungo', () async {
      final series = seriesFolderName(_series(title: title));
      final chapter = chapterFolderName(Chapter('C1', title, '1', ''));
      final path = p.posix.join(series, 'chapters', chapter);
      await store().writeChapterManifest(path, {'id': 'C1'});
      expect(await store().readJson(p.posix.join(path, chapterManifestFile)), {'id': 'C1'});
    });
  });

  group('percorso di libreria che esce dalla cartella', () {
    for (final path in ['..', '../fuori', 'a/../..', '/assoluto', r'a\..\..', '.', '']) {
      test('«$path» non si usa', () async {
        final root = p.join(temp.path, 'library');
        await Directory(root).create();
        await File(p.join(root, libraryFile)).writeAsString(jsonEncode({'series': [_row('mangak:S1', path)]}));
        expect(await LocalStore(root).existingFolder(_series()), isNull);
        drive.place('library.json', utf8.encode(jsonEncode({'series': [_row('mangak:S1', path)]})));
        expect(await store().existingFolder(_series()), isNull);
      });
    }
  });

  test('«Drive e telefono»: il capitolo rifatto sostituisce la copia vecchia', () async {
    final mirror = LocalStore(p.join(temp.path, 'phone'), hideFromGallery: false);
    const path = 'S/chapters/0001 - a [C1]';
    final old = Directory(p.join(mirror.root, 'S', 'chapters', '0001 - a [C1]'));
    await old.create(recursive: true);
    await File(p.join(old.path, '0001.webp')).writeAsString('monca');
    await File(p.join(old.path, chapterManifestFile)).writeAsString('{"complete":false}');

    final target = store(mirror: mirror);
    final work = await target.workspace(path);
    await File(p.join(work.path, '0001.webp')).writeAsBytes(Uint8List.fromList([1, 2, 3]));
    await File(p.join(work.path, chapterManifestFile)).writeAsString('{"complete":true}');
    await target.commitChapter(path, work, ['0001.webp', chapterManifestFile]);

    expect(await File(p.join(old.path, '0001.webp')).readAsBytes(), [1, 2, 3]);
    expect(await File(p.join(old.path, chapterManifestFile)).readAsString(), '{"complete":true}');
  });
}
