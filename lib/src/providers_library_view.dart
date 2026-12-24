/// Come si guarda la libreria: filtri, disposizione, selezione, cronologia e
/// statistiche.
library;

import 'dart:async';
import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/library_view.dart';
import 'data/statistics.dart';
import 'data/user_repository.dart';
import 'format/malf.dart';
import 'format/reading.dart';
import 'providers.dart';

class LibraryFilterNotifier extends Notifier<LibraryFilter> {
  @override
  LibraryFilter build() => const LibraryFilter();

  void setQuery(String query) => state = state.copyWith(query: query);

  void setSort(LibrarySort sort) => state = state.sort == sort
      ? state.copyWith(descending: !state.descending)
      : state.copyWith(sort: sort, descending: true);

  void toggleShelf(ShelfStatus value) =>
      state = state.copyWith(shelf: _toggle(state.shelf, value));

  void toggleRelease(ReleaseStatus value) =>
      state = state.copyWith(release: _toggle(state.release, value));

  void toggleGenre(String value) =>
      state = state.copyWith(genres: state.genres.toggled(value));

  void toggleTag(String value) =>
      state = state.copyWith(tags: state.tags.toggled(value));

  void toggleAuthor(String value) =>
      state = state.copyWith(authors: state.authors.toggled(value));

  void setOnlyUnread(bool value) => state = state.copyWith(onlyUnread: value);

  void setOnlyStarted(bool value) => state = state.copyWith(onlyStarted: value);

  void setOnlyFavorite(bool value) =>
      state = state.copyWith(onlyFavorite: value);

  void setOnlyNew(bool value) => state = state.copyWith(onlyNew: value);

  void setOnlyCards(bool value) => state = state.copyWith(onlyCards: value);

  void setMinRating(int? value) => value == null
      ? state = state.copyWith(clearRating: true)
      : state = state.copyWith(minRating: value);

  /// Rimescola: l'ordine casuale è stabile finché non lo si chiede di nuovo.
  void shuffle() => state = state.copyWith(
        sort: LibrarySort.shuffle,
        seed: DateTime.now().millisecondsSinceEpoch & 0x7fffffff,
      );

  /// Apre la libreria già filtrata su un valore: è il gesto con cui un tag
  /// della scheda diventa una domanda ("altre così").
  void only({String? genre, String? tag, String? author}) => state =
      const LibraryFilter().copyWith(
        genres: genre == null ? null : TriFilter(include: {genre}),
        tags: tag == null ? null : TriFilter(include: {tag}),
        authors: author == null ? null : TriFilter(include: {author}),
      );

  void showAuto(AutoCollection? auto) => state = auto == null
      ? state.copyWith(clearAuto: true, clearCollection: true)
      : state.copyWith(auto: auto, clearCollection: true);

  void showCollection(String? id) => id == null
      ? state = state.copyWith(clearCollection: true)
      : state = state.copyWith(collectionId: id, clearAuto: true);

  void clear() => state = state.cleared();

  Set<T> _toggle<T>(Set<T> values, T value) =>
      values.contains(value) ? ({...values}..remove(value)) : {...values, value};
}

/// Come è disposta la griglia. Si ricorda, perché è una preferenza e non una
/// scelta da rifare a ogni apertura.
class LibraryDisplayNotifier extends AsyncNotifier<LibraryDisplay> {
  static const String _key = 'library.display';

  @override
  Future<LibraryDisplay> build() async => LibraryDisplay.parse(
        await ref.watch(userRepositoryProvider).readSetting(_key),
      );

  Future<void> show(LibraryDisplay display) async {
    state = AsyncData(display);
    await ref.read(userRepositoryProvider).writeSetting(_key, display.name);
  }
}

final libraryDisplayProvider =
    AsyncNotifierProvider<LibraryDisplayNotifier, LibraryDisplay>(
  LibraryDisplayNotifier.new,
);

/// Quanti aggiornamenti mostra la home e quali serie ci entrano. Fra le
/// impostazioni del database, quindi nel backup.
class HomeUpdatesSettingsNotifier extends AsyncNotifier<HomeUpdatesSettings> {
  static const String _key = 'home.updates';

  @override
  Future<HomeUpdatesSettings> build() async {
    final value = await ref.watch(userRepositoryProvider).readSetting(_key);
    if (value == null || value.isEmpty) return const HomeUpdatesSettings();
    try {
      final json = jsonDecode(value);
      return json is Map<String, Object?>
          ? HomeUpdatesSettings.fromJson(json)
          : const HomeUpdatesSettings();
    } on FormatException {
      return const HomeUpdatesSettings();
    }
  }

  Future<void> change(
    HomeUpdatesSettings Function(HomeUpdatesSettings current) update,
  ) async {
    final next = update(await future);
    state = AsyncData(next);
    await ref
        .read(userRepositoryProvider)
        .writeSetting(_key, jsonEncode(next.toJson()));
  }
}

final homeUpdatesSettingsProvider =
    AsyncNotifierProvider<HomeUpdatesSettingsNotifier, HomeUpdatesSettings>(
  HomeUpdatesSettingsNotifier.new,
);

/// Le serie selezionate nella griglia. Vuoto significa che non si sta
/// selezionando: la modalità non è uno stato a parte.
class SelectionNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => const {};

  void toggle(String key) => state = state.contains(key)
      ? ({...state}..remove(key))
      : {...state, key};

  void replace(Iterable<String> keys) => state = keys.toSet();

  void clear() => state = const {};
}

final selectionProvider =
    NotifierProvider<SelectionNotifier, Set<String>>(SelectionNotifier.new);

final libraryFilterProvider =
    NotifierProvider<LibraryFilterNotifier, LibraryFilter>(
  LibraryFilterNotifier.new,
);

final libraryFacetsProvider = Provider<LibraryFacets>((ref) {
  final index = ref.watch(libraryIndexProvider).value;
  return LibraryFacets.of(index?.series ?? const []);
});

/// La libreria come la si vede: filtrata e ordinata.
final visibleLibraryProvider = Provider<List<SeriesSignals>>((ref) {
  final filter = ref.watch(libraryFilterProvider);
  final collection = filter.collectionId == null
      ? null
      : ref
          .watch(collectionsProvider)
          .firstWhereOrNull((row) => row.id == filter.collectionId);
  // Le nascoste si vedono solo dalla loro raccolta: una raccolta non nascosta
  // che ne contiene una non la mostra.
  return applyFilter(
    collection != null && collection.traits.hidden
        ? ref.watch(librarySignalsProvider)
        : ref.watch(shownSignalsProvider),
    filter,
    collectionOrder: collection?.seriesKeys ?? const [],
  );
});

/// Cronologia delle letture, riletta quando lo stato cambia: segnare un
/// capitolo letto è esattamente ciò che vi aggiunge una riga.
final historyProvider = FutureProvider<List<HistoryEntry>>((ref) async {
  ref.watch(readingProvider);
  return ref.watch(userRepositoryProvider).history();
});

/// Le statistiche, ricalcolate quando la cronologia cambia.
final statisticsProvider = FutureProvider<ReadingStatistics>((ref) async {
  ref.watch(readingProvider);
  return StatisticsRepository(ref.watch(databaseProvider)).load();
});
