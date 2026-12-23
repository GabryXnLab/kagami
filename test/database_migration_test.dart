/// Un database di prima si apre senza perdere niente.
library;

import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kagami/src/data/db/database.dart';
import 'package:kagami/src/data/reader_settings.dart';
import 'package:path/path.dart' as p;

void main() {
  test('dallo schema 10 le impostazioni di lettura restano, senza data', () async {
    final temp = await Directory.systemTemp.createTemp('kagami-schema-');
    addTearDown(() => temp.delete(recursive: true));
    final file = File(p.join(temp.path, 'kagami.sqlite'));

    // Lo schema 10 è quello di adesso senza la colonna nuova.
    final before = KagamiDatabase.forTesting(NativeDatabase(file));
    await ReaderSettingsStore(before).save(
      'mangak:S1',
      const ReaderSettings(
        direction: ReaderDirection.leftToRight,
        brightness: 0.5,
        doublePage: true,
        autoScroll: 3,
      ),
    );
    await before.customStatement('ALTER TABLE reader_settings_rows DROP COLUMN updated_at');
    await before.customStatement('PRAGMA user_version = 10');
    await before.close();

    final after = KagamiDatabase.forTesting(NativeDatabase(file));
    addTearDown(after.close);
    final rows = await after.select(after.readerSettingsRows).get();
    expect(rows.map((row) => row.seriesKey), containsAll(['mangak:S1', globalSettingsKey]));
    expect(rows, hasLength(2));
    expect(rows.map((row) => row.updatedAt), everyElement(isNull));
    final settings = await ReaderSettingsStore(after).forSeries('mangak:S1');
    expect(settings.direction, ReaderDirection.leftToRight);
    expect(settings.brightness, 0.5);
    expect(settings.doublePage, isTrue);
    expect(settings.autoScroll, 3);
  });
}
