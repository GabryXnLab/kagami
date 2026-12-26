/// Liberare spazio: capitoli già letti e pulizia automatica.
library;

import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/auto_cleanup.dart';
import 'data/cleanup.dart';
import 'data/drive.dart';
import 'data/library.dart';
import 'data/library_repository.dart';
import 'data/network.dart';
import 'format/reading.dart';
import 'providers.dart';

/// Quanto occupano sul telefono i capitoli già letti di una serie. Si
/// rifà quando lo stato si pubblica, cioè mai mentre si legge.
final readLeftoversProvider =
    FutureProvider.family<ReadLeftovers, String>((ref, key) async {
  final entry = ref.watch(seriesEntryProvider(key));
  final holders = ref.watch(seriesHoldersProvider(key));
  final read = ref.watch(
    seriesStateProvider(key).select((state) => state.readChapters),
  );
  final drive = ref.watch(driveFilesProvider);
  final driveOwned = await ref.watch(driveFolderOwnedProvider.future);
  final chapters = await ref.watch(seriesChaptersProvider(key).future);
  if (entry == null || chapters == null) return ReadLeftovers.empty;
  return findReadLeftovers(
    entry: entry,
    chapters: chapters,
    holders: holders,
    read: read,
    drive: drive,
    driveOwned: driveOwned,
  );
});

/// Le serie per cui l'utente ha chiesto di non proporre più di liberare
/// spazio aprendo la scheda. Fra le impostazioni del database, quindi nel
/// backup: è una sua scelta, non del telefono.
class CleanupQuiet extends AsyncNotifier<Set<String>> {
  static const String _key = 'cleanup.quiet';

  @override
  Future<Set<String>> build() async {
    final value = await ref.watch(userRepositoryProvider).readSetting(_key);
    if (value == null || value.isEmpty) return const {};
    try {
      return {...(jsonDecode(value) as List).whereType<String>()};
    } on FormatException {
      return const {};
    }
  }

  Future<void> silence(String seriesKey) async {
    final keys = {...await future, seriesKey};
    state = AsyncData(keys);
    await ref
        .read(userRepositoryProvider)
        .writeSetting(_key, jsonEncode(keys.toList()));
  }
}

final cleanupQuietProvider =
    AsyncNotifierProvider<CleanupQuiet, Set<String>>(CleanupQuiet.new);

/// Le regole della pulizia automatica. Fra le impostazioni del database,
/// quindi nel backup; il lavoro ad app chiusa non le legge, gli basta il
/// piano che ne viene ([AutoCleanup]).
class AutoCleanupSettingsNotifier extends AsyncNotifier<AutoCleanupSettings> {
  static const String _key = 'cleanup.auto';

  @override
  Future<AutoCleanupSettings> build() async {
    final value = await ref.watch(userRepositoryProvider).readSetting(_key);
    if (value == null || value.isEmpty) return const AutoCleanupSettings();
    try {
      final json = jsonDecode(value);
      return json is Map<String, Object?> ? AutoCleanupSettings.fromJson(json) : const AutoCleanupSettings();
    } on FormatException {
      return const AutoCleanupSettings();
    }
  }

  Future<void> change(AutoCleanupSettings Function(AutoCleanupSettings current) update) async {
    final next = update(await future);
    state = AsyncData(next);
    await ref.read(userRepositoryProvider).writeSetting(_key, jsonEncode(next.toJson()));
  }
}

final autoCleanupSettingsProvider =
    AsyncNotifierProvider<AutoCleanupSettingsNotifier, AutoCleanupSettings>(AutoCleanupSettingsNotifier.new);

final autoCleanupFilesProvider = Provider<AutoCleanupFiles>(
  (ref) => AutoCleanupFiles(ref.watch(appDirectoriesProvider).support),
);

/// L'ultima lettura di ogni serie ([seriesActivity]), rifatta quando lo
/// stato si pubblica.
final seriesActivityProvider = FutureProvider<Map<String, DateTime>>((ref) async {
  final reading = await ref.watch(readingProvider.future);
  final lastReads = await ref.watch(userRepositoryProvider).lastReads();
  return {
    for (final key in {...reading.series.keys, ...lastReads.keys})
      key: ?seriesActivity(reading.of(key), lastReads[key]),
  };
});

