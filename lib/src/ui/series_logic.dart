/// La logica della scheda della serie, senza widget: ordine e filtri dei
/// capitoli, da dove si riparte, quali mancano, quando arriva il prossimo.
library;

import '../data/library_view.dart';
import '../format/malf.dart';
import '../format/reading.dart';

/// Quanti capitoli in un salto dell'elenco. Sotto questa soglia l'elenco si
/// scorre e basta; sopra, cercare il capitolo 40 fra trecento è un gesto
/// lungo quanto la serie.
const int chapterJumpSize = 50;

/// I capitoli in ordine di lettura, o al contrario con [newestFirst].
List<ChapterEntry> sortChapters(Iterable<ChapterEntry> chapters, {required bool newestFirst}) =>
    [...chapters]..sort(
        (a, b) => newestFirst ? b.order.compareTo(a.order) : a.order.compareTo(b.order),
      );

/// Fra [candidates], quello lasciato a metà, altrimenti il primo non letto.
/// Se il capitolo lasciato a metà non c'è più si va al primo non letto.
ChapterEntry? firstToRead(Iterable<ChapterEntry> candidates, SeriesState state) {
  final readable = sortChapters(candidates, newestFirst: false);
  if (readable.isEmpty) return null;
  final progress = state.progress;
  if (progress != null && !state.readChapters.contains(progress.chapterId)) {
    for (final chapter in readable) {
      if (chapter.id == progress.chapterId) return chapter;
    }
  }
  for (final chapter in readable) {
    if (!state.readChapters.contains(chapter.id)) return chapter;
  }
  return null;
}

/// Da dove si riparte: come [firstToRead], fra i soli capitoli che si possono
/// aprire; `null` se la serie è in pari.
ChapterEntry? resumeTarget(Iterable<ChapterEntry> chapters, SeriesState state) =>
    firstToRead(chapters.where((c) => c.isReadable), state);

/// Il capitolo di [readable] subito dopo quello in posizione [order].
ChapterEntry? nextReadableAfter(Iterable<ChapterEntry> readable, int order) =>
    readable.where((row) => row.order > order).fold<ChapterEntry?>(
          null,
          (best, row) => best == null || row.order < best.order ? row : best,
        );

/// I blocchi in cui si può saltare l'elenco, dal più recente: `170–121`,
/// `120–71`, e così via. Sotto la soglia non ce ne sono.
List<(int, int)> chapterBlocks(int total) {
  if (total <= chapterJumpSize) return const [];
  return [
    for (var high = total; high > 0; high -= chapterJumpSize)
      (high, (high - chapterJumpSize + 1).clamp(1, total)),
  ];
}

/// I capitoli che passano ricerca, filtri e salto. Su una serie da trecento
/// capitoli "solo non letti" è la differenza fra un elenco e un muro.
///
/// [remote] sono quelli che si leggono da Drive; un [jump] fuori dai blocchi
/// (la serie si è accorciata) non filtra niente.
List<ChapterEntry> visibleChapters(
  List<ChapterEntry> ordered,
  SeriesState state, {
  Set<String> remote = const {},
  String query = '',
  bool onlyUnread = false,
  bool onlyDownloaded = false,
  int? jump,
}) {
  final needle = query.trim().toLowerCase();
  final blocks = chapterBlocks(ordered.length);
  final block = jump != null && jump >= 0 && jump < blocks.length ? blocks[jump] : null;
  // L'ordine dichiarato dall'indice parte da zero; i blocchi si contano come
  // li conta chi legge, dal primo capitolo.
  return ordered.where((chapter) {
    if (onlyUnread && state.readChapters.contains(chapter.id)) return false;
    // Con Drive «scaricato» vuol dire sul telefono: un capitolo che si
    // legge in streaming si legge, ma senza rete no.
    if (onlyDownloaded && (!chapter.isReadable || remote.contains(chapter.id))) {
      return false;
    }
    if (block != null) {
      final number = chapter.order + 1;
      if (number > block.$1 || number < block.$2) return false;
    }
    if (needle.isEmpty) return true;
    return chapter.label().toLowerCase().contains(needle);
  }).toList(growable: false);
}

/// I capitoli che non sono né sul telefono né altrove ([hasOrigin]).
Set<String> missingChapters(Iterable<ChapterEntry> chapters, bool Function(String id) hasOrigin) => {
      for (final chapter in chapters)
        if (!chapter.isReadable && !hasOrigin(chapter.id)) chapter.id,
    };

/// Tutto fino al più recente fra i [selected], scaricato o no. Vuoto se
/// nessun selezionato è più nell'elenco.
List<String> readThroughIds(Iterable<ChapterEntry> chapters, Set<String> selected) {
  final last = chapters
      .where((chapter) => selected.contains(chapter.id))
      .map((chapter) => chapter.order)
      .fold<int>(-1, (highest, order) => order > highest ? order : highest);
  if (last < 0) return const [];
  return [
    for (final chapter in chapters)
      if (chapter.order <= last) chapter.id,
  ];
}

/// «Segna tutti»: i capitoli che si aprono, e se segnarli letti; quando lo
/// sono già tutti il gesto li riporta da leggere.
({List<String> ids, bool read}) markAllTarget(Iterable<ChapterEntry> chapters, Set<String> read) {
  final ids = chapters.where((c) => c.isReadable).map((c) => c.id).toList(growable: false);
  return (ids: ids, read: !ids.every(read.contains));
}

/// Quanti capitoli che si aprono restano da leggere, e quante tavole sono.
({int chapters, int pages}) unreadLoad(Iterable<ChapterEntry> readable, Set<String> read) {
  var chapters = 0;
  var pages = 0;
  for (final chapter in readable) {
    if (read.contains(chapter.id)) continue;
    chapters++;
    pages += chapter.pageCount;
  }
  return (chapters: chapters, pages: pages);
}

/// Quando ci si aspetta il prossimo capitolo, dalla cadenza con cui sono
/// arrivati gli ultimi: su una serie settimanale è l'informazione che dice
/// se vale la pena riaprire l'app domani.
DateTime? nextExpectedChapter(Iterable<ChapterEntry> chapters) {
  final dates = chapters
      .map((chapter) => chapter.archivedAt ?? chapter.publishedAt)
      .nonNulls
      .toList()
    ..sort();
  if (dates.length < 4) return null;
  final recent = dates.sublist(dates.length > 10 ? dates.length - 10 : 0);
  final gaps = <int>[
    for (var i = 1; i < recent.length; i++) recent[i].difference(recent[i - 1]).inHours,
  ]..sort();
  if (gaps.isEmpty) return null;
  final median = gaps[gaps.length ~/ 2];
  // Una cadenza sotto il giorno o sopra i due mesi non è una cadenza: è un
  // archivio scaricato tutto insieme, o una serie ferma.
  if (median < 24 || median > 24 * 60) return null;
  return recent.last.add(Duration(hours: median));
}

/// Le serie di [all] che condividono generi e tag con quella in [seriesKey],
/// dalla più vicina, al massimo [limit].
List<SeriesSignals> similarSeries(
  Iterable<SeriesSignals> all, {
  required String seriesKey,
  required Set<String> traits,
  int limit = 12,
}) {
  if (traits.isEmpty) return const [];
  final scored = <(SeriesSignals, int)>[];
  for (final signals in all) {
    if (signals.entry.key == seriesKey) continue;
    final shared = {...signals.entry.genres, ...signals.entry.tags}.where(traits.contains).length;
    if (shared > 0) scored.add((signals, shared));
  }
  scored.sort((a, b) => b.$2.compareTo(a.$2));
  return [for (final row in scored.take(limit)) row.$1];
}
