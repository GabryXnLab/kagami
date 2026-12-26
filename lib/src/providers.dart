/// Grafo delle dipendenze dell'app.
library;

import 'dart:async';
import 'dart:io';

import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/reading_migration.dart';
import 'data/db/account_databases.dart' show AccountDatabases, AccountSlots;
import 'data/db/database.dart';
import 'data/library_location.dart';
import 'data/library_view.dart';
import 'data/network.dart';
import 'data/user_repository.dart';
import 'format/malf.dart';
import 'format/reading.dart';
import 'providers_shelf.dart';
import 'providers_account.dart';

// I domini stanno in `providers_*.dart`: chi importa questo file li ha tutti.
export 'providers_drive.dart';
export 'providers_library.dart';
export 'providers_downloads.dart';
export 'providers_cleanup.dart';
export 'providers_shelf.dart';
export 'providers_library_view.dart';
export 'providers_account.dart';
export 'providers_folder_sync.dart';
export 'providers_preferences.dart';
export 'providers_archive.dart';
export 'providers_read_ahead.dart';
export 'providers_maintenance.dart';
export 'providers_engine.dart';
export 'providers_server.dart';

final libraryLocationProvider = FutureProvider<LibraryLocation>(
  (ref) => LibraryLocation.open(),
);

/// Radice scelta dall'utente: `null` finché non ne indica una.
class LibraryRoot extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? path) => state = path;
}

final libraryRootProvider =
    NotifierProvider<LibraryRoot, String?>(LibraryRoot.new);

/// Le cartelle dell'app: il valore vero lo mette `main`, prima di `runApp`.
final appDirectoriesProvider = Provider<AppDirectories>(
  (ref) => throw UnimplementedError('AppDirectories va risolto in main'),
);

/// Se c'è rete. Lo stato vive in [NetworkMonitor], che lo ricava dal sistema
/// e dalle richieste vere; qui diventa qualcosa che l'interfaccia può
/// guardare.
class NetworkOnline extends Notifier<bool> {
  @override
  bool build() {
    final online = NetworkMonitor.instance.online;
    void changed() => state = online.value;
    online.addListener(changed);
    ref.onDispose(() => online.removeListener(changed));
    return online.value;
  }
}

final networkOnlineProvider =
    NotifierProvider<NetworkOnline, bool>(NetworkOnline.new);

/// Lo slot (guest o un account) di cui questo contenitore legge il database:
/// lo mette `AccountScope`, che cambiando slot smonta tutto il contenitore.
final databaseSlotProvider = Provider<String>((ref) => AccountDatabases.guest);

/// Lo slot attivo e i file: lo crea `main`.
final accountSlotsProvider = Provider<AccountSlots>(
  (ref) => throw UnimplementedError('AccountSlots va creato in main'),
);

/// Il database dei dati personali: un file per slot, aperto e chiuso con il
/// contenitore. Un `KagamiDatabase` non cambia mai file: una scrittura rimasta
/// in volo dopo il cambio di slot fallisce sul file chiuso.
final databaseProvider = Provider<KagamiDatabase>((ref) {
  final file = ref
      .watch(accountSlotsProvider)
      .databases
      .fileFor(ref.watch(databaseSlotProvider));
  final database = KagamiDatabase.file(file);
  ref.onDispose(database.close);
  return database;
});

final userRepositoryProvider = Provider<UserRepository>(
  (ref) => UserRepository(ref.watch(databaseProvider)),
);

/// Stato utente tenuto in memoria e scritto sul database a ogni gesto.
class ReadingData {
  const ReadingData({this.series = const {}, this.collections = const []});

  final Map<String, SeriesState> series;
  final List<Collection> collections;

  SeriesState of(String key) => series[key] ?? const SeriesState();

  List<Collection> containing(String key) => collections
      .where((collection) => collection.seriesKeys.contains(key))
      .toList(growable: false);

  /// Le proprietà di una serie: l'OR di quelle delle raccolte che la
  /// contengono.
  CollectionTraits traitsOf(String key) => collections
      .where((collection) => collection.seriesKeys.contains(key))
      .fold(const CollectionTraits(), (all, c) => all | c.traits);
}

