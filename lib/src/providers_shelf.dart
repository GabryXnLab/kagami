/// Novità e segnali: la libreria incrociata con lo stato di lettura.
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/arrivals.dart';
import 'data/library.dart';
import 'data/library_view.dart';
import 'data/notifications.dart';
import 'data/user_repository.dart';
import 'format/malf.dart';
import 'format/reading.dart';
import 'providers.dart';

/// I capitoli nuovi: quanti ne ha visti questo telefono per serie, e le
/// notifiche di quelli arrivati dopo.
///
/// Si guarda ogni volta che la libreria si rilegge — all'avvio, tornando in
/// primo piano se l'indice è cambiato, tirando giù la griglia — perché è lì
/// che la catena fa arrivare ciò che MangaArchive ha scaricato. Solo un
/// catalogo completo conta: una libreria senza Drive, o letta mentre la
/// cartella di Drive non è ancora nota, ha meno capitoli di quella vera, e
/// quando la si rilegge intera i capitoli di Drive sembrerebbero arrivati
/// adesso.
class Arrivals extends AsyncNotifier<Map<String, ArrivalMark>> {
  late UserRepository _repository;
  late ArrivalFiles _files;

  /// Osservare e prendere atto leggono e riscrivono le stesse righe: in fila,
  /// o una delle due scriverebbe su una fotografia vecchia.
  Future<void> _work = Future.value();

  @override
  Future<Map<String, ArrivalMark>> build() async {
    _repository = ref.watch(userRepositoryProvider);
    _files = ArrivalFiles(ref.watch(appDirectoriesProvider).support);
    ref.listen(libraryCatalogProvider, (_, next) {
      final catalog = next.value;
      if (catalog != null) _enqueue(() => _observe(catalog));
    }, fireImmediately: true);
    return _repository.loadArrivals();
  }

  void _enqueue(Future<void> Function() job) =>
      _work = _work.then((_) => job(), onError: (_) => job());

  Future<void> _observe(LibraryCatalog catalog) async {
    if (catalog.notices.isNotEmpty) return;
    // Finché la cartella di Drive non è nota la libreria è solo quella del
    // telefono. Se c'è, il catalogo intero arriva dopo e passa di qui.
    await ref.read(driveFolderProvider.future);
    if (ref.read(libraryCatalogProvider).value != catalog) return;
    final stored = await future;
    final recorded = recordedArrivals(stored, await _files.readRecord());
    final marks = {...stored, ...recorded};
    final reading = await ref.read(readingProvider.future);
    final plan = planArrivals(
      catalog.index.series,
      reading.series,
      marks,
      mutedKeys: silencedSeriesKeys(reading.collections),
    );
    final changed = {...recorded, ...plan.marks};
    if (changed.isEmpty) return;
    state = AsyncData({...marks, ...plan.marks});
    await _repository.saveArrivals(changed);
    await ArrivalNotifications.instance.show(plan.alerts);
  }


  /// Lascia al controllo ad app chiusa le serie da guardare nella cartella
  /// locale. Lo si fa uscendo dall'app: è da lì in poi che serve, ed è lo
  /// stato più recente che l'app possa dargli.
  void handOver() => _enqueue(() async {
        final root = ref.read(libraryRootProvider);
        final marks = await future;
        final reading = await ref.read(readingProvider.future);
        await _files.writeWatch(
          root == null
              ? null
              : watchList(
                  root,
                  ref.read(librarySignalsProvider),
                  marks,
                  mutedKeys: silencedSeriesKeys(reading.collections),
                ),
        );
        if (root != null) {
          await ArrivalNotifications.instance.watch(_files);
        }
      });

  /// La scheda è stata aperta: quello che c'era non è più nuovo.
  void acknowledge(String key) => _enqueue(() async {
        await ArrivalNotifications.instance.dismiss(key);
        final entry = ref.read(seriesEntryProvider(key));
        if (entry == null) return;
        final marks = await future;
        final stored = marks[key];
        final mark = stored != null && stored.fits(entry)
            ? stored.acknowledged(SeriesSignals.arrivalCount(entry))
            : ArrivalMark.of(entry);
        if (mark == marks[key]) return;
        state = AsyncData({...marks, key: mark});
        await _repository.saveArrivals({key: mark});
      });
}

final arrivalsProvider =
    AsyncNotifierProvider<Arrivals, Map<String, ArrivalMark>>(Arrivals.new);

/// Le serie senza notifiche né novità annunciate, anche ad app chiusa: quelle
/// delle raccolte silenziate e di quelle nascoste. Il riferimento degli arrivi
/// avanza lo stesso.
Set<String> silencedSeriesKeys(Iterable<Collection> collections) => {
      for (final c in collections)
        if (c.traits.muted || c.traits.hidden) ...c.seriesKeys,
    };

/// Le serie che stanno in almeno una raccolta nascosta.
final hiddenSeriesKeysProvider = Provider<Set<String>>((ref) => {
      for (final c in ref.watch(collectionsProvider))
        if (c.traits.hidden) ...c.seriesKeys,
    });

/// La libreria senza le serie nascoste: è ciò che leggono le liste
/// dell'interfaccia (home, libreria, statistiche…). [librarySignalsProvider]
/// resta intero per chi deve sapere tutto (autoinserimento, arrivi,
/// riparazione, «già in libreria», il dettaglio della raccolta);
/// `test/hidden_surfaces_test.dart` tiene l'elenco chiuso.
final shownSignalsProvider = Provider<List<SeriesSignals>>((ref) {
  final all = ref.watch(librarySignalsProvider);
  final hidden = ref.watch(hiddenSeriesKeysProvider);
  if (hidden.isEmpty) return all;
  return [
    for (final s in all)
      if (!hidden.contains(s.entry.key)) s,
  ];
});

/// Indice e stato incrociati: è la forma in cui l'interfaccia guarda la
/// libreria, e l'unica che sa dire cosa è nuovo e cosa resta da leggere.
final librarySignalsProvider = Provider<List<SeriesSignals>>((ref) {
  final index = ref.watch(libraryIndexProvider).value;
  final reading = ref.watch(readingProvider).value;
  final arrivals = ref.watch(arrivalsProvider).value ?? const {};
  if (index == null) return const [];
  return [
    for (final entry in index.series)
      _signals(
        ref,
        entry,
        reading?.of(entry.key) ?? const SeriesState(),
        arrivals[entry.key]?.seenFor(entry),
      ),
  ];
});

final seriesSignalsProvider =
    Provider.family<SeriesSignals?, String>((ref, key) {
  final entry = ref.watch(seriesEntryProvider(key));
  if (entry == null) return null;
  return _signals(
    ref,
    entry,
    ref.watch(seriesStateProvider(key)),
    ref
        .watch(arrivalsProvider.select((marks) => marks.value?[key]))
        ?.seenFor(entry),
  );
});

/// L'indice si legge solo per le serie archiviate a metà e già cominciate:
/// sono le sole in cui i conti senza indice possono sbagliare, e segnare
/// letta una serie intera resta l'unico altro motivo per leggerne tanti.
SeriesSignals _signals(
  Ref ref,
  SeriesEntry entry,
  SeriesState state,
  int? seen,
) => SeriesSignals.of(
      entry,
      state,
      seenChapters: seen,
      chapters: SeriesSignals.needsChapters(entry, state)
          ? ref.watch(seriesIndexProvider(entry.key)).value?.chapters
          : null,
    );
