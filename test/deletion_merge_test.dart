/// Le cancellazioni di raccolte e segnalibri passano da un dispositivo
/// all'altro, e la fusione non perde ciò che non è stato tolto.
library;

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kagami/src/data/backup.dart';
import 'package:kagami/src/data/db/database.dart';
import 'package:kagami/src/data/user_repository.dart';
import 'package:kagami/src/format/reading.dart';

class _Device {
  _Device() : db = KagamiDatabase.forTesting(NativeDatabase.memory()) {
    user = UserRepository(db);
    backup = BackupService(db);
  }

  final KagamiDatabase db;
  late final UserRepository user;
  late final BackupService backup;

  Future<void> take(_Device other, [ImportMode mode = ImportMode.merge]) async =>
      expect(await backup.import(await other.backup.export(), mode), isTrue);

  Future<Set<String>> collections() async =>
      {for (final collection in await user.loadCollections()) collection.id};

  Future<Set<int>> pages() async =>
      {for (final bookmark in await user.bookmarks('mangak:S1')) bookmark.page};

  Future<void> mark(int page) =>
      user.addBookmark(seriesKey: 'mangak:S1', chapterId: 'C1', page: page);

  Future<void> unmark(int page) async => user.deleteBookmark(
      (await user.bookmarks('mangak:S1')).firstWhere((row) => row.page == page).id);

  /// Come fa l'app: il segno, poi le raccolte riscritte senza quella.
  Future<void> drop(String id) async {
    await user.recordDeletion(DeletionKind.collection, id);
    await user.replaceCollections(
        [...(await user.loadCollections()).where((collection) => collection.id != id)]);
  }
}

Collection _collection(String id, DateTime updatedAt, {String? name}) =>
    Collection(id: id, name: name ?? id, seriesKeys: const ['mangak:S1'], updatedAt: updatedAt);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late _Device phone;
  late _Device tablet;
  final old = DateTime.utc(2026, 5, 1);

  setUp(() {
    phone = _Device();
    tablet = _Device();
  });
  tearDown(() async {
    await phone.db.close();
    await tablet.db.close();
  });

  test('una raccolta e un segnalibro tolti non tornano, gli altri restano', () async {
    await phone.user.replaceCollections([_collection('a', old), _collection('b', old)]);
    await phone.mark(1);
    await phone.mark(2);
    await tablet.take(phone);
    await tablet.mark(3);
    await tablet.user.replaceCollections(
        [...await tablet.user.loadCollections(), _collection('c', old)]);

    await phone.drop('a');
    await phone.unmark(1);
    // La copia del tablet le ha ancora: non le rimette.
    await phone.take(tablet);
    expect(await phone.collections(), {'b', 'c'});
    expect(await phone.pages(), {2, 3});
    // E il tablet le toglie, tenendo il suo.
    await tablet.take(phone);
    expect(await tablet.collections(), {'b', 'c'});
    expect(await tablet.pages(), {2, 3});
  });

  test('tolta l\'ultima raccolta, la cancellazione arriva lo stesso', () async {
    await phone.user.replaceCollections([_collection('a', old)]);
    await tablet.take(phone);
    await phone.drop('a');
    await tablet.take(phone);
    expect(await tablet.collections(), isEmpty);
  });

  test('una raccolta modificata dopo la cancellazione resta', () async {
    await phone.user.replaceCollections([_collection('a', old)]);
    await tablet.take(phone);
    await phone.drop('a');
    await tablet.user.replaceCollections([
      _collection('a', DateTime.now().toUtc().add(const Duration(minutes: 1)), name: 'nuova'),
    ]);

    await phone.take(tablet);
    await tablet.take(phone);
    expect((await phone.user.loadCollections()).single.name, 'nuova');
    expect((await tablet.user.loadCollections()).single.name, 'nuova');
  });

  test('sostituire con un backup rimette ciò che era stato tolto, anche altrove', () async {
    await phone.user.replaceCollections([_collection('a', old)]);
    await phone.mark(1);
    final saved = await phone.backup.export();
    await phone.drop('a');
    await phone.unmark(1);
    await tablet.take(phone);

    expect(await phone.backup.import(saved, ImportMode.replace), isTrue);
    await phone.take(tablet);
    await tablet.take(phone);
    for (final device in [phone, tablet]) {
      expect(await device.collections(), {'a'});
      expect(await device.pages(), {1});
    }
  });
}