/// L'unico punto da cui l'app modifica i dati personali.
///
/// La fotografia sta in memoria perché ogni gesto della lettura la interroga;
/// la scrittura va sul database, che è la fonte di verità e l'unico posto in
/// cui la cronologia si accumula.
class Reading extends AsyncNotifier<ReadingData> {
  late UserRepository _repository;

  @override
  Future<ReadingData> build() async {
    _repository = ref.watch(userRepositoryProvider);
    final root = ref.watch(libraryRootProvider);
    // Una libreria che arriva dal vecchio formato porta con sé `reading/`:
    // lo si importa una volta sola, poi il database è la verità.
    if (root != null) {
      await _repository.importLegacyReading(root);
      // Dopo l'importazione: i due JSON storici escono dalla libreria solo
      // se sono già stati portati dentro.
      try {
        await moveReadingOutOfLibrary(
          repository: _repository,
          root: root,
          support: ref.read(appDirectoriesProvider).support,
          slot: ref.read(backupSlotProvider),
        );
      } on FileSystemException {
        // Resta com'è e si riprova all'avvio dopo: lo stato si carica lo stesso.
      }
    }
    return ReadingData(
      series: await _repository.loadStates(),
      collections: await _repository.loadCollections(),
    );
  }

  /// La fotografia scritta ma non ancora pubblicata.
  ///
  /// Serve alla posizione di lettura, che cambia mentre si scorre: il
  /// database la riceve subito, l'interfaccia no. Pubblicarla vorrebbe dire
  /// rifare segnali, filtri e ordinamenti di tutta la libreria — che resta
  /// montata sotto il lettore — al ritmo dello scorrimento.
  ReadingData? _quiet;
  final Set<String> _quietKeys = {};

  ReadingData get _data => _quiet ?? state.value ?? const ReadingData();

  /// Lo stato di una serie compreso quello scritto in silenzio: è ciò che il
  /// lettore deve vedere, perché è lui ad averlo scritto.
  SeriesState peek(String key) => _data.of(key);

  void _publish(Map<String, SeriesState> series, List<Collection> collections) {
    _quiet = null;
    _quietKeys.clear();
    state = AsyncData(ReadingData(series: series, collections: collections));
  }

  Future<void> _mutate(String key, SeriesState Function(SeriesState) change) async {
    final data = _data;
    final updated = change(data.of(key));
    _publish({...data.series, key: updated}, data.collections);
    await _repository.saveSeriesState(key, updated);
  }

  Future<void> _replaceCollections(List<Collection> collections) async {
    _publish(_data.series, collections);
    await _repository.replaceCollections(collections);
  }

  Future<void> setStatus(String key, ShelfStatus status) =>
      _mutate(key, (state) => state.copyWith(status: status));

  Future<void> setRating(String key, int? rating) => _mutate(
        key,
        (state) => rating == null
            ? state.copyWith(clearRating: true)
            : state.copyWith(rating: rating),
      );

  Future<void> toggleFavorite(String key) =>
      _mutate(key, (state) => state.copyWith(favorite: !state.favorite));

  Future<void> setNotes(String key, String notes) =>
      _mutate(key, (state) => state.copyWith(notes: notes));

  Future<void> toggleMuted(String key) =>
      _mutate(key, (state) => state.copyWith(muted: !state.muted));

  /// Porta i dati personali di [from] su [to] (`UserRepository.moveSeries`):
  /// serve a collegare una scheda manuale alla serie vera, che ha un'altra
  /// chiave, e a cambiare il sito di una serie, con [chapters] che traduce
  /// gli id dei capitoli.
  Future<void> moveSeries(String from, String to, {Map<String, String> chapters = const {}}) async {
    await _repository.moveSeries(from, to, chapters: chapters);
    _publish(
      await _repository.loadStates(),
      await _repository.loadCollections(),
    );
  }

