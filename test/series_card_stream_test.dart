// S8: una serie salvata solo come scheda, da un sito che Kagami sa leggere,
// mostra i capitoli del sito come «Non scaricato» e li apre in streaming,
// dall'elenco e dal riquadro in cima, che non offre più solo «scarica».
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kagami/l10n/app_localizations.dart';
import 'package:kagami/src/data/db/database.dart';
import 'package:kagami/src/data/library.dart';
import 'package:kagami/src/data/library_location.dart' show AppDirectories;
import 'package:kagami/src/data/library_repository.dart';
import 'package:kagami/src/data/site_stream.dart';
import 'package:kagami/src/format/malf.dart';
import 'package:kagami/src/providers.dart';
import 'package:kagami/src/ui/reader_screen.dart';
import 'package:kagami/src/ui/series_screen.dart';
import 'package:kagami/src/ui/theme.dart';
import 'package:kagami_archive/declarative.dart';
import 'package:kagami_archive/providers.dart' as site;

const _key = 'mangak:Z8akwoDd';

final _entry = SeriesEntry(
  key: _key,
  path: 'Infinite Mage',
  title: 'Infinite Mage',
  provider: 'mangak',
  releaseStatus: ReleaseStatus.ongoing,
  chapterCount: 3,
  archivedChapterCount: 0,
  pageCount: 0,
  bytes: 0,
  signature: 'x',
  archivedAt: DateTime.utc(2026, 12, 1),
  source: 'https://mangak.io/titles/Z8akwoDd-infinite-mage',
);

ChapterEntry _row(String id, int order) => ChapterEntry(
      id: id,
      order: order,
      archived: false,
      complete: false,
      pageCount: 0,
      bytes: 0,
      number: '${order + 1}',
    );

void main() {
  late KagamiDatabase db;
  late ProviderContainer container;
  late Directory root;

  setUp(() async {
    site.installCatalogProviders([
      DeclarativeProvider.parse(File('catalog/sites/mangak.json').readAsStringSync()),
    ]);
    root = await Directory.systemTemp.createTemp('series-card-stream');
    SiteChapterStore.instance = SiteChapterStore(root);
    db = KagamiDatabase.forTesting(NativeDatabase.memory());
    final shelf = LibraryRepository(root.path);
    final index = SeriesIndex(
      key: _key,
      title: 'Infinite Mage',
      releaseStatus: ReleaseStatus.ongoing,
      signature: 'x',
      chapters: [_row('a', 0), _row('b', 1), _row('c', 2)],
    );
    container = ProviderContainer(overrides: [
      databaseProvider.overrideWithValue(db),
      appDirectoriesProvider.overrideWithValue(
        AppDirectories(support: '${root.path}/support', cache: '${root.path}/cache'),
      ),
      libraryProvider.overrideWithValue(Library([shelf])),
      seriesEntryProvider(_key).overrideWithValue(_entry),
      seriesHoldersProvider(_key).overrideWithValue([shelf]),
      seriesChaptersProvider(_key).overrideWith(
        (ref) async => SeriesChapters(index: index, servedBy: const {}),
      ),
    ]);
    await container.read(readingProvider.future);
    // Con un voto la scheda non apre l'invito a votare sopra l'elenco.
    await container.read(readingProvider.notifier).setRating(_key, 6);
  });

  tearDown(() async {
    await db.close();
    SiteChapterStore.instance = null;
    site.installCatalogProviders(const []);
    await root.delete(recursive: true);
  });

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 6000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('it'),
        theme: kagamiTheme(Brightness.dark),
        home: const SeriesScreen(seriesKey: _key),
      ),
    ));
    await tester.pump();
    await tester.pump();
  }

  /// Il contenitore si chiude dentro il test: la coda dell'archiviatore che la
  /// scheda ascolta ha un timer, e alla fine del test non ne deve restare.
  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    container.dispose();
  }

  ReaderScreen reader(WidgetTester tester) => tester.widget<ReaderScreen>(find.byType(ReaderScreen, skipOffstage: false));

  testWidgets('i capitoli del sito sono elencati e il tocco li apre in streaming', (tester) async {
    await pump(tester);
    expect(find.text('Non scaricato'), findsNWidgets(3));

    await tester.tap(find.text('Capitolo 2'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(reader(tester).chapterId, 'b');
    expect(reader(tester).stream?.seriesKey, _key);
    await close(tester);
  });

  testWidgets('il riquadro in cima legge dal sito il primo da leggere, e scaricare resta', (tester) async {
    await container.read(readingProvider.notifier).setChapterRead(_key, 'a', true);
    await pump(tester);
    expect(find.textContaining('Leggili da lì'), findsOneWidget);
    expect(find.text('Inizia a scaricare'), findsOneWidget);

    await tester.tap(find.text('Leggi dal sito'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(reader(tester).chapterId, 'b');
    expect(reader(tester).stream, isNotNull);
    await close(tester);
  });
}
