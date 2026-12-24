import 'package:flutter_test/flutter_test.dart';
import 'package:kagami/src/format/malf.dart';
import 'package:kagami/src/format/reading.dart';
import 'package:kagami/src/ui/reader_logic.dart';
import 'package:kagami/src/ui/reader_metrics.dart';

ChapterEntry chapter(String id) => ChapterEntry(
      id: id,
      order: 0,
      archived: true,
      complete: true,
      pageCount: 1,
      bytes: 0,
      path: 'chapters/$id',
    );

ReadingProgress progress(int page) => ReadingProgress(
      chapterId: 'a',
      page: page,
      pageCount: 10,
      offset: 0.5,
      updatedAt: DateTime.utc(2026),
    );

void main() {
  group('capitoli vicini', () {
    final order = [chapter('a'), chapter('b'), chapter('c')];

    test('ai bordi manca il vicino', () {
      expect(chapterNeighbours(order, 'a')?.previous, isNull);
      expect(chapterNeighbours(order, 'a')?.next?.id, 'b');
      expect(chapterNeighbours(order, 'c')?.next, isNull);
      expect(chapterNeighbours(order, 'b')?.position, 1);
    });

    test('capitolo sparito o indice vuoto', () {
      expect(chapterNeighbours(order, 'z'), isNull);
      expect(chapterNeighbours(const [], 'a'), isNull);
    });
  });

  test('ripresa: il segnalibro vince, fuori intervallo rientra, senza tavole zero', () {
    expect(resumeSpot(pageCount: 10, progress: progress(3)), const ReadingSpot(3, 0.5));
    expect(resumeSpot(pageCount: 10, requestedPage: 7, progress: progress(3)), const ReadingSpot(7, 0));
    expect(resumeSpot(pageCount: 2, progress: progress(30)).page, 1);
    expect(resumeSpot(pageCount: 2, requestedPage: -4).page, 0);
    expect(resumeSpot(pageCount: 10), const ReadingSpot(0, 0));
    expect(resumeSpot(pageCount: 0, progress: progress(3)), const ReadingSpot(0, 0));
  });

  test('forme: oltre l\'indice delle pagine la forma è ignota', () {
    final shapes = pageShapes(const [PageEntry(file: 'a', width: 10, height: 20)], 2, const []);
    expect(shapes.first.height, 20);
    expect(shapes.first.tiles, isEmpty);
    expect(shapes.last.width, isNull);
    expect(pageShapes(const [], 0, const []), isEmpty);
  });

  test('sorgenti: le tessere dove ci sono', () {
    expect(chapterSources(['a', 'b', 'c'], [<String>[], ['b1', 'b2']]), [
      ['a'],
      ['b1', 'b2'],
      ['c'],
    ]);
  });

  test('scaricamento: dalla ripresa in avanti, poi il dopo, poi a ritroso', () {
    final sources = [['0'], ['1'], ['2'], ['3']];
    expect(warmOrder(sources, from: 2, after: ['n']), ['2', '3', 'n', '1', '0']);
    expect(warmOrder(sources, from: 9), ['3', '2', '1', '0']);
    expect(warmOrder(const [], from: 3), isEmpty);
  });

  test('tavole alte: senza tessere, e da dove cominciare', () {
    const tall = PageEntry(file: 'x', height: wholePageLimit + 1);
    const short = PageEntry(file: 'x', height: 100);
    final plan = tallPages(['a', 'b', 'c', 'd'], [[], [], [], ['d1']], const [tall, short, tall, tall], from: 1);
    expect(plan.files, ['a', 'c']);
    expect(plan.start, 1);
    expect(tallPages(['a'], const [], const [], from: 0).files, isEmpty);
  });

  test('coppie: a due a due; pagina fuori intervallo alla prima', () {
    final pairs = pagePairs(3);
    expect(pairs, [
      [0, 1],
      [2],
    ]);
    expect(pairOf(pairs, 2), 1);
    expect(pairOf(pairs, 9), 0);
    expect(pagePairs(0), isEmpty);
    expect(pairOf(const [], 0), 0);
  });

  test('avanzamento e fine capitolo', () {
    expect(reachesEnd(8, 10, finishedAt: 0.9), isTrue);
    expect(reachesEnd(7, 10, finishedAt: 0.9), isFalse);
    expect(chapterFraction(const ReadingSpot(1, 0.5), 3), 0.5);
    expect(chapterFraction(const ReadingSpot(0, 0), 1), 1);
    expect(chapterFraction(const ReadingSpot(0, 0), 0), 1);
    expect(chapterFraction(const ReadingSpot(9, 0), 3), 1);
  });

  test('larghezza di una tavola sfogliata', () {
    double width({required double ratio, bool original = false, int count = 1}) =>
        pagedPageWidth(width: 400, height: 800, count: count, ratio: ratio, original: original);
    expect(width(ratio: 0.1), 80);
    expect(width(ratio: 2), 400);
    expect(width(ratio: 2, count: 2), 200);
    expect(width(ratio: 0.1, original: true), 400);
  });
}
