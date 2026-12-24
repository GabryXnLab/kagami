import 'package:flutter_test/flutter_test.dart';
import 'package:kagami/src/format/malf.dart';
import 'package:kagami/src/format/reading.dart';
import 'package:kagami/src/ui/series_logic.dart';

ChapterEntry chapter(int order, {bool readable = true, int pages = 10, DateTime? at}) => ChapterEntry(
      id: 'c$order',
      order: order,
      archived: readable,
      complete: readable,
      pageCount: readable ? pages : 0,
      bytes: 0,
      path: readable ? 'chapters/c$order' : null,
      archivedAt: at,
    );

SeriesState state({Set<String> read = const {}, String? halfway}) => SeriesState(
      readChapters: read,
      positions: halfway == null
          ? const {}
          : {halfway: ReadingProgress(chapterId: halfway, page: 1, pageCount: 10, updatedAt: DateTime.utc(2026))},
    );

List<String> ids(Iterable<ChapterEntry> chapters) => [for (final c in chapters) c.id];

void main() {
  final three = [chapter(2), chapter(0), chapter(1)];

  test('ordinamento nei due versi, senza toccare la lista di partenza', () {
    expect(ids(sortChapters(three, newestFirst: false)), ['c0', 'c1', 'c2']);
    expect(ids(sortChapters(three, newestFirst: true)), ['c2', 'c1', 'c0']);
    expect(ids(three), ['c2', 'c0', 'c1']);
  });

  group('da dove si riparte', () {
    test('il capitolo a metà vince sul primo non letto', () {
      expect(resumeTarget(three, state(halfway: 'c2'))?.id, 'c2');
      expect(resumeTarget(three, state(read: {'c0'}))?.id, 'c1');
    });

    test('il capitolo a metà sparito o già letto non conta', () {
      expect(resumeTarget(three, state(halfway: 'c9'))?.id, 'c0');
      expect(resumeTarget(three, state(read: {'c2'}, halfway: 'c2'))?.id, 'c0');
    });

    test('serie vuota, in pari o senza niente da aprire', () {
      expect(resumeTarget(const [], state()), isNull);
      expect(resumeTarget(three, state(read: {'c0', 'c1', 'c2'})), isNull);
      expect(resumeTarget([chapter(0, readable: false)], state()), isNull);
      expect(firstToRead([chapter(0, readable: false)], state())?.id, 'c0');
    });

    test('il seguente è il più vicino, e dopo l\'ultimo non c\'è niente', () {
      expect(nextReadableAfter(three, 0)?.id, 'c1');
      expect(nextReadableAfter(three, 2), isNull);
      expect(nextReadableAfter(const [], 0), isNull);
    });
  });

  group('blocchi e filtri', () {
    final long = [for (var i = 0; i < 120; i++) chapter(i)];

    test('i blocchi ci sono solo sopra la soglia', () {
      expect(chapterBlocks(0), isEmpty);
      expect(chapterBlocks(chapterJumpSize), isEmpty);
      expect(chapterBlocks(120), [(120, 71), (70, 21), (20, 1)]);
    });

    test('il salto mostra il suo blocco; fuori intervallo non filtra', () {
      expect(visibleChapters(long, state(), jump: 2), hasLength(20));
      expect(visibleChapters(long, state(), jump: 3), hasLength(120));
      expect(visibleChapters(long, state(), jump: -1), hasLength(120));
      expect(visibleChapters(three, state(), jump: 0), hasLength(3));
    });

    test('non letti, scaricati e ricerca', () {
      final mixed = [chapter(0), chapter(1), chapter(2, readable: false)];
      expect(ids(visibleChapters(mixed, state(read: {'c0'}), onlyUnread: true)), ['c1', 'c2']);
      expect(ids(visibleChapters(mixed, state(), onlyDownloaded: true, remote: {'c1'})), ['c0']);
      final label = mixed[1].label();
      expect(ids(visibleChapters(mixed, state(), query: ' ${label.toUpperCase()} ')), ['c1']);
      expect(visibleChapters(const [], state(), query: 'x'), isEmpty);
    });
  });

  test('mancanti: né sul telefono né altrove', () {
    final mixed = [chapter(0), chapter(1, readable: false), chapter(2, readable: false)];
    expect(missingChapters(mixed, (id) => id == 'c1'), {'c2'});
    expect(missingChapters(const [], (_) => false), isEmpty);
  });

  test('letti fino a qui; un selezionato sparito non segna niente', () {
    expect(readThroughIds(three, {'c1'}), unorderedEquals(['c0', 'c1']));
    expect(readThroughIds(three, {'c9'}), isEmpty);
    expect(readThroughIds(const [], {'c0'}), isEmpty);
  });

  test('segna tutti alterna, e ignora i capitoli che non si aprono', () {
    final mixed = [chapter(0), chapter(1, readable: false)];
    expect(markAllTarget(mixed, {}).read, isTrue);
    expect(markAllTarget(mixed, {}).ids, ['c0']);
    expect(markAllTarget(mixed, {'c0'}).read, isFalse);
  });

  test('carico da leggere', () {
    expect(unreadLoad(three, {'c0'}), (chapters: 2, pages: 20));
    expect(unreadLoad(const [], {}), (chapters: 0, pages: 0));
  });

  group('prossimo capitolo atteso', () {
    List<ChapterEntry> every(Duration gap, int count) =>
        [for (var i = 0; i < count; i++) chapter(i, at: DateTime.utc(2026).add(gap * i))];

    test('cadenza settimanale', () {
      expect(nextExpectedChapter(every(const Duration(days: 7), 4)), DateTime.utc(2026, 1, 29));
    });

    test('troppo pochi, tutti insieme o troppo radi: non si sa', () {
      expect(nextExpectedChapter(const []), isNull);
      expect(nextExpectedChapter(every(const Duration(days: 7), 3)), isNull);
      expect(nextExpectedChapter(every(const Duration(minutes: 5), 8)), isNull);
      expect(nextExpectedChapter(every(const Duration(days: 90), 8)), isNull);
    });
  });
}