/// La pulizia automatica dentro l'app: rifà il piano quando cambiano lo
/// stato pubblicato, la libreria o le regole, toglie ciò che è scaduto —
/// anche mentre l'app era chiusa — e programma il lavoro per la prossima
/// scadenza. Vive accanto alla shell, come [readAheadProvider].
class AutoCleanup extends Notifier<void> {
  /// Le serie aperte nel lettore: i loro capitoli restano finché non se ne
  /// esce, anche quelli scaduti — si può star rileggendo proprio quello.
  /// Fuori da Riverpod perché lo tocca il lettore aprendo e chiudendo, quando
  /// un provider non si può cambiare.
  static final Set<String> holding = {};

  Future<void> _work = Future.value();
  Timer? _soon;

  @override
  void build() {
    ref.listen(readingProvider, (_, _) => _schedule());
    ref.listen(libraryCatalogProvider, (_, _) => _schedule());
    ref.listen(autoCleanupSettingsProvider, (_, _) => _schedule());
    // Un altro account o un'altra cartella: il piano di prima non vale più
    // per Drive, anche per il lavoro ad app chiusa.
    ref.listen(cloudAccountProvider.select((status) => status.account?.email), (_, _) => _schedule());
    ref.listen(driveFolderProvider.select((folder) => folder.value?.id), (_, _) => _schedule());
    // Il tempo passa anche con l'app in background: tornando, ciò che è
    // scaduto si toglie subito, senza aspettare il lavoro programmato.
    final lifecycle = AppLifecycleListener(onResume: _schedule);
    ref.onDispose(() {
      _soon?.cancel();
      lifecycle.dispose();
    });
  }

  /// Stato, libreria e regole cambiano spesso insieme.
  void _schedule() {
    _soon?.cancel();
    _soon = Timer(const Duration(seconds: 2), () {
      _work = _work.then((_) => _run()).catchError((Object _) {});
    });
  }

  /// La pausa vale anche con la pulizia spenta. Passando da `setStatus` si
  /// ripubblica lo stato e il giro si rifà, ma la serie non è più «in
  /// lettura»: si ferma lì.
  Future<void> _pauseIdle(AutoCleanupSettings settings) async {
    final reading = ref.read(readingProvider).value;
    if (reading == null) return;
    final activity = await ref.read(seriesActivityProvider.future);
    final now = DateTime.now().toUtc();
    for (final entry in reading.series.entries.toList()) {
      if (holding.contains(entry.key)) continue;
      if (reading.traitsOf(entry.key).noAutoPause) continue;
      if (dueForPause(entry.value, activity[entry.key], settings.idleDays, now)) {
        await ref.read(readingProvider.notifier).setStatus(entry.key, ShelfStatus.paused);
      }
    }
  }

  /// Il Drive su cui la pulizia può togliere: account e cartella di adesso,
  /// se la cartella è dell'account. Una proprietà non letta si richiede qui,
  /// a ogni giro, finché Drive non risponde.
  Future<DriveTarget?> _target() async {
    final drive = ref.read(driveRepositoryProvider);
    final account = ref.read(cloudAccountProvider).account?.email;
    if (drive == null || account == null || account.isEmpty) return null;
    if (ref.read(driveFolderOwnedProvider).hasValue && ref.read(driveFolderOwnedProvider).value == null) {
      ref.invalidate(driveFolderOwnedProvider);
    }
    final owned = await ref.read(driveFolderOwnedProvider.future);
    return owned == true ? (account: account, folder: drive.folderId) : null;
  }

