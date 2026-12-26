/// La sincronizzazione della cartella con Drive.
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/folder_sync.dart';
import 'data/folder_sync_schedule.dart';
import 'l10n.dart';
import 'providers.dart';

/// I file della sincronizzazione della cartella con Drive.
final syncFilesProvider = Provider<SyncFiles>(
  (ref) => SyncFiles(ref.watch(appDirectoriesProvider).support),
);

/// Come è impostata la sincronizzazione della cartella.
///
/// Il file lo legge anche il lavoro programmato, che non ha l'app intorno:
/// per questo porta con sé la cartella del telefono e quella di Drive, e le
/// si riscrive qui quando cambiano.
class FolderSyncSettings extends AsyncNotifier<SyncSettings> {
  late SyncFiles _files;

  @override
  Future<SyncSettings> build() async {
    _files = ref.watch(syncFilesProvider);
    ref.listen(libraryRootProvider, (_, _) => _replace());
    ref.listen(driveFolderProvider, (_, _) => _replace());
    final stored = await _files.readSettings();
    final placed = _placed(stored);
    if (placed != stored) await _save(placed);
    return placed;
  }

  /// La cartella del telefono può non essere ancora nota all'avvio — la si
  /// ripristina dalle preferenze subito dopo —, e quella di Drive arriva dal
  /// database: finché non si sa, vale quella salvata.
  SyncSettings _placed(SyncSettings settings) {
    final folder = ref.read(driveFolderProvider);
    return settings.copyWith(
      clearPlaces: true,
      root: ref.read(libraryRootProvider) ?? settings.root,
      folderId: folder.hasValue ? folder.value?.id : settings.folderId,
    );
  }

  Future<void> _replace() async {
    final current = state.value;
    if (current == null) return;
    final placed = _placed(current);
    if (placed == current) return;
    state = AsyncData(placed);
    await _save(placed);
  }

  Future<void> change(SyncSettings Function(SyncSettings current) update) async {
    final current = await future;
    final next = _placed(update(current));
    state = AsyncData(next);
    await _save(next);
  }

  Future<void> _save(SyncSettings settings) async {
    await _files.writeSettings(settings);
    await const FolderSyncScheduler().apply(settings);
  }
}

final folderSyncSettingsProvider =
    AsyncNotifierProvider<FolderSyncSettings, SyncSettings>(
  FolderSyncSettings.new,
);

/// Il giro in corso nell'app, e l'esito dell'ultimo — anche di quello
/// programmato, che lo scrive nello stesso file.
class FolderSyncStatus {
  const FolderSyncStatus({this.progress, this.last, this.message});

  /// `null` quando non sta girando niente.
  final SyncProgress? progress;
  final SyncReport? last;

  /// Perché un giro non è partito.
  final String? message;

  bool get running => progress != null;
}

class FolderSyncRun extends Notifier<FolderSyncStatus> {
  bool _cancelled = false;

  @override
  FolderSyncStatus build() {
    unawaited(refresh());
    return const FolderSyncStatus();
  }

  /// Rilegge l'esito dal disco: il giro programmato può essere passato
  /// mentre l'app era chiusa.
  Future<void> refresh() async {
    final last = await ref.read(syncFilesProvider).readReport();
    if (!state.running) {
      state = FolderSyncStatus(last: last, message: state.message);
    }
  }

  Future<void> run() async {
    if (state.running) return;
    _cancelled = false;
    state = FolderSyncStatus(
      progress: const SyncProgress(SyncPhase.listing),
      last: state.last,
    );
    try {
      final report = await runFolderSync(
        ref.read(syncFilesProvider),
        ref.read(driveAuthProvider),
        onProgress: (progress) => state =
            FolderSyncStatus(progress: progress, last: state.last),
        cancelled: () => _cancelled,
      );
      state = FolderSyncStatus(
        last: report ?? state.last,
        message: report == null ? currentL10n().dataSyncMissingFolderOrDirection : null,
      );
      // Quello che è sceso cambia la libreria: capitoli nuovi sul telefono,
      // indici più recenti.
      if (report != null && report.downloaded + report.deletedLocal > 0) {
        ref.invalidate(libraryCatalogProvider);
      }
    } on SyncBusy catch (busy) {
      state = FolderSyncStatus(last: state.last, message: '$busy');
    }
  }

  void cancel() => _cancelled = true;
}

final folderSyncRunProvider =
    NotifierProvider<FolderSyncRun, FolderSyncStatus>(FolderSyncRun.new);
