/// Il backup è ciò che fa sopravvivere i dati personali a una
/// reinstallazione: se sbaglia, non se ne accorge nessuno finché non è tardi.
library;

import 'dart:typed_data';

import 'package:drift/drift.dart'
    show ApplyInterceptor, QueryExecutor, QueryInterceptor, Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kagami/src/data/backup.dart';
import 'package:kagami/src/data/db/database.dart';
import 'package:kagami/src/data/reader_settings.dart';
import 'package:kagami/src/data/user_repository.dart';
import 'package:kagami/src/format/reading.dart';

void main() {
  late KagamiDatabase source;
  late UserRepository repository;

  setUp(() async {
    source = KagamiDatabase.forTesting(NativeDatabase.memory());
    repository = UserRepository(source);
    await repository.saveSeriesState(
      'mangak:S1',
      SeriesState(
        status: ShelfStatus.reading,
        rating: 8,
        favorite: true,
        notes: 'da finire',
        updatedAt: DateTime.utc(2026, 5, 1),
      ),
    );
    await repository.markChapters(
      'mangak:S1',
      ['C1', 'C2'],
      true,
      at: DateTime.utc(2026, 5, 2),
    );
    await repository.saveProgress(
      'mangak:S1',
      ReadingProgress(
        chapterId: 'C3',
        page: 7,
        pageCount: 30,
        offset: 0.25,
        updatedAt: DateTime.utc(2026, 5, 3),
      ),
    );
    await repository.replaceCollections([
      Collection(id: 'c1', name: 'Serali', seriesKeys: const ['mangak:S1']),
    ]);
    await repository.addBookmark(
      seriesKey: 'mangak:S1',
      chapterId: 'C2',
      page: 3,
    );
  });

  tearDown(() => source.close());

  test('un backup ricostruisce i dati su un dispositivo vuoto', () async {
    final bytes = await BackupService(source).export();

    final target = KagamiDatabase.forTesting(NativeDatabase.memory());
    final restored = UserRepository(target);
    final summary = await BackupService(target).inspect(bytes);
    expect(summary!.series, 1);
    expect(summary.chapters, 2);
    expect(summary.collections, 1);

    expect(await BackupService(target).import(bytes, ImportMode.merge), isTrue);
    final state = (await restored.loadStates())['mangak:S1']!;
    expect(state.status, ShelfStatus.reading);
    expect(state.rating, 8);
    expect(state.favorite, isTrue);
    expect(state.notes, 'da finire');
    expect(state.readChapters, {'C1', 'C2'});
    expect(state.progress!.page, 7);
    expect(state.progress!.offset, closeTo(0.25, 0.001));
    expect((await restored.loadCollections()).single.name, 'Serali');
    expect((await restored.bookmarks('mangak:S1')).single.page, 3);
    await target.close();
  });

  test('fondere unisce i capitoli letti dei due dispositivi', () async {
    final bytes = await BackupService(source).export();

    final target = KagamiDatabase.forTesting(NativeDatabase.memory());
    final other = UserRepository(target);
    await other.markChapters(
      'mangak:S1',
      ['C9'],
      true,
      at: DateTime.utc(2026, 4, 1),
    );
    await other.saveSeriesState(
      'mangak:S1',
      SeriesState(status: ShelfStatus.paused, updatedAt: DateTime.utc(2026, 6, 1)),
    );

    await BackupService(target).import(bytes, ImportMode.merge);
    final state = (await other.loadStates())['mangak:S1']!;
    // I capitoli si sommano sempre; sul resto vince il record più recente,
    // che qui è quello già presente sul dispositivo.
    expect(state.readChapters, {'C1', 'C2', 'C9'});
    expect(state.status, ShelfStatus.paused);
    await target.close();
  });

  test('«arrivato a» va e torna dal backup, e un backup vecchio resta leggibile',
      () async {
    await repository.saveSeriesState(
      'manual:abc',
      SeriesState(
        status: ShelfStatus.reading,
        reachedChapter: '52',
        updatedAt: DateTime.utc(2026, 5, 4),
      ),
    );
    final bytes = await BackupService(source).export();

    final target = KagamiDatabase.forTesting(NativeDatabase.memory());
    final other = UserRepository(target);
    await BackupService(target).import(bytes, ImportMode.merge);
    final states = await other.loadStates();
    expect(states['manual:abc']!.reachedChapter, '52');
    expect(states['mangak:S1']!.reachedChapter, isNull);
    await target.close();
  });

  test('fondendo, «arrivato a» segue il record più recente', () async {
    await repository.saveSeriesState(
      'manual:abc',
      SeriesState(reachedChapter: '10', updatedAt: DateTime.utc(2026, 5, 4)),
    );
    final bytes = await BackupService(source).export();

    final target = KagamiDatabase.forTesting(NativeDatabase.memory());
    final other = UserRepository(target);
    await other.saveSeriesState(
      'manual:abc',
      SeriesState(reachedChapter: '20', updatedAt: DateTime.utc(2026, 6, 1)),
    );
    await BackupService(target).import(bytes, ImportMode.merge);
    expect((await other.loadStates())['manual:abc']!.reachedChapter, '20');
    await target.close();
  });

  test('sostituire lascia solo quello che c\'era nel file', () async {
    final bytes = await BackupService(source).export();

    final target = KagamiDatabase.forTesting(NativeDatabase.memory());
    final other = UserRepository(target);
    await other.markChapters('mangak:S9', ['X1'], true);
    await BackupService(target).import(bytes, ImportMode.replace);
    final states = await other.loadStates();
    expect(states.keys, ['mangak:S1']);
    await target.close();
  });

  test('fondere due volte la stessa copia non raddoppia sessioni e segnalibri',
      () async {
    await repository.logSession(
      seriesKey: 'mangak:S1',
      chapterId: 'C2',
      startedAt: DateTime.utc(2026, 5, 2, 20),
      endedAt: DateTime.utc(2026, 5, 2, 20, 30),
      pagesRead: 12,
    );
    // È ciò che fa ogni sincronizzazione: fondere la copia in rete, che ha
    // le stesse righe del telefono, e rimandare su il risultato.
    for (var round = 0; round < 3; round++) {
      final remote = await BackupService(source).export();
      await BackupService(source).import(remote, ImportMode.merge);
    }
    expect(await source.select(source.readingSessions).get(), hasLength(1));
    expect(await source.select(source.bookmarks).get(), hasLength(1));
  });

  test('fondendo, un\'impostazione scelta dopo l\'ultimo invio non torna '
      'indietro', () async {
    // La copia in rete: la cartella di Drive scollegata tempo fa.
    await repository.writeSetting('drive.folder', '',
        at: DateTime.utc(2026, 5, 1));
    await repository.writeSetting('reader.theme', 'scuro',
        at: DateTime.utc(2026, 5, 1));
    final remote = await BackupService(source).export();

    // Il telefono: la cartella appena scelta, il tema fermo a prima.
    final target = KagamiDatabase.forTesting(NativeDatabase.memory());
    final phone = UserRepository(target);
    await phone.writeSetting('drive.folder', '{"id":"F","name":"Manga"}');
    await phone.writeSetting('reader.theme', 'chiaro',
        at: DateTime.utc(2026, 4, 1));

    await BackupService(target).import(remote, ImportMode.merge);
    expect(await phone.readSetting('drive.folder'), '{"id":"F","name":"Manga"}');
    expect(await phone.readSetting('reader.theme'), 'scuro');
    await target.close();
  });

  test('un\'impostazione senza data, da un backup di prima, cede a una datata',
      () async {
    final target = KagamiDatabase.forTesting(NativeDatabase.memory());
    final phone = UserRepository(target);
    await phone.writeSetting('drive.folder', '{"id":"F","name":"Manga"}');
    await source.into(source.appSettings).insert(
          AppSettingsCompanion.insert(key: 'drive.folder', value: ''),
        );
    final old = await BackupService(source).export();

    await BackupService(target).import(old, ImportMode.merge);
    expect(await phone.readSetting('drive.folder'), '{"id":"F","name":"Manga"}');
    await BackupService(target).import(old, ImportMode.replace);
    expect(await phone.readSetting('drive.folder'), '');
    await target.close();
  });

  test('un file che non è un backup di Kagami non tocca niente', () async {
    final target = KagamiDatabase.forTesting(NativeDatabase.memory());
    final service = BackupService(target);
    expect(await service.inspect(Uint8List.fromList([1, 2, 3])), isNull);
    expect(
      await service.import(Uint8List.fromList([1, 2, 3]), ImportMode.replace),
      isFalse,
    );
    await target.close();
  });

  group('fusione: ciò che qui è più nuovo o più completo resta', () {
    late KagamiDatabase other;
    late UserRepository there;

    setUp(() {
      other = KagamiDatabase.forTesting(NativeDatabase.memory());
      there = UserRepository(other);
    });
    tearDown(() => other.close());

    Future<void> mergeFrom(KagamiDatabase from, KagamiDatabase into) async {
      final bytes = await BackupService(from).export();
      expect(await BackupService(into).import(bytes, ImportMode.merge), isTrue);
    }

    Collection shelf(String name, DateTime at) => Collection(
          id: 'c1',
          name: name,
          seriesKeys: const ['mangak:S1'],
          updatedAt: at,
        );

    test('una raccolta più vecchia nel file non sostituisce quella di qui', () async {
      await repository.replaceCollections([shelf('Nuovo nome', DateTime.utc(2026, 6, 2))]);
      await there.replaceCollections([shelf('Vecchio nome', DateTime.utc(2026, 6, 1))]);

      await mergeFrom(other, source);
      expect((await repository.loadCollections()).single.name, 'Nuovo nome');

      // E nell'altro verso la più recente arriva.
      await mergeFrom(source, other);
      expect((await there.loadCollections()).single.name, 'Nuovo nome');
    });

    test('le date di inizio e di fine arrivano su un telefono nuovo', () async {
      await repository.saveSeriesState(
        'mangak:S1',
        SeriesState(status: ShelfStatus.completed, updatedAt: DateTime.utc(2026, 6, 1)),
      );
      final before = (await source.select(source.seriesStates).get()).single;
      expect(before.startedAt, isNotNull);
      expect(before.finishedAt, isNotNull);

      await Future<void>.delayed(const Duration(milliseconds: 5));
      await mergeFrom(source, other);

      final after = (await other.select(other.seriesStates).get()).single;
      expect(after.startedAt, before.startedAt);
      expect(after.finishedAt, before.finishedAt);
    });

    test('una lettura vera non diventa dedotta né torna indietro nel tempo', () async {
      // Di qui: C1 letto davvero il 2 maggio (setUp) e C9 il 9.
      await repository.markChapters('mangak:S1', ['C9'], true, at: DateTime.utc(2026, 5, 9));
      // Di là: C1 dedotto da un'importazione, C9 letto prima.
      await there.markChapters('mangak:S1', ['C1'], true,
          at: DateTime.utc(2026, 5, 20), estimated: true);
      await there.markChapters('mangak:S1', ['C9'], true, at: DateTime.utc(2026, 5, 1));

      await mergeFrom(other, source);

      final rows = {
        for (final row in await source.select(source.chapterReads).get()) row.chapterId: row,
      };
      expect(rows['C1']!.estimated, isFalse);
      expect(rows['C1']!.readAt, DateTime.utc(2026, 5, 2));
      expect(rows['C9']!.readAt, DateTime.utc(2026, 5, 9));

      // La lettura vera sostituisce invece quella dedotta.
      await mergeFrom(source, other);
      final replaced = (await other.select(other.chapterReads).get())
          .firstWhere((row) => row.chapterId == 'C1');
      expect(replaced.estimated, isFalse);
      expect(replaced.readAt, DateTime.utc(2026, 5, 2));
    });

    test('una sessione allungata su un dispositivo arriva anche all\'altro', () async {
      final start = DateTime.utc(2026, 5, 1, 10);
      Future<void> log(UserRepository to, String chapter, int minutes, int pages) =>
          to.logSession(
            seriesKey: 'mangak:S1',
            chapterId: chapter,
            startedAt: start,
            endedAt: start.add(Duration(minutes: minutes)),
            pagesRead: pages,
          );
      await log(repository, 'C3', 40, 90);
      await log(there, 'C1', 10, 20);

      await mergeFrom(source, other);
      var session = (await other.select(other.readingSessions).get()).single;
      expect(session.endedAt, start.add(const Duration(minutes: 40)));
      expect(session.pagesRead, 90);
      expect(session.chapterId, 'C3');

      // La più corta non accorcia.
      final short = KagamiDatabase.forTesting(NativeDatabase.memory());
      addTearDown(short.close);
      await log(UserRepository(short), 'C1', 10, 20);
      await mergeFrom(short, other);
      session = (await other.select(other.readingSessions).get()).single;
      expect(session.pagesRead, 90);
    });

    test('una copia vecchia non annulla le impostazioni di lettura scelte qui', () async {
      final store = ReaderSettingsStore(source);
      Future<ReaderDirection> direction(KagamiDatabase db) async =>
          (await ReaderSettingsStore(db).forSeries('mangak:S1')).direction;

      await store.save('mangak:S1', const ReaderSettings(direction: ReaderDirection.rightToLeft));
      final old = await BackupService(source).export();
      await store.save('mangak:S1', const ReaderSettings(direction: ReaderDirection.leftToRight));

      await BackupService(source).import(old, ImportMode.merge);
      expect(await direction(source), ReaderDirection.leftToRight);

      // La più recente arriva invece all'altro dispositivo, anche sopra una
      // scelta più vecchia fatta là; il ripristino completo prende il file.
      await ReaderSettingsStore(other).save('altra', const ReaderSettings());
      await mergeFrom(source, other);
      expect(await direction(other), ReaderDirection.leftToRight);
      await BackupService(source).import(old, ImportMode.replace);
      expect(await direction(source), ReaderDirection.rightToLeft);
    });

    test('impostazioni senza data: cedono a quelle datate, fra loro vince il file', () async {
      await ReaderSettingsStore(source)
          .save('mangak:S1', const ReaderSettings(direction: ReaderDirection.leftToRight));
      await ReaderSettingsStore(other)
          .save('mangak:S1', const ReaderSettings(direction: ReaderDirection.rightToLeft));
      // Come le righe di prima dello schema 11.
      await other.update(other.readerSettingsRows)
          .write(const ReaderSettingsRowsCompanion(updatedAt: Value(null)));
      Future<String> direction() async => (await ReaderSettingsStore(source).forSeries('mangak:S1')).direction.wireValue;

      await mergeFrom(other, source);
      expect(await direction(), ReaderDirection.leftToRight.wireValue);

      await source.update(source.readerSettingsRows)
          .write(const ReaderSettingsRowsCompanion(updatedAt: Value(null)));
      await mergeFrom(other, source);
      expect(await direction(), ReaderDirection.rightToLeft.wireValue);
    });

    test('importare non rilegge tutta la cronologia per ogni serie', () async {
      for (var i = 0; i < 50; i++) {
        await repository.saveSeriesState(
          'mangak:X$i',
          SeriesState(status: ShelfStatus.reading, updatedAt: DateTime.utc(2026, 5, 1)),
        );
      }
      final bytes = await BackupService(source).export();
      final counter = _Selects('chapter_reads');
      final counted = KagamiDatabase.forTesting(
        NativeDatabase.memory().interceptWith(counter),
      );
      addTearDown(counted.close);

      await BackupService(counted).import(bytes, ImportMode.merge);

      expect(counter.count, lessThanOrEqualTo(1));
    });
  });
}

/// Quante volte si legge una tabella.
class _Selects extends QueryInterceptor {
  _Selects(this.table);

  final String table;
  int count = 0;

  @override
  Future<List<Map<String, Object?>>> runSelect(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) {
    if (statement.contains(table)) count++;
    return super.runSelect(executor, statement, args);
  }
}
