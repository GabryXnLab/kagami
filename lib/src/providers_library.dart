/// La libreria unita: catalogo, serie, capitoli e pagine.
library;

import 'dart:async';
import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/drive.dart';
import 'data/library.dart';
import 'providers_sources.dart' show storageSourcesProvider;
import 'format/malf.dart';
import 'providers.dart';

/// La libreria unita: la cartella scelta, i download nello spazio dell'app
/// e, se c'è, Drive. `null` finché l'utente non ha indicato niente.
final libraryProvider = Provider<Library?>((ref) {
  final root = ref.watch(libraryRootProvider);
  final hasFolder =
      ref.watch(driveFolderProvider.select((state) => state.value != null));
  if (root == null && !hasFolder) return null;
  final sources = ref.watch(storageSourcesProvider);
  return Library(sources.shelves, notices: sources.notices);
});

/// Rilegge la libreria da capo, Drive compreso. È il gesto di chi tira giù
/// la griglia: vuole vedere cosa è arrivato adesso, non dieci minuti fa.
void reloadLibrary(WidgetRef ref) {
  ref.read(driveRepositoryProvider)?.refresh();
  ref.invalidate(libraryCatalogProvider);
}

/// Il valore di un FutureProvider, tenendolo in ascolto finché arriva.
/// `ref.read(provider.future)` da solo non basta per uno che nessuno guarda:
/// se una dipendenza lo invalida mentre carica, Riverpod non lo ricostruisce
/// e il future non torna più. Succede ai capitoli di una serie mentre il
/// catalogo si rilegge dopo un download, a scheda chiusa.
Future<T> settledFuture<T>(ProviderSubscription<Future<T>> subscription) async {
  try {
    return await subscription.read();
  } finally {
    subscription.close();
  }
}

/// Le serie tolte dalla libreria, chiave → firma della riga di allora. Sta
/// fra le impostazioni del database, quindi viaggia con backup e account:
/// una copia di `library.json` rimasta indietro su un altro telefono non le
/// rimette in griglia.
class RemovedSeries extends AsyncNotifier<Map<String, String>> {
  static const String _key = 'library.removed';

  @override
  Future<Map<String, String>> build() async {
    final value = await ref.watch(userRepositoryProvider).readSetting(_key);
    if (value == null || value.isEmpty) return const {};
    try {
      return {
        for (final MapEntry(:key, :value) in (jsonDecode(value) as Map).entries) '$key': '$value',
      };
    } on Object {
      return const {};
    }
  }

  Future<void> hide(Iterable<SeriesEntry> entries) async {
    final next = {...await future, for (final entry in entries) entry.key: entry.signature};
    state = AsyncData(next);
    await ref.read(userRepositoryProvider).writeSetting(_key, jsonEncode(next));
  }
}

final removedSeriesProvider =
    AsyncNotifierProvider<RemovedSeries, Map<String, String>>(RemovedSeries.new);

final libraryCatalogProvider = FutureProvider<LibraryCatalog>((ref) async {
  final library = ref.watch(libraryProvider);
  if (library == null) return LibraryCatalog.empty;
  final removed = await ref.watch(removedSeriesProvider.future);
  final catalog = (await library.load()).hiding(removed);
  final drive = ref.read(driveRepositoryProvider);
  // Aperta dall'istantanea, la libreria di Drive si rilegge dietro alla
  // griglia già disegnata, e la si rifà solo se è cambiato qualcosa.
  if (drive != null && drive.stale) {
    unawaited(drive.revalidate().then((changed) {
      if (changed && ref.mounted) ref.invalidateSelf();
    }));
  }
  // La libreria di Drive è quella dell'ultima volta: si mostra, e si dice.
  if (drive?.fromSnapshot ?? false) {
    return catalog.withNotice(const DriveOffline());
  }
  // Una cartella di Drive scelta e nessuno che la possa leggere: lo si dice,
  // invece di mostrare una libreria a cui mancano delle serie senza motivo.
  if (ref.read(driveFolderProvider).value != null && !library.hasDrive) {
    return catalog.withNotice(const DriveSignedOut());
  }
  return catalog;
});

final libraryIndexProvider = FutureProvider<LibraryIndex>(
  (ref) async => (await ref.watch(libraryCatalogProvider.future)).index,
);

final seriesEntryProvider = Provider.family<SeriesEntry?, String>((ref, key) {
  final index = ref.watch(libraryIndexProvider).value;
  return index?.series.firstWhereOrNull((entry) => entry.key == key);
});

/// Le sorgenti che hanno la serie, dalla preferita.
final seriesHoldersProvider =
    Provider.family<List<LibraryShelf>, String>((ref, key) {
  final catalog = ref.watch(libraryCatalogProvider).value;
  return catalog?.holders[key] ?? const [];
});

/// Dove sta la serie: è l'icona sulla copertina.
final seriesPlaceProvider = Provider.family<SeriesPlace?, String>(
  (ref, key) => ref.watch(libraryCatalogProvider).value?.places[key],
);

/// I capitoli di una serie da tutte le sorgenti, caricati solo quando la si
/// apre.
final seriesChaptersProvider =
    FutureProvider.family<SeriesChapters?, String>((ref, key) async {
  final library = ref.watch(libraryProvider);
  final entry = ref.watch(seriesEntryProvider(key));
  if (library == null || entry == null) return null;
  _againWhenOnline(ref);
  return library.loadSeries(entry, ref.watch(seriesHoldersProvider(key)));
});

/// Letto senza rete, un indice di Drive può mancare: quando la rete torna lo
/// si rilegge. Da connessi no — rileggere a ogni andirivieni della rete
/// sarebbe lavoro per niente.
void _againWhenOnline(Ref ref) {
  if (ref.read(networkOnlineProvider)) return;
  ref.listen(networkOnlineProvider, (_, online) {
    if (online) ref.invalidateSelf();
  });
}

/// Indice dei capitoli di una serie, caricato solo quando la si apre.
final seriesIndexProvider = FutureProvider.family<SeriesIndex?, String>(
  (ref, key) async =>
      (await ref.watch(seriesChaptersProvider(key).future))?.index,
);

/// Metadati estesi della scheda: la descrizione non sta in `library.json`.
final seriesManifestProvider =
    FutureProvider.family<Map<String, Object?>?, String>((ref, key) async {
  final library = ref.watch(libraryProvider);
  final entry = ref.watch(seriesEntryProvider(key));
  if (library == null || entry == null) return null;
  return library.loadSeriesManifest(
    entry,
    ref.watch(seriesHoldersProvider(key)),
  );
});

/// Pagine di una serie, caricate solo entrando in lettura.
final pagesIndexProvider =
    FutureProvider.family<PagesIndex?, String>((ref, key) async {
  final library = ref.watch(libraryProvider);
  final entry = ref.watch(seriesEntryProvider(key));
  final chapters = await ref.watch(seriesChaptersProvider(key).future);
  if (library == null || entry == null || chapters == null) return null;
  _againWhenOnline(ref);
  return library.loadPages(
    entry,
    chapters,
    ref.watch(seriesHoldersProvider(key)),
  );
});