  Future<void> _run() async {
    final settings = await ref.read(autoCleanupSettingsProvider.future);
    final files = ref.read(autoCleanupFilesProvider);
    if (settings.pause) await _pauseIdle(settings);
    if (!settings.active) {
      await files.writePlan(const []);
      await const AutoCleanupScheduler().apply(null);
      return;
    }
    final target = await _target();
    final previous = await files.readPlan();
    if (target == null || previous.account != target.account || previous.folder != target.folder) {
      // Prima ancora di rifare il piano (la libreria può non essere pronta):
      // i capitoli su Drive di un altro account o di un'altra cartella, o di
      // una cartella non propria, escono, perché il lavoro ad app chiusa non
      // li tolga.
      await files.writePlan(
        [for (final item in previous.items) if (!item.onDrive) item],
        account: target?.account,
        folder: target?.folder,
      );
    }
    final catalog = ref.read(libraryCatalogProvider).value;
    final library = ref.read(libraryProvider);
    final reading = ref.read(readingProvider).value;
    if (catalog == null || library == null || reading == null) return;
    final activity = await ref.read(seriesActivityProvider.future);
    final chapters = <StoredChapter>[];
    for (final entry in catalog.index.series) {
      final read = reading.of(entry.key).readChapters.isNotEmpty;
      // Solo i letti: una serie senza capitoli letti non ha niente da dare.
      if (!settings.idle && !read) continue;
      final holders = catalog.holders[entry.key] ?? const <LibraryShelf>[];
      // L'indice si carica solo per le serie che hanno davvero qualcosa sul
      // telefono: per le altre basta la lettura della cartella.
      var present = false;
      for (final shelf in holders.whereType<LibraryRepository>()) {
        if ((await shelf.presentChapters(entry)).isNotEmpty) {
          present = true;
          break;
        }
      }
      if (present) {
        final loaded = await library.loadSeries(entry, holders);
        if (loaded != null) chapters.addAll(await phoneChaptersOf(entry, loaded, holders));
      }
      // Su Drive c'è tutto l'archivio: si guardano solo le serie che una
      // regola può toccare, cioè con capitoli letti o già cominciate
      // ([planAutoCleanup]). Gli indici sono già in memoria; l'elenco dei
      // capitoli si chiede solo per le serie con capitoli già tolti. Solo il
      // Drive dell'account, e solo se la cartella è sua.
      if (read || activity[entry.key] != null) {
        try {
          chapters.addAll(await cleanupDriveChapters(entry, holders, owned: target != null));
        } on DriveException {
          // Senza Drive ora: la serie torna nel piano al giro dopo.
        }
      }
    }
    final drive = target == null ? null : ref.read(driveRepositoryProvider);
    await files.writePlan(
      planAutoCleanup(
        settings: settings,
        chapters: chapters,
        state: reading.of,
        activity: (key) => activity[key],
        excluded: (key) => reading.traitsOf(key).keepChapters,
      ),
      account: target?.account,
      folder: target?.folder,
    );
    DriveClient? writer;
    final AutoCleanupOutcome outcome;
    try {
      outcome = await runAutoCleanup(
        files,
        ref.read(syncFilesProvider),
        hold: {...holding},
        target: target,
        withdraw: drive == null
            ? null
            : (seriesPath, paths) {
                final auth = ref.read(driveAuthProvider);
                writer ??= DriveClient(auth.writeToken, network: NetworkMonitor.instance);
                return drive.withdrawPaths(seriesPath, paths, writer!);
              },
      );
    } finally {
      writer?.close();
    }
    await const AutoCleanupScheduler().apply(outcome.next);
    // Un capitolo tolto da Drive non si legge più da lì: anche le sue tavole
    // in cache sono spazio perso.
    final cache = ref.read(driveFilesProvider);
    for (final MapEntry(key: series, value: chapters) in outcome.fromDrive.entries) {
      await cache?.forgetChapters(series, chapters);
    }
    // I capitoli tolti si rileggono da Drive, o si mostrano come non
    // scaricati: gli elenchi vanno rifatti.
    for (final key in outcome.removed.keys) {
      ref.invalidate(seriesChaptersProvider(key));
      ref.invalidate(readLeftoversProvider(key));
    }
  }
}

final autoCleanupProvider = NotifierProvider<AutoCleanup, void>(AutoCleanup.new);