  /// «Arrivato a»: [chapterId] è l'ultimo capitolo letto altrove (null, non
  /// iniziata). Segna letti, come stimati, i capitoli con `order` fino a
  /// quello incluso che non lo sono già, scrive il suo numero e porta a «in
  /// lettura» una serie ancora da iniziare o in programma. Con null azzera il
  /// numero e lascia i letti com'erano: toglierli non è questo gesto.
  Future<void> setReachedThrough(
    String key,
    Iterable<ChapterEntry> chapters,
    String? chapterId,
  ) async {
    if (chapterId == null) {
      await _mutate(key, (state) => state.copyWith(clearReachedChapter: true));
      return;
    }
    final reached = chapters.firstWhere((chapter) => chapter.id == chapterId);
    await _marks(
      key,
      [
        for (final chapter in chapters)
          if (chapter.order <= reached.order) chapter.id,
      ],
      true,
      estimated: true,
    );
    final number = reached.number ?? '${reached.order + 1}';
    await _mutate(
      key,
      (state) => state.copyWith(
        reachedChapter: number,
        status: state.status == ShelfStatus.none ||
                state.status == ShelfStatus.planned
            ? ShelfStatus.reading
            : state.status,
      ),
    );
  }

  /// Per le schede senza elenco di capitoli: solo il numero dichiarato.
  Future<void> setReachedChapter(String key, String? number) {
    final value = number?.trim();
    return _mutate(
      key,
      (state) => value == null || value.isEmpty
          ? state.copyWith(clearReachedChapter: true)
          : state.copyWith(reachedChapter: value),
    );
  }

  /// Scrive in un colpo la scheda di una serie, anche non ancora in libreria:
  /// lo stato è per chiave e non chiede che la serie esista. I campi null
  /// restano come sono; per i letti stimati si chiama poi [setReachedThrough].
  Future<void> saveCard(
    String key, {
    ShelfStatus? status,
    int? rating,
    String? notes,
    bool? favorite,
    String? reachedChapter,
  }) =>
      _mutate(
        key,
        (state) => state.copyWith(
          status: status,
          rating: rating,
          notes: notes,
          favorite: favorite,
          reachedChapter: reachedChapter,
        ),
      );

  /// Segna l'apertura della scheda: è il riferimento con cui si decide se un
  /// capitolo arrivato dopo è una novità.
  Future<void> touch(String key) async {
    final data = _data;
    final updated = data.of(key).copyWith(lastOpenedAt: DateTime.now().toUtc());
    _publish({...data.series, key: updated}, data.collections);
    await _repository.touchSeries(key);
  }

  Future<void> setChapterRead(String key, String chapterId, bool read) =>
      _marks(key, [chapterId], read);

  /// Segna tutti i capitoli fino a quello indicato, incluso: è il gesto con
  /// cui si recupera una serie letta altrove senza toccarne cento a uno a uno.
  /// Sono letture di altrove, quindi `estimated`: cronologia e statistiche
  /// non devono contarle come cento capitoli letti oggi.
  Future<void> setReadThrough(String key, Iterable<String> chapterIds) =>
      _marks(key, chapterIds, true, estimated: true);

  Future<void> setAllRead(String key, Iterable<String> chapterIds, bool read) =>
      _marks(key, chapterIds, read);

  Future<void> _marks(
    String key,
    Iterable<String> chapterIds,
    bool read, {
    bool estimated = false,
  }) async {
    var ids = chapterIds.toList(growable: false);
    if (ids.isEmpty) return;
    final data = _data;
    final current = data.of(key);
    // Una lettura vera resta con la sua data: riscritta come stimata
    // sparirebbe da cronologia e statistiche.
    if (estimated) {
      ids = ids.where((id) => !current.readChapters.contains(id)).toList();
      if (ids.isEmpty) return;
    }
    final chapters = {...current.readChapters};
    if (read) {
      chapters.addAll(ids);
    } else {
      chapters.removeAll(ids);
    }
    final updated = current.copyWith(readChapters: chapters);
    _publish({...data.series, key: updated}, data.collections);
    await _repository.markChapters(key, ids, read, estimated: estimated);
    await _repository.saveSeriesState(key, updated);
  }

  /// Leggere riporta «in lettura» una serie senza stato, da leggere, in
  /// pausa o abbandonata: la pausa automatica non deve restare addosso a chi
  /// ha ripreso. Una serie completata resta com'è.
  static bool _startsReading(ShelfStatus status) =>
      status == ShelfStatus.none ||
      status == ShelfStatus.planned ||
      status == ShelfStatus.paused ||
      status == ShelfStatus.dropped;

