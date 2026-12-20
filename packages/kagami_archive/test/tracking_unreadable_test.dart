import 'dart:convert';
import 'dart:io';

import 'package:kagami_archive/elsewhere.dart';
import 'package:kagami_archive/jobs.dart';
import 'package:kagami_archive/stores.dart';
import 'package:kagami_archive/tracking.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  late Directory temporary;
  late File file;
  const seriesRow = {
    'provider': 'mangak',
    'id': 'S1',
    'title': 'Uno',
    'url': 'https://mangak.io/uno',
    'target': {'destination': 'drive', 'folderId': 'cartella'},
  };

  setUp(() {
    temporary = Directory.systemTemp.createTempSync('tracking');
    file = File(p.join(temporary.path, 'ongoing.json'));
  });
  tearDown(() => temporary.deleteSync(recursive: true));

  test('un file corrotto non si riscrive da vuoto: forget lancia e il file resta', () async {
    file.writeAsStringSync('{"series": [${jsonEncode(seriesRow)}');
    final before = file.readAsStringSync();
    await expectLater(Tracking(file).forget('mangak:S1'), throwsFormatException);
    expect(file.readAsStringSync(), before);
  });

  test('un file illeggibile non si riscrive da vuoto', () async {
    // Una cartella al posto del file: esiste, ma non si legge come testo.
    Directory(file.path).createSync();
    await expectLater(Tracking(file).forget('mangak:S1'), throwsA(isA<FileSystemException>()));
    expect(FileSystemEntity.isDirectorySync(file.path), isTrue);
  });

  test('un file che non c\'è è vuoto: forget non fa niente e non lancia', () async {
    await Tracking(file).forget('mangak:S1');
    expect(await Tracking(file).load(), isEmpty);
  });

  test('un file valido si legge e forget toglie solo la serie chiesta', () async {
    file.writeAsStringSync(jsonEncode({'series': [seriesRow, {...seriesRow, 'id': 'S2'}]}));
    await Tracking(file).forget('mangak:S1');
    expect((await Tracking(file).load()).map((e) => e.id), ['S2']);
  });

  // Stessa famiglia: ogni file che si rilegge per riscriverlo.
  test('la coda corrotta non si riscrive da vuota', () async {
    final files = ArchiveFiles(temporary.path);
    final queue = File(p.join(temporary.path, 'archive', 'queue.json'))..createSync(recursive: true);
    queue.writeAsStringSync('{"jobs": [');
    final job = ArchiveJob(
      id: 'j1',
      url: 'https://mangak.io/uno',
      title: 'Uno',
      target: const ArchiveTarget(destination: ArchiveDestination.drive, folderId: 'c'),
    );
    await expectLater(files.enqueue(job), throwsFormatException);
    expect(queue.readAsStringSync(), '{"jobs": [');
  });

  test('il registro «altrove» corrotto non si riscrive da vuoto', () async {
    file.writeAsStringSync('{"series": {');
    final log = ElsewhereLog(file);
    await expectLater(
      log.put(Elsewhere(key: 'a:b', checkedAt: DateTime.now(), sites: const {})),
      throwsFormatException,
    );
    expect(file.readAsStringSync(), '{"series": {');
  });

  test('downloads.json corrotto non si riscrive con la sola riga nuova', () async {
    final root = Directory(p.join(temporary.path, 'lib'))..createSync();
    Directory(p.join(root.path, 'reading')).createSync();
    final downloads = File(p.join(root.path, 'reading', 'downloads.json'))..writeAsStringSync('{"series": [');
    await expectLater(LocalStore(root.path).writeLibraryRow({'key': 'a:b', 'path': 'x'}), throwsFormatException);
    expect(downloads.readAsStringSync(), '{"series": [');
  });
}
