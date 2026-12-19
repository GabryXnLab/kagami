// B5: la pressione lunga su una serie, nella home e in una raccolta, apre
// l'anteprima rapida; un tocco fuori la chiude, e le azioni scrivono negli
// stessi provider della scheda (stato e voto in `readingProvider`).
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kagami/l10n/app_localizations.dart';
import 'package:kagami/src/data/db/database.dart';
import 'package:kagami/src/data/library.dart';
import 'package:kagami/src/data/library_repository.dart';
import 'package:kagami/src/format/malf.dart';
import 'package:kagami/src/format/reading.dart';
import 'package:kagami/src/providers.dart';
import 'package:kagami/src/ui/home_screen.dart';
import 'package:kagami/src/ui/library_screen.dart';
import 'package:kagami/src/ui/theme.dart';

const _key = 'prova:s1';

final _entry = SeriesEntry(
  key: _key,
  path: 'Prova',
  title: 'Una serie di prova',
  provider: 'prova',
  releaseStatus: ReleaseStatus.ongoing,
  chapterCount: 12,
  archivedChapterCount: 12,
  pageCount: 1,
  bytes: 1,
  signature: 'x',
  archivedAt: DateTime.utc(2026, 12, 1),
  latestChapterNumber: '12',
);

void main() {
  late KagamiDatabase db;
  late ProviderContainer container;

  setUp(() async {
    db = KagamiDatabase.forTesting(NativeDatabase.memory());
    final shelf = LibraryRepository(Directory.systemTemp.path);
    container = ProviderContainer(overrides: [
      databaseProvider.overrideWithValue(db),
      libraryProvider.overrideWithValue(Library([shelf])),
      seriesEntryProvider(_key).overrideWithValue(_entry),
      seriesHoldersProvider(_key).overrideWithValue([shelf]),
      seriesChaptersProvider(_key).overrideWith((ref) async => null),
      shownSignalsProvider.overrideWith(
        (ref) => [ref.watch(seriesSignalsProvider(_key))!],
      ),
    ]);
    await container.read(readingProvider.future);
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  Future<void> pump(WidgetTester tester, Widget home) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('it'),
        theme: kagamiTheme(Brightness.dark),
        home: home,
      ),
    ));
    await tester.pump();
  }

  SeriesState state() => container.read(readingProvider).value!.of(_key);

  final opened = find.text('Apri la scheda');

  testWidgets('in una raccolta: si apre, cambia lo stato, si chiude toccando fuori', (tester) async {
    await pump(
      tester,
      Scaffold(
        body: Consumer(
          builder: (context, ref, _) =>
              SeriesGrid(series: [ref.watch(seriesSignalsProvider(_key))!]),
        ),
      ),
    );
    await tester.longPress(find.text('Una serie di prova'));
    await tester.pumpAndSettle();
    expect(opened, findsOneWidget);
    expect(find.text('Ultimo uscito: cap. 12'), findsOneWidget);

    await tester.tap(find.text('Da leggere'));
    await tester.pumpAndSettle();
    expect(state().status, ShelfStatus.planned);

    await tester.tapAt(const Offset(6, 6));
    await tester.pumpAndSettle();
    expect(opened, findsNothing);
  });

  testWidgets('in una raccolta: il voto passa dal foglio della scheda', (tester) async {
    await container.read(readingProvider.notifier).setRating(_key, 6);
    await pump(
      tester,
      Scaffold(
        body: Consumer(
          builder: (context, ref, _) =>
              SeriesGrid(series: [ref.watch(seriesSignalsProvider(_key))!]),
        ),
      ),
    );
    await tester.longPress(find.text('Una serie di prova'));
    await tester.pumpAndSettle();
    expect(find.text('6/10'), findsWidgets);

    // Il secondo «6/10» è il pulsante del voto, il primo il dettaglio.
    await tester.tap(find.text('6/10').last);
    await tester.pumpAndSettle();
    expect(find.text('Che voto le dai?'), findsOneWidget);
    await tester.tap(find.text('Togli'));
    await tester.pumpAndSettle();
    expect(state().rating, isNull);
    expect(opened, findsOneWidget);
  });

  testWidgets('nella libreria con la selezione la pressione lunga resta la selezione', (tester) async {
    await pump(
      tester,
      Scaffold(
        body: Consumer(
          builder: (context, ref, _) => SeriesGrid(
            series: [ref.watch(seriesSignalsProvider(_key))!],
            selectable: true,
          ),
        ),
      ),
    );
    await tester.longPress(find.text('Una serie di prova'));
    await tester.pumpAndSettle();
    expect(opened, findsNothing);
    expect(container.read(selectionProvider), {_key});
  });

  testWidgets('nella home: si apre con la pressione lunga e si chiude toccando fuori', (tester) async {
    await pump(tester, const HomeScreen());
    await tester.pumpAndSettle();
    final cover = find.text('Una serie di prova').first;
    await tester.ensureVisible(cover);
    await tester.longPress(cover);
    await tester.pumpAndSettle();
    expect(opened, findsOneWidget);

    await tester.tapAt(const Offset(6, 6));
    await tester.pumpAndSettle();
    expect(opened, findsNothing);
  });
}