  /// Ripresa esatta: pagina e capitolo dove si è smesso.
  ///
  /// Se lo stato non era «in lettura» la serie ci passa da sé ([_startsReading]):
  /// averla aperta è già la risposta alla domanda che il menù porrebbe.
  Future<void> saveProgress(
    String key, {
    required String chapterId,
    required int page,
    required int pageCount,
    double offset = 0,
  }) async {
    final data = _data;
    final current = data.of(key);
    final progress = ReadingProgress(
      chapterId: chapterId,
      page: page,
      pageCount: pageCount,
      offset: offset,
      updatedAt: DateTime.now().toUtc(),
    );
    final updated = current.copyWith(
      status: _startsReading(current.status) ? ShelfStatus.reading : current.status,
      progress: progress,
    );
    _publish({...data.series, key: updated}, data.collections);
    await _repository.saveProgress(key, progress);
    await _repository.saveSeriesState(key, updated);
  }

  /// La stessa cosa, ma in silenzio: la riga va su disco, la fotografia
  /// resta da parte finché qualcuno non chiede di pubblicarla.
  Future<void> noteProgress(
    String key, {
    required String chapterId,
    required int page,
    required double offset,
    required int pageCount,
  }) async {
    final data = _data;
    final current = data.of(key);
    final progress = ReadingProgress(
      chapterId: chapterId,
      page: page,
      pageCount: pageCount,
      offset: offset,
      updatedAt: DateTime.now().toUtc(),
    );
    final updated = current.copyWith(
      status: _startsReading(current.status) ? ShelfStatus.reading : current.status,
      progress: progress,
    );
    _quiet = ReadingData(
      series: {...data.series, key: updated},
      collections: data.collections,
    );
    _quietKeys.add(key);
    await _repository.saveProgress(key, progress);
  }

  /// Il capitolo finito mentre si legge: su disco subito, nella fotografia
  /// all'uscita dal lettore. Pubblicarlo lì per lì rifaceva i segnali di tutta
  /// la libreria nel mezzo dello scorrimento, alla fine di ogni capitolo.
  Future<void> noteChapterRead(String key, String chapterId) =>
      noteChaptersRead(key, [chapterId]);

  /// Più capitoli insieme, allo stesso modo. [estimated] è per quelli che
  /// si segnano letti senza averli letti adesso — i precedenti di un
  /// capitolo finito —: la data non è vera, e cronologia e statistiche non
  /// devono contarli come letture di oggi.
  Future<void> noteChaptersRead(
    String key,
    Iterable<String> chapterIds, {
    bool estimated = false,
  }) async {
    final data = _data;
    final current = data.of(key);
    final ids = chapterIds
        .where((id) => !current.readChapters.contains(id))
        .toList(growable: false);
    if (ids.isEmpty) return;
    _quiet = ReadingData(
      series: {
        ...data.series,
        key: current.copyWith(readChapters: {...current.readChapters, ...ids}),
      },
      collections: data.collections,
    );
    _quietKeys.add(key);
    await _repository.markChapters(key, ids, true, estimated: estimated);
  }

  /// Rende pubblico quello che la lettura ha scritto in silenzio. Si chiama
  /// uscendo dal lettore: è il momento in cui la libreria deve accorgersi che
  /// il segnalibro si è mosso.
  Future<void> commitProgress() async {
    final quiet = _quiet;
    if (quiet == null) return;
    final keys = _quietKeys.toList(growable: false);
    _publish(quiet.series, quiet.collections);
    for (final key in keys) {
      await _repository.saveSeriesState(key, quiet.of(key));
    }
  }

  Future<void> createCollection(
    String name, {
    int? color,
    CollectionRules rules = const CollectionRules(),
    CollectionTraits traits = const CollectionTraits(),
  }) async {
    final current = _data.collections;
    final collection = Collection(
      id: DateTime.now().microsecondsSinceEpoch.toRadixString(36),
      name: name,
      seriesKeys: const [],
      color: color,
      order: current.length,
      updatedAt: DateTime.now().toUtc(),
      rules: rules,
      traits: traits,
    );
    await _replaceCollections([...current, collection]);
  }

