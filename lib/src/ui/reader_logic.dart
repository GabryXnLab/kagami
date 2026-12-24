/// La logica del lettore, senza widget: forme e indirizzi delle tavole,
/// ripresa, capitoli e tavole vicine, ordine in cui scaricare.
library;

import '../format/malf.dart';
import '../format/reading.dart';
import 'reader_metrics.dart';

/// La forma di ogni tavola per la striscia, con le altezze delle tessere
/// dove il capitolo le ha davvero: [tiles] dice quali indirizzi ci sono, e
/// una tavola senza indirizzi di tessere si legge intera o a fasce.
List<PageShape> pageShapes(
  List<PageEntry> pages,
  int count,
  List<List<String>> tiles,
) =>
    [
      for (var position = 0; position < count; position++)
        position < pages.length
            ? (
                width: pages[position].width,
                height: pages[position].height,
                tiles: position < tiles.length && tiles[position].isNotEmpty
                    ? [for (final tile in pages[position].tiles) tile.height]
                    : const <int>[],
              )
            : (width: null, height: null, tiles: const <int>[]),
    ];

/// Ciò che si scarica da Drive per leggere ogni tavola, nell'ordine: le
/// tessere dove ci sono, altrimenti la tavola.
List<List<String>> chapterSources(List<String> files, List<List<String>> tiles) => [
      for (var position = 0; position < files.length; position++)
        position < tiles.length && tiles[position].isNotEmpty
            ? tiles[position]
            : [files[position]],
    ];

/// Il capitolo aperto fra quelli di [order] e i suoi vicini; `null` se non
/// c'è più (tolto dal telefono mentre lo si leggeva, indice vuoto).
({int position, ChapterEntry chapter, ChapterEntry? previous, ChapterEntry? next})? chapterNeighbours(
  List<ChapterEntry> order,
  String chapterId,
) {
  final position = order.indexWhere((chapter) => chapter.id == chapterId);
  if (position < 0) return null;
  return (
    position: position,
    chapter: order[position],
    previous: position > 0 ? order[position - 1] : null,
    next: position + 1 < order.length ? order[position + 1] : null,
  );
}

/// Da dove riprendere un capitolo di [pageCount] tavole: la pagina chiesta
/// (un segnalibro) vince su [progress]. Una pagina che il capitolo non ha più
/// si riporta dentro.
ReadingSpot resumeSpot({
  required int pageCount,
  int? requestedPage,
  ReadingProgress? progress,
}) {
  if (pageCount <= 0) return const ReadingSpot(0, 0);
  if (requestedPage != null) {
    return ReadingSpot(requestedPage.clamp(0, pageCount - 1), 0);
  }
  if (progress == null) return const ReadingSpot(0, 0);
  return ReadingSpot(progress.page.clamp(0, pageCount - 1), progress.offset);
}

/// L'ordine in cui portare giù le tavole: dalla tavola [from] alla fine, poi
/// [after] (il capitolo seguente), poi a ritroso quelle prima.
List<String> warmOrder(
  List<List<String>> sources, {
  int from = 0,
  List<String> after = const [],
}) {
  final start = from.clamp(0, sources.length);
  return [
    ...sources.skip(start).expand((row) => row),
    ...after,
    ...sources.take(start).toList().reversed.expand((row) => row),
  ];
}

/// Le tavole alte senza tessere, da far tagliare al telefono, e da quale
/// cominciare perché [from] è la tavola da cui si riprende.
({List<String> files, int start}) tallPages(
  List<String> files,
  List<List<String>> tiles,
  List<PageEntry> pages, {
  required int from,
}) {
  final tall = <String>[];
  var start = 0;
  for (var position = 0; position < files.length; position++) {
    final height = position < pages.length ? pages[position].height : null;
    final tiled = position < tiles.length && tiles[position].isNotEmpty;
    if (tiled || height == null || height <= wholePageLimit) continue;
    if (position < from) start = tall.length + 1;
    tall.add(files[position]);
  }
  return (files: tall, start: start);
}

/// Le coppie di tavole della modalità affiancata, a due a due dalla prima.
/// La copertina quindi non resta sola: cambiarlo è una scelta di prodotto.
List<List<int>> pagePairs(int count) {
  final pairs = <List<int>>[];
  for (var position = 0; position < count; position++) {
    if (position == 0 || pairs.last.length == 2) {
      pairs.add([position]);
    } else {
      pairs.last.add(position);
    }
  }
  return pairs;
}

/// La coppia che contiene [page]; la prima se non c'è.
int pairOf(List<List<int>> pairs, int page) {
  final index = pairs.indexWhere((pair) => pair.contains(page));
  return index < 0 ? 0 : index;
}

/// Se da [page] (da 0) il capitolo di [count] tavole conta come finito:
/// [finishedAt] è la parte che basta.
bool reachesEnd(int page, int count, {required double finishedAt}) =>
    page + 1 >= (count * finishedAt).ceil();

/// Quanto del capitolo è passato, da 0 a 1.
double chapterFraction(ReadingSpot spot, int count) =>
    count < 2 ? 1.0 : ((spot.page + spot.fraction) / count).clamp(0.0, 1.0);

/// A quanti pixel serve davvero una tavola sfogliata: quelli che occupa
/// dentro lo schermo ([width] × [height], [count] affiancate), non quelli che
/// ha nel file. [original] la mostra com'è.
double pagedPageWidth({
  required double width,
  required double height,
  required int count,
  required double ratio,
  required bool original,
}) {
  final box = width / count;
  if (original) return box;
  final fitted = height * ratio;
  return fitted < box ? fitted : box;
}
