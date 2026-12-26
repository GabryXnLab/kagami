// Il motore dell'archivio su una cartella vera e su un Drive in memoria:
// ripresa, riparazione, indici, partenza da un capitolo, e la convivenza
// con ciò che il server ha già scritto nella stessa libreria.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:test/test.dart';
import 'package:kagami_archive/archiver.dart';
import 'package:kagami_archive/indexes.dart';
import 'package:kagami_archive/manual.dart';
import 'package:kagami_archive/model.dart';
import 'package:kagami_archive/providers/asurascans.dart';
import 'package:kagami_archive/providers/coffeemanga.dart';
import 'package:kagami_archive/providers/mangak.dart';
import 'package:kagami_archive/stores.dart';
import 'package:kagami_archive/drive.dart';
import 'package:kagami_archive/http.dart';
import 'package:path/path.dart' as p;

import 'archive_fakes.dart';

Map<String, Object?> readJson(File file) => jsonDecode(file.readAsStringSync()) as Map<String, Object?>;

Map<String, Object?> driveJson(FakeDrive drive, String path) =>
    jsonDecode(utf8.decode(drive.read(path)!)) as Map<String, Object?>;

void main() {
  late Directory temporary;
  late FakeMangaK http;
  late Series series;
  late FakeImageTools images;
  final provider = MangaK();

  setUp(() async {
    temporary = await Directory.systemTemp.createTemp('kagami-archive');
    http = FakeMangaK();
    series = await provider.fetchSeries('https://mangak.io/test-series', http);
    images = FakeImageTools();
  });

  tearDown(() => temporary.delete(recursive: true));

  String libraryPath() => p.join(temporary.path, 'library');

  Archiver local({ArchiveStore? store}) => Archiver(
        provider: provider,
        http: http,
        store: store ?? LocalStore(libraryPath()),
        scratch: Directory(p.join(temporary.path, 'scratch')),
        images: images,
        delay: Duration.zero,
      );

  group('in una cartella del telefono', () {
    test('le tavole di un capitolo scendono insieme, nell\'ordine giusto', () async {
      http.imageDelay = const Duration(milliseconds: 20);
      final result = await local().download(series, ids: {'1'});
      expect(result.failed, isEmpty);
      expect(http.mostAtOnce, 2);
      final chapter = readJson(File(p.join(libraryPath(), result.folder, 'chapters', '0001 - Chapter 1 [C1]', 'chapter.json')));
      expect((chapter['pages'] as List).map((page) => (page as Map)['source']), http.urls[1]);
    });

    test('scarica, riprende e ripara', () async {
      final archiver = local();
      final first = await archiver.download(series);
      expect((first.completed, first.pagesDownloaded), (2, 3));
      expect(first.failed, isEmpty);
      final folder = Directory(p.join(libraryPath(), first.folder));
      expect(p.basename(folder.path), 'Test Series [mangak-S1]');
      final manifest = readJson(File(p.join(folder.path, 'series.json')));
      expect(manifest['schemaVersion'], 3);
      expect(manifest['metadataSchemaVersion'], 2);
      final metadata = manifest['metadata'] as Map;
      expect(metadata['description'], 'A story');
      expect(metadata['artists'], ['Artist']);
      expect((metadata['source'] as Map)['summary'], 'A story');
      final cover = manifest['cover'] as Map;
      expect((cover['file'], cover['thumbnail'], cover['width'], cover['height']),
          ('cover.webp', 'cover.thumb.webp', 80, 120));
      expect(File(p.join(folder.path, 'cover.thumb.webp')).existsSync(), isTrue);
      final chapters = Directory(p.join(folder.path, 'chapters')).listSync().map((e) => p.basename(e.path)).toList()..sort();
      expect(chapters, ['0001 - Chapter 1 [C1]', '0002 - Chapter 2 [C2]']);
      final chapter = readJson(File(p.join(folder.path, 'chapters', chapters.first, 'chapter.json')));
      expect(chapter['complete'], isTrue);
      expect((chapter['pages'] as List).map((page) => (page as Map)['file']), ['0001.webp', '0002.webp']);
      expect((chapter['metadata'] as Map)['updatedAt'], 'yesterday');
      expect(((chapter['metadata'] as Map)['source'] as Map).containsKey('latest_comments'), isFalse);

      final second = await archiver.download(series);
      expect((second.pagesDownloaded, second.pagesSkipped), (0, 3));
      expect(http.imageRequests, hasLength(4));

      final damaged = File(p.join(folder.path, 'chapters', chapters.first, '0002.webp'));
      damaged.writeAsStringSync('broken');
      final third = await archiver.download(series);
      expect((third.pagesDownloaded, third.pagesSkipped), (1, 2));
      expect(damaged.readAsBytesSync(), http.images[http.urls[1]![1]]);
    });

    test('un capitolo finito è già negli indici, prima della fine del giro', () async {
      final seen = <List<Object?>>[];
      String? folder;
      await Archiver(
        provider: provider,
        http: http,
        store: LocalStore(libraryPath()),
        scratch: Directory(p.join(temporary.path, 'scratch')),
        images: images,
        delay: Duration.zero,
        onEvent: (event) {
          if (event is! ChapterFinished) return;
          folder ??= Directory(libraryPath())
              .listSync()
              .whereType<Directory>()
              .firstWhere((dir) => p.basename(dir.path).startsWith('Test Series'))
              .path;
          final index = readJson(File(p.join(folder!, 'index.json')));
          seen.add([
            for (final entry in (index['chapters'] as List).cast<Map>())
              if (entry['complete'] == true) entry['number'],
          ]);
        },
      ).download(series);
      expect(seen, [
        ['1'],
        ['1', '2'],
      ]);
    });

    test('gli indici descrivono serie e pagine, e la libreria resta del server', () async {
      final library = libraryPath();
      Directory(library).createSync(recursive: true);
      // La riga del server: l'app non la tocca, e non tocca library.json.
      final serverLibrary = File(p.join(library, 'library.json'))
        ..writeAsStringSync(jsonEncode({'format': 'malf', 'formatVersion': 1, 'series': []}));
      final before = serverLibrary.readAsStringSync();
      final result = await local().download(series);
      expect(serverLibrary.readAsStringSync(), before);
      expect(File(p.join(library, '.nomedia')).existsSync(), isTrue);
      final rows = readJson(File(p.join(library, 'reading', 'downloads.json')))['series'] as List;
      final row = rows.single as Map;
      expect(row['key'], 'mangak:S1');
      expect(row['path'], result.folder);
      expect((row['chapterCount'], row['archivedChapterCount'], row['pageCount']), (2, 2, 3));
      expect(row['coverThumbnail'], 'cover.thumb.webp');
      expect(row['latestChapterNumber'], '2');
      expect(row['authors'], ['Writer']);
      final folder = p.join(library, result.folder);
      final index = readJson(File(p.join(folder, 'index.json')));
      final entries = (index['chapters'] as List).cast<Map>();
      expect(entries.map((c) => c['number']), ['1', '2']);
      expect(entries.map((c) => c['order']), [0, 1]);
      expect(entries.first['sortKey'], 1.0);
      expect(entries.first['complete'], isTrue);
      expect(index['signature'], row['signature']);
      final pages = (readJson(File(p.join(folder, 'pages.json')))['pages'] as Map)['C1'] as List;
      expect(pages.map((page) => (page as Map)['file']), ['0001.webp', '0002.webp']);
      expect(((pages.first as Map)['width'], (pages.first as Map)['height']), (80, 120));
    });

    test('la firma è quella che calcola il server', () {
      // `json.dumps(sort_keys=True, ensure_ascii=False)` con i separatori
      // di Python, e i numeri con la virgola scritti come li scrive lui.
      expect(pythonDumps([{'b': 1.0, 'a': null, 'c': 'è'}]), '[{"a": null, "b": 1.0, "c": "è"}]');
      expect(pythonDumps({'x': 16.5, 'y': [true, 2]}), '{"x": 16.5, "y": [true, 2]}');
    });

    test('una tavola che manca lascia il capitolo da riprendere', () async {
      http.failOnce = http.urls[1]![1];
      final first = await local().download(series, ids: {'1'});
      expect((first.completed, first.failed.length), (0, 1));
      // Mai un capitolo a metà fra quelli leggibili.
      final chapters = Directory(p.join(libraryPath(), first.folder, 'chapters')).listSync().map((e) => p.basename(e.path));
      expect(chapters, ['0001 - Chapter 1 [C1].part']);
      final second = await local().download(series, ids: {'1'});
      expect((second.completed, second.pagesDownloaded, second.pagesSkipped), (1, 1, 1));
      final after = Directory(p.join(libraryPath(), first.folder, 'chapters')).listSync().map((e) => p.basename(e.path));
      expect(after, ['0001 - Chapter 1 [C1]']);
    });

    test('un WebP troncato non diventa una tavola', () async {
      http.images[http.urls[1]!.first] = Uint8List.sublistView(webp(80, 120, 'page'), 0, 40);
      final result = await local().download(series, ids: {'1'});
      expect(result.completed, 0);
      expect(result.failed.single.error, contains('incompleta'));
    });

    test('dal capitolo scelto in poi: i precedenti restano in elenco', () async {
      final archiver = local();
      final result = await archiver.download(series, start: '2');
      expect((result.chapters, result.completed), (1, 1));
      expect(result.settled, ['C1', 'C2']);
      final folder = p.join(libraryPath(), result.folder);
      expect(Directory(p.join(folder, 'chapters')).listSync().map((e) => p.basename(e.path)), ['0002 - Chapter 2 [C2]']);
      expect((readJson(File(p.join(folder, 'series.json')))['chapters'] as List).map((c) => (c as Map)['number']), ['1', '2']);
      final index = readJson(File(p.join(folder, 'index.json')));
      final [missing, archived] = (index['chapters'] as List).cast<Map>();
      expect((missing['archived'], missing['complete'], missing['pageCount'], missing['path']), (false, false, 0, null));
      expect(archived['complete'], isTrue);
      expect((index['chapterCount'], index['archivedChapterCount']), (2, 1));
      final completing = await archiver.download(series, start: '1');
      expect((completing.chapters, completing.pagesSkipped), (2, 1));
    });

    test('una scheda: metadati, copertina e indici, nessuna tavola', () async {
      final result = await local().download(series, ids: {});
      expect((result.chapters, result.completed, result.failed.length), (0, 0, 0));
      expect(result.settled, ['C1', 'C2']);
      expect(http.imageRequests, [series.coverUrl]);
      final folder = p.join(libraryPath(), result.folder);
      expect(Directory(folder).listSync().map((e) => p.basename(e.path)).toSet(),
          {'series.json', 'cover.webp', 'cover.thumb.webp', 'index.json', 'pages.json'});
      final index = readJson(File(p.join(folder, 'index.json')));
      expect((index['chapterCount'], index['archivedChapterCount'], index['source']),
          (2, 0, 'https://mangak.io/test-series'));
      expect((index['chapters'] as List).map((c) => (c as Map)['archived']), [false, false]);
      expect((readJson(File(p.join(folder, 'pages.json')))['pages'] as Map), isEmpty);
      final row = (readJson(File(p.join(libraryPath(), 'reading', 'downloads.json')))['series'] as List).single as Map;
      expect((row['key'], row['source'], row['archivedChapterCount'], row['coverThumbnail']),
          ('mangak:S1', 'https://mangak.io/test-series', 0, 'cover.thumb.webp'));
    });

    test('la scheda di una serie già scaricata non toglie capitoli', () async {
      final archiver = local();
      final first = await archiver.download(series, ids: {'1'});
      http.addChapter(3, 'Chapter 3', 'C3', ['https://rx.qvzre.org/d.webp']);
      series = await provider.fetchSeries('https://mangak.io/test-series', http);
      final requests = http.imageRequests.length;
      final card = await archiver.download(series, ids: {});
      expect(card.folder, first.folder);
      expect(http.imageRequests.skip(requests).where((url) => !url.contains('covers')), isEmpty);
      final folder = p.join(libraryPath(), card.folder);
      expect(Directory(p.join(folder, 'chapters')).listSync().map((e) => p.basename(e.path)), ['0001 - Chapter 1 [C1]']);
      final index = readJson(File(p.join(folder, 'index.json')));
      expect((index['chapters'] as List).map((c) => ((c as Map)['id'], c['complete'])),
          [('C1', true), ('C2', false), ('C3', false)]);
      expect(((readJson(File(p.join(folder, 'pages.json')))['pages'] as Map)['C1'] as List), hasLength(2));
    });

    test('una selezione che non trova niente resta un errore', () async {
      await expectLater(local().download(series, ids: {'99'}), throwsA(isA<ProviderError>()));
    });

    test('le tavole alte hanno le tessere, e una ripresa non le rifà', () async {
      http = FakeMangaK(tallPages: true);
      series = await provider.fetchSeries('https://mangak.io/test-series', http);
      final archiver = local();
      final result = await archiver.download(series, ids: {'1'});
      final chapter = p.join(libraryPath(), result.folder, 'chapters', '0001 - Chapter 1 [C1]');
      final record = (readJson(File(p.join(chapter, 'chapter.json')))['pages'] as List).first as Map;
      expect((record['tiles'] as List).map((t) => (t as Map)['file']), ['0001-01.webp', '0001-02.webp', '0001-03.webp']);
      expect((record['tiles'] as List).map((t) => (t as Map)['height']), [1000, 1000, 1000]);
      expect(File(p.join(chapter, '0001.webp')).readAsBytesSync(), http.images[http.urls[1]!.first]);
      final pages = (readJson(File(p.join(p.dirname(p.dirname(chapter)), 'pages.json')))['pages'] as Map)['C1'] as List;
      expect(((pages.first as Map)['tiles'] as List).first,
          {'file': '0001-01.webp', 'height': 1000, 'bytes': ((record['tiles'] as List).first as Map)['size']});
      final made = images.tilesMade;
      await archiver.download(series, ids: {'1'});
      expect(images.tilesMade, made);
      File(p.join(chapter, '0001-03.webp')).writeAsStringSync('rotta');
      await archiver.download(series, ids: {'1'});
      expect(images.tilesMade, made + 1);
    });
  });

  group('schede manuali', () {
    Directory scratch() => Directory(p.join(temporary.path, 'scratch'));

    test('il link si normalizza e dà sempre la stessa chiave', () {
      expect(normalizeLink(' HTTPS://Example.COM/Manga/X/#capitolo-3 '), 'https://example.com/Manga/X');
      expect(normalizeLink('https://example.com/manga?id=4/'), 'https://example.com/manga?id=4');
      expect(manualSeriesKey('https://example.com/Manga/X/'), manualSeriesKey('https://EXAMPLE.com/Manga/X#top'));
      expect(manualSeriesKey('https://example.com/Manga/X'), matches(RegExp(r'^manual:[0-9a-f]{12}$')));
      expect(manualSeriesKey('https://example.com/Manga/X'), isNot(manualSeriesKey('https://example.com/Manga/Y')));
      expect(manualSeriesId(), matches(RegExp(r'^[0-9a-f]{12}$')));
      expect(manualSeriesId(), isNot(manualSeriesId()));
    });

    test('sul telefono: serie senza capitoli, copertina e riga in downloads.json', () async {
      final written = await writeManualSeries(
        LocalStore(libraryPath()),
        title: 'Un manga / qualsiasi',
        link: 'https://Example.com/manga/qualsiasi/',
        cover: png(60, 90),
        metadata: const {'description': 'Trama', 'status': 'Ongoing', 'authors': ['Autore']},
        images: images,
        scratch: scratch(),
      );
      final id = manualSeriesId('https://example.com/manga/qualsiasi');
      expect(written.key, 'manual:$id');
      expect(written.folder, 'Un manga qualsiasi [manual-$id]');
      final folder = p.join(libraryPath(), written.folder);
      expect(Directory(folder).listSync().map((e) => p.basename(e.path)).toSet(),
          {'series.json', 'cover.png', 'cover.thumb.webp', 'index.json', 'pages.json'});
      final manifest = readJson(File(p.join(folder, 'series.json')));
      expect((manifest['provider'], manifest['source'], (manifest['chapters'] as List).length),
          ('manual', 'https://Example.com/manga/qualsiasi/', 0));
      expect(((manifest['metadata'] as Map)['releaseStatus'], (manifest['cover'] as Map)['width']), ('ongoing', 60));
      final index = readJson(File(p.join(folder, 'index.json')));
      expect((index['key'], index['chapterCount'], index['archivedChapterCount']), ('manual:$id', 0, 0));
      final row = (readJson(File(p.join(libraryPath(), 'reading', 'downloads.json')))['series'] as List).single as Map;
      expect((row['key'], row['path'], row['provider'], row['cover'], row['coverThumbnail']),
          ('manual:$id', written.folder, 'manual', 'cover.png', 'cover.thumb.webp'));
      expect(row['authors'], ['Autore']);
    });

    test('senza link: source null, id a caso; riscriverla tiene la copertina', () async {
      final store = LocalStore(libraryPath());
      final first = await writeManualSeries(store, title: 'Senza link', cover: png(10, 10), scratch: scratch());
      final id = first.key.split(':').last;
      final again = await writeManualSeries(store, title: 'Senza link, rinominata', id: id, scratch: scratch());
      expect(again.folder, first.folder);
      final manifest = readJson(File(p.join(libraryPath(), first.folder, 'series.json')));
      expect((manifest['source'], manifest['title'], (manifest['cover'] as Map)['file']),
          (null, 'Senza link, rinominata', 'cover.png'));
      final rows = readJson(File(p.join(libraryPath(), 'reading', 'downloads.json')))['series'] as List;
      expect(rows.map((row) => (row as Map)['title']), ['Senza link, rinominata']);
    });

    test('una copertina da un indirizzo arriva se può, altrimenti la scheda nasce senza', () async {
      final cover = series.coverUrl!;
      final made = await writeManualSeries(LocalStore(libraryPath()),
          title: 'Con copertina', link: 'https://mangak.io/altro', coverUrl: cover, http: http, scratch: scratch());
      expect(File(p.join(libraryPath(), made.folder, 'cover.webp')).existsSync(), isTrue);
      final missing = await writeManualSeries(LocalStore(libraryPath()),
          title: 'Senza copertina', coverUrl: 'http://example.org/a.png', scratch: scratch());
      final manifest = readJson(File(p.join(libraryPath(), missing.folder, 'series.json')));
      expect(manifest['cover'], isNull);
    });
  });

  test('Asura Scans fa la stessa strada degli altri siti', () async {
    final asura = FakeAsuraScans();
    final provider = AsuraScans();
    final series = await provider.fetchSeries('https://asurascans.com/comics/war-of-extinction-bd5bdaf8', asura);
    final result = await Archiver(
      provider: provider,
      http: asura,
      store: LocalStore(libraryPath()),
      scratch: Directory(p.join(temporary.path, 'scratch')),
      images: images,
      delay: Duration.zero,
    ).download(series);
    expect((result.completed, result.pagesDownloaded), (2, 3));
    expect(result.failed, isEmpty);
    final folder = p.join(libraryPath(), result.folder);
    expect(p.basename(folder), 'War of Extinction [asurascans-war-of-extinction]');
    final manifest = readJson(File(p.join(folder, 'series.json')));
    expect((manifest['metadata'] as Map)['genres'], ['Action', 'Fantasy', 'Manhwa']);
    final chapters = Directory(p.join(folder, 'chapters')).listSync().map((e) => p.basename(e.path)).toList()..sort();
    expect(chapters, ['0001 - Chapter 1 [101]', '0002 - Chapter 2 - The Arena [102]']);
    final index = readJson(File(p.join(folder, 'index.json')));
    expect((index['chapters'] as List).map((c) => ((c as Map)['id'], c['complete'])), [('101', true), ('102', true)]);
  });

  test('Coffee Manga fa la stessa strada degli altri siti', () async {
    final coffee = FakeCoffeeManga();
    final provider = CoffeeManga();
    final series = await provider.fetchSeries(FakeCoffeeManga.url, coffee);
    final result = await Archiver(
      provider: provider,
      http: coffee,
      store: LocalStore(libraryPath()),
      scratch: Directory(p.join(temporary.path, 'scratch')),
      images: images,
      delay: Duration.zero,
    ).download(series);
    expect((result.completed, result.pagesDownloaded), (2, 4));
    expect(result.failed, isEmpty);
    final folder = p.join(libraryPath(), result.folder);
    expect(p.basename(folder), 'The House Without Time [coffeemanga-the-house-without-time]');
    final chapters = Directory(p.join(folder, 'chapters')).listSync().map((e) => p.basename(e.path)).toList()..sort();
    expect(chapters, ['0001 - Chapter 1 [chapter-1]', '0001.5 - Chapter 1.5 [chapter-1-5]']);
  });

  group('direttamente su Drive', () {
    late FakeDrive drive;
    DriveStore store({LocalStore? mirror}) => DriveStore(
          remote: drive,
          folderId: FakeDrive.root,
          staging: p.join(temporary.path, 'staging'),
          mirror: mirror,
        );

    setUp(() => drive = FakeDrive());

    test('le tavole salgono e lasciano il telefono', () async {
      final result = await local(store: store()).download(series);
      expect(result.failed, isEmpty);
      final chapter = '${result.folder}/chapters/0001 - Chapter 1 [C1]';
      expect(drive.namesIn(chapter), ['0001.webp', '0002.webp', 'chapter.json']);
      expect(drive.read('$chapter/0002.webp'), http.images[http.urls[1]![1]]);
      expect(drive.namesIn(result.folder),
          ['chapters', 'cover.thumb.webp', 'cover.webp', 'index.json', 'pages.json', 'series.json']);
      expect(drive.namesIn(''), ['.nomedia', result.folder, 'library.json']);
      final library = driveJson(drive, 'library.json');
      expect((library['series'] as List).map((row) => (row as Map)['key']), ['mangak:S1']);
      expect(Directory(p.join(temporary.path, 'staging')).listSync(recursive: true).whereType<File>(), isEmpty);
    });

    test('le tavole salgono insieme, e la ricevuta del capitolo per ultima', () async {
      final result = await local(store: store()).download(series, ids: {'1'});
      expect(result.failed, isEmpty);
      expect(drive.mostAtOnce, greaterThan(1));
      final chapter = drive.uploaded.indexOf('chapter.json');
      expect(drive.uploaded.indexOf('0001.webp'), lessThan(chapter));
      expect(drive.uploaded.indexOf('0002.webp'), lessThan(chapter));
    });

    test('le corsie di caricamento sono un parametro: 8 di base, di più sul server', () async {
      Future<int> mostWith(int? uploads) async {
        final fake = FakeDrive();
        final drive = uploads == null
            ? DriveStore(remote: fake, folderId: FakeDrive.root, staging: p.join(temporary.path, 'lanes'))
            : DriveStore(
                remote: fake, folderId: FakeDrive.root, staging: p.join(temporary.path, 'lanes'), uploads: uploads);
        final work = await drive.workspace('S/chapters/1');
        final names = [for (var i = 0; i < 40; i++) '$i.webp'];
        for (final name in names) {
          File(p.join(work.path, name)).writeAsBytesSync([1]);
          // Con i 5 ms del finto Drive, a suite carica le 32 corsie non
          // facevano in tempo a partire tutte prima che finisse la prima.
          fake.slow[name] = const Duration(milliseconds: 300);
        }
        await drive.commitChapter('S/chapters/1', work, names);
        return fake.mostAtOnce;
      }

      expect(await mostWith(null), 8);
      expect(await mostWith(32), 32);
    });

    test('il capitolo seguente scende mentre il precedente sale', () async {
      http.imageDelay = const Duration(milliseconds: 20);
      final timeline = <String>[];
      drive.onUpload = (name) => timeline.add('su $name');
      http.onImage = (url) => timeline.add('giù $url');
      final result = await local(store: store()).download(series);
      expect(result.failed, isEmpty);
      // c.webp è del capitolo 2: parte prima che il capitolo 1 abbia
      // consegnato la sua ricevuta.
      expect(timeline.indexOf('giù ${http.urls[2]!.single}'), lessThan(timeline.indexOf('su chapter.json')));
    });

    test('gli indici di un capitolo non fermano il caricamento del seguente', () async {
      drive.slow['index.json'] = const Duration(milliseconds: 150);
      final timeline = <String>[];
      drive.onUpload = (name) => timeline.add('su $name');
      final events = <String>[];
      final result = await Archiver(
        provider: provider,
        http: http,
        store: store(),
        scratch: Directory(p.join(temporary.path, 'scratch')),
        images: images,
        delay: Duration.zero,
        onEvent: (event) {
          if (event is ChapterFinished) events.add('fine ${event.index}');
          timeline.add('evento ${event.runtimeType}');
        },
      ).download(series);
      expect(result.failed, isEmpty);
      // La ricevuta del capitolo 2 sale prima che il giro degli indici del 1
      // abbia finito, e il capitolo 1 è dato per finito solo dopo i suoi.
      final firstIndex = timeline.indexOf('su index.json');
      final secondReceipt = timeline.lastIndexOf('su chapter.json');
      expect(secondReceipt, lessThan(firstIndex));
      expect(timeline.indexOf('evento ChapterFinished'), greaterThan(firstIndex));
      expect(events, ['fine 1', 'fine 2']);
    });

    test('la rete che cade durante gli indici ferma comunque il giro', () async {
      drive.failUpload = 'index.json';
      await expectLater(local(store: store()).download(series), throwsA(isA<DriveOffline>()));
    });

    test('un capitolo già su Drive non si riscarica, e non si ricarica', () async {
      await local(store: store()).download(series);
      final requests = http.imageRequests.length;
      final uploads = drive.uploads;
      final again = await local(store: store()).download(series);
      expect((again.pagesDownloaded, again.pagesSkipped), (0, 3));
      expect(http.imageRequests.length, requests);
      // Solo series.json, gli indici e library.json: le tavole no.
      expect(drive.uploads - uploads, lessThanOrEqualTo(4));
    });

    test('un caricamento fallito lascia le tavole sul telefono, da riprendere', () async {
      drive.failUpload = '0002.webp';
      await expectLater(local(store: store()).download(series, ids: {'1'}), throwsA(isA<DriveOffline>()));
      final staged = Directory(p.join(temporary.path, 'staging')).listSync(recursive: true).whereType<File>()
          .map((f) => p.basename(f.path)).toSet();
      expect(staged, containsAll(['0001.webp', '0002.webp', 'chapter.json']));
      drive.failUpload = null;
      final requests = http.imageRequests.length;
      final result = await local(store: store()).download(series, ids: {'1'});
      expect(result.completed, 1);
      expect(http.imageRequests.length, requests);
    });

    test('le serie del server restano, i suoi capitoli entrano negli indici', () async {
      // Il server ha già la serie: un'altra riga in libreria, la cartella con
      // il suo nome e il capitolo 1 caricato da lui dopo l'ultimo indice.
      final other = {'key': 'mangak:ALTRO', 'path': 'Altro [mangak-ALTRO]', 'title': 'Altro',
          'archivedChapterCount': 5, 'pageCount': 50, 'bytes': 1000};
      final mine = {'key': 'mangak:S1', 'path': 'Serie del server [mangak-S1]', 'title': 'Serie del server'};
      drive.place('library.json', utf8.encode(jsonEncode({'format': 'malf', 'formatVersion': 1, 'series': [other, mine]})));
      const folder = 'Serie del server [mangak-S1]';
      final page1 = http.images[http.urls[1]![0]]!;
      final page2 = http.images[http.urls[1]![1]]!;
      drive.place('$folder/chapters/0001 - Chapter 1 [C1]/0001.webp', page1);
      drive.place('$folder/chapters/0001 - Chapter 1 [C1]/0002.webp', page2);
      drive.place('$folder/chapters/0001 - Chapter 1 [C1]/chapter.json', utf8.encode(jsonEncode({
        'id': 'C1', 'complete': true, 'completedAt': '2026-09-01T04:00:00+00:00',
        'pages': [
          for (final (i, url) in http.urls[1]!.indexed)
            {'file': '000${i + 1}.webp', 'source': url, 'size': [page1, page2][i].length,
             'sha256': sha256.convert([page1, page2][i]).toString(), 'width': 80, 'height': 120},
        ],
      })));
      final result = await local(store: store()).download(series, start: '2');
      expect(result.folder, folder);
      expect(drive.namesIn('$folder/chapters'), ['0001 - Chapter 1 [C1]', '0002 - Chapter 2 [C2]']);
      final index = driveJson(drive, '$folder/index.json');
      expect((index['chapters'] as List).map((c) => (c as Map)['complete']), [true, true]);
      final library = driveJson(drive, 'library.json');
      expect((library['series'] as List).map((row) => (row as Map)['key']), ['mangak:ALTRO', 'mangak:S1']);
      expect(((library['series'] as List).first as Map)['pageCount'], 50);
      expect(library['seriesCount'], 2);
      // Nessun doppione: ogni cartella e ogni file una volta sola.
      final names = drive.items.values.map((item) => '${item.parents.first}/${item.name}').toList();
      expect(names.toSet().length, names.length);
    });

    test('un indice rimasto a metà si ripara: vale il chapter.json, non la voce vecchia', () async {
      final first = await local(store: store()).download(series);
      final folder = first.folder;
      // Com'era Disfarming: il capitolo 1 indicizzato mentre saliva, il 2
      // senza tavole in pages.json. Su Drive tutt'e due sono completi.
      final index = driveJson(drive, '$folder/index.json');
      final chapters = (index['chapters'] as List).cast<Map<String, Object?>>();
      chapters[0]
        ..['complete'] = false
        ..['pageCount'] = 0
        ..['bytes'] = 0;
      chapters[1]['pageCount'] = 0;
      drive.place('$folder/index.json', utf8.encode(jsonEncode(index)));
      final pages = driveJson(drive, '$folder/pages.json');
      (pages['pages'] as Map).clear();
      drive.place('$folder/pages.json', utf8.encode(jsonEncode(pages)));

      final again = await local(store: store()).download(series);
      expect(again.pagesDownloaded, 0);
      expect(again.failed, isEmpty);
      final fixed = driveJson(drive, '$folder/index.json');
      expect((fixed['chapters'] as List).map((c) => ((c as Map)['complete'], c['pageCount'])), [(true, 2), (true, 1)]);
      expect(((driveJson(drive, '$folder/pages.json')['pages'] as Map)['C1'] as List), hasLength(2));
    });

    test('una scheda su Drive: una riga di library.json, quelle degli altri restano', () async {
      final other = {'key': 'mangak:ALTRO', 'path': 'Altro [mangak-ALTRO]', 'title': 'Altro'};
      drive.place('library.json', utf8.encode(jsonEncode({'format': 'malf', 'formatVersion': 1, 'series': [other]})));
      final result = await local(store: store()).download(series, ids: {});
      expect(result.failed, isEmpty);
      expect(drive.namesIn(result.folder),
          ['cover.thumb.webp', 'cover.webp', 'index.json', 'pages.json', 'series.json']);
      final index = driveJson(drive, '${result.folder}/index.json');
      expect((index['chapterCount'], index['archivedChapterCount']), (2, 0));
      final library = driveJson(drive, 'library.json');
      final rows = (library['series'] as List).cast<Map>();
      expect(rows.map((row) => row['key']), ['mangak:ALTRO', 'mangak:S1']);
      expect((rows.last['source'], rows.last['chapterCount']), ('https://mangak.io/test-series', 2));
      expect(Directory(p.join(temporary.path, 'staging')).listSync(recursive: true).whereType<File>(), isEmpty);
      // Poi i capitoli: la scheda diventa una serie scaricata, nella stessa cartella.
      final chapters = await local(store: store()).download(series, ids: {'1'});
      expect(chapters.folder, result.folder);
      final again = await local(store: store()).download(series, ids: {});
      expect(again.pagesDownloaded, 0);
      final fixed = driveJson(drive, '${result.folder}/index.json');
      expect((fixed['chapters'] as List).map((c) => (c as Map)['complete']), [true, false]);
    });

    test('una scheda manuale su Drive: una riga di library.json, le altre restano', () async {
      final other = {'key': 'mangak:ALTRO', 'path': 'Altro [mangak-ALTRO]', 'title': 'Altro'};
      drive.place('library.json', utf8.encode(jsonEncode({'format': 'malf', 'formatVersion': 1, 'series': [other]})));
      final mirror = LocalStore(libraryPath());
      final made = await writeManualSeries(store(mirror: mirror),
          title: 'Manuale', link: 'https://example.org/m', cover: png(10, 10),
          scratch: Directory(p.join(temporary.path, 'scratch')));
      expect(drive.namesIn(made.folder), ['cover.png', 'index.json', 'pages.json', 'series.json']);
      final rows = (driveJson(drive, 'library.json')['series'] as List).cast<Map>();
      expect(rows.map((row) => row['key']), ['mangak:ALTRO', made.key]);
      expect((rows.last['provider'], rows.last['source'], rows.last['chapterCount']), ('manual', 'https://example.org/m', 0));
      expect(drive.namesIn(''), ['.nomedia', made.folder, 'library.json']);
      expect(File(p.join(libraryPath(), 'reading', 'downloads.json')).existsSync(), isTrue);
    });

    test('Drive e telefono: il capitolo resta anche in una cartella locale', () async {
      final mirror = LocalStore(libraryPath());
      final result = await local(store: store(mirror: mirror)).download(series, ids: {'1'});
      final chapter = p.join(libraryPath(), result.folder, 'chapters', '0001 - Chapter 1 [C1]');
      expect(Directory(chapter).listSync().map((e) => p.basename(e.path)).toSet(),
          {'0001.webp', '0002.webp', 'chapter.json'});
      expect(drive.namesIn('${result.folder}/chapters/0001 - Chapter 1 [C1]'), ['0001.webp', '0002.webp', 'chapter.json']);
      expect(File(p.join(libraryPath(), result.folder, 'index.json')).existsSync(), isTrue);
      expect(File(p.join(libraryPath(), 'reading', 'downloads.json')).existsSync(), isTrue);
    });

    // La cartella scelta su una scheda SD: `rename` dallo spazio dell'app non ci arriva.
    Future<void> otherVolume(File from, String to) async =>
        throw FileSystemException('rename', from.path, const OSError('Cross-device link', 18));
    DriveStore acrossVolumes() => DriveStore(
          remote: drive,
          folderId: FakeDrive.root,
          staging: p.join(temporary.path, 'staging'),
          mirror: LocalStore(libraryPath()),
          rename: otherVolume,
        );

    test('Drive e telefono su due volumi: il capitolo si copia, intero', () async {
      final result = await local(store: acrossVolumes()).download(series, ids: {'1'});
      expect(result.failed, isEmpty);
      final chapter = p.join(libraryPath(), result.folder, 'chapters', '0001 - Chapter 1 [C1]');
      expect(Directory(chapter).listSync().map((e) => p.basename(e.path)).toSet(),
          {'0001.webp', '0002.webp', 'chapter.json'});
      expect(File(p.join(chapter, '0002.webp')).readAsBytesSync(), http.images[http.urls[1]![1]]);
      expect(Directory(p.join(temporary.path, 'staging')).listSync(recursive: true).whereType<File>(), isEmpty);
    });

    test('Drive e telefono su due volumi: se la copia fallisce l’originale resta', () async {
      final target = acrossVolumes();
      final work = await target.workspace('S/chapters/1');
      final page = File(p.join(work.path, '0001.webp'))..writeAsBytesSync([1, 2, 3]);
      File(p.join(work.path, 'chapter.json')).writeAsStringSync('{}');
      // Una cartella al posto della tavola: la copia non può prendere il nome.
      final obstacle = Directory(p.join(libraryPath(), 'S', 'chapters', '1.part', '0001.webp'))
        ..createSync(recursive: true);
      await expectLater(
        target.commitChapter('S/chapters/1', work, ['0001.webp', 'chapter.json']),
        throwsA(isA<FileSystemException>()),
      );
      expect(page.readAsBytesSync(), [1, 2, 3]);
      expect(obstacle.parent.listSync().map((e) => p.basename(e.path)), ['0001.webp']);
      expect(Directory(p.join(libraryPath(), 'S', 'chapters', '1')).existsSync(), isFalse);

      obstacle.deleteSync();
      await target.commitChapter('S/chapters/1', work, ['0001.webp', 'chapter.json']);
      expect(File(p.join(libraryPath(), 'S', 'chapters', '1', '0001.webp')).readAsBytesSync(), [1, 2, 3]);
      expect(work.existsSync(), isFalse);
    });

    test('togliere una serie la manda nel cestino e lascia le righe degli altri', () async {
      final other = {'key': 'mangak:ALTRO', 'path': 'Altro [mangak-ALTRO]', 'title': 'Altro'};
      drive.place('library.json', utf8.encode(jsonEncode({'format': 'malf', 'formatVersion': 1, 'series': [other]})));
      final mirror = LocalStore(libraryPath());
      final result = await local(store: store(mirror: mirror)).download(series, ids: {'1'});
      await store(mirror: mirror).removeSeries(result.folder, 'mangak:S1');
      expect(drive.namesIn(''), ['.nomedia', 'library.json']);
      final library = driveJson(drive, 'library.json');
      expect((library['series'] as List).map((row) => (row as Map)['key']), ['mangak:ALTRO']);
      expect(library['seriesCount'], 1);
      expect(Directory(p.join(libraryPath(), result.folder)).existsSync(), isFalse);
      final downloads = readJson(File(p.join(libraryPath(), 'reading', 'downloads.json')));
      expect(downloads['series'], isEmpty);
      // Una seconda volta non c'è più niente da togliere, e non è un errore.
      await store().removeSeries(result.folder, 'mangak:S1');
    });

    // MangaK, dicembre 2026: la via principale delle tavole cade, la riserva
    // dà 3 tavole su 13 e il capitolo finiva su Drive come intero.
    List<String> thirteen(String host) => [for (var i = 1; i <= 13; i++) 'https://rx.qvzre.org/$host/$i.webp'];

    test('le tavole da una riserva non diventano un capitolo, e quello su Drive resta', () async {
      http.addChapter(3, 'Chapter 3', 'C3', thirteen('j81vxA6Y'));
      series = await provider.fetchSeries('https://mangak.io/test-series', http);
      final first = await local(store: store()).download(series, ids: {'3'});
      final chapter = '${first.folder}/chapters/0003 - Chapter 3 [C3]';
      final before = drive.read('$chapter/chapter.json');
      final requests = http.imageRequests.length;
      final reserved = Archiver(
        provider: _Reserve(provider, keep: 3),
        http: http,
        store: store(),
        scratch: Directory(p.join(temporary.path, 'scratch')),
        images: images,
        delay: Duration.zero,
      );
      final again = await reserved.download(series, ids: {'3'});
      expect(again.failed.single.changed, isTrue);
      expect(again.failed.single.error, contains('riserva'));
      expect(http.imageRequests.length, requests);
      expect(drive.read('$chapter/chapter.json'), before);
      // Neanche un capitolo nuovo nasce da una riserva.
      final fresh = await local(store: store()).download(series, ids: {'1'});
      final none = await reserved.download(series, ids: {'2'});
      expect(none.failed.single.changed, isTrue);
      expect(drive.namesIn('${fresh.folder}/chapters'), ['0001 - Chapter 1 [C1]', '0003 - Chapter 3 [C3]']);
    });

    test('un capitolo su Drive con meno tavole di quelle che il sito elenca adesso si riscarica', () async {
      // Le 3 tavole dell'anteprima stavano su un altro indirizzo (l'API /images).
      http.addChapter(3, 'Chapter 3', 'C3', thirteen('preview').take(3).toList());
      series = await provider.fetchSeries('https://mangak.io/test-series', http);
      final first = await local(store: store()).download(series, ids: {'3'});
      final chapter = '${first.folder}/chapters/0003 - Chapter 3 [C3]';
      expect((driveJson(drive, '$chapter/chapter.json')['pages'] as List), hasLength(3));
      http.urls[3] = thirteen('j81vxA6Y');
      for (final url in http.urls[3]!) {
        http.images[url] = webp(80, 120, url);
      }
      final again = await local(store: store()).download(series, ids: {'3'});
      expect(again.failed, isEmpty);
      expect((again.pagesDownloaded, again.pagesSkipped), (13, 0));
      final manifest = driveJson(drive, '$chapter/chapter.json');
      expect(manifest['complete'], isTrue);
      expect([for (final page in manifest['pages'] as List) (page as Map)['source']], http.urls[3]);
      expect(drive.namesIn(chapter), hasLength(14));
    });
  });
}

/// [inner] con le tavole che arrivano da una riserva, ridotte a [keep].
class _Reserve extends MangaK {
  _Reserve(this.inner, {required this.keep});

  final MangaK inner;
  final int keep;

  @override
  Future<ChapterContent> fetchPages(Chapter chapter, ProviderHttp http) async {
    final content = await inner.fetchPages(chapter, http);
    return ChapterContent(content.pages.take(keep).toList(), content.metadata, reserve: 2);
  }
}