  Future<void> editCollection(
    String id, {
    String? name,
    int? color,
    CollectionRules? rules,
    CollectionTraits? traits,
  }) async {
    await _replaceCollections([
      for (final collection in _data.collections)
        collection.id == id
            ? collection.copyWith(
                name: name,
                color: color,
                rules: rules,
                traits: traits,
              )
            : collection,
    ]);
  }

  /// Per l'autoinserimento: salva le raccolte già aggiornate da
  /// `syncAutoMembers`, tutte con una scrittura sola.
  Future<void> replaceCollectionsAuto(List<Collection> collections) =>
      _replaceCollections(collections);

  Future<void> deleteCollection(String id) async {
    // Prima il segno: se ci si ferma a metà, la prossima fusione finisce il lavoro.
    await _repository.recordDeletion(DeletionKind.collection, id);
    await _replaceCollections([
      for (final collection in _data.collections.where((row) => row.id != id))
        collection,
    ]);
  }

  /// Una raccolta vincolante rifiuta (senza scrivere) la serie che non
  /// combacia con le sue regole; togliere è sempre permesso.
  Future<CollectionJoin> setSeriesInCollection(
    String id,
    String seriesKey,
    bool member,
  ) async {
    if (member) {
      final target = _data.collections.firstWhereOrNull((row) => row.id == id);
      if (target != null) {
        final outcome =
            canJoin(target, ref.read(seriesSignalsProvider(seriesKey)));
        if (outcome == CollectionJoin.refused) return outcome;
        await _setMembership(id, seriesKey, member);
        return outcome;
      }
    }
    await _setMembership(id, seriesKey, member);
    return CollectionJoin.joined;
  }

  Future<void> _setMembership(String id, String seriesKey, bool member) async {
    await _replaceCollections([
      for (final collection in _data.collections)
        if (collection.id != id)
          collection
        else
          collection.copyWith(
            seriesKeys: member
                ? [...collection.seriesKeys.where((k) => k != seriesKey), seriesKey]
                : collection.seriesKeys
                    .where((k) => k != seriesKey)
                    .toList(growable: false),
            // Tolta a mano una serie messa dalle regole: non la rimettono.
            // Aggiunta a mano diventa manuale.
            autoKeys: collection.autoKeys.where((k) => k != seriesKey).toSet(),
            skipped: member
                ? collection.skipped.where((k) => k != seriesKey).toSet()
                : collection.autoKeys.contains(seriesKey)
                    ? {...collection.skipped, seriesKey}
                    : collection.skipped,
          ),
    ]);
  }

  Future<void> reorderCollection(String id, int from, int to) async {
    final current = _data.collections;
    final target = current.firstWhereOrNull((row) => row.id == id);
    if (target == null) return;
    final keys = [...target.seriesKeys];
    if (from < 0 || from >= keys.length) return;
    final moved = keys.removeAt(from);
    keys.insert(to.clamp(0, keys.length), moved);
    await _replaceCollections([
      for (final collection in current)
        collection.id == id ? collection.copyWith(seriesKeys: keys) : collection,
    ]);
  }

  Future<void> reorderCollections(int from, int to) async {
    final current = [..._data.collections];
    if (from < 0 || from >= current.length) return;
    final moved = current.removeAt(from);
    current.insert(to.clamp(0, current.length), moved);
    await _replaceCollections([
      for (var position = 0; position < current.length; position++)
        // Spostare non ridà una data: la ridarebbe a tutte, e un telefono
        // rimasto indietro cancellerebbe le modifiche fatte altrove.
        current[position].copyWith(order: position, updatedAt: current[position].updatedAt),
    ]);
  }
}

final readingProvider =
    AsyncNotifierProvider<Reading, ReadingData>(Reading.new);

final seriesStateProvider = Provider.family<SeriesState, String>((ref, key) {
  final reading = ref.watch(readingProvider).value;
  return reading?.of(key) ?? const SeriesState();
});

final collectionsProvider = Provider<List<Collection>>((ref) {
  final reading = ref.watch(readingProvider).value;
  return reading?.collections ?? const [];
});
