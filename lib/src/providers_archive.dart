/// La coda dei download dai siti sul telefono («Scarica un manga»).
library;

import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kagami_archive/jobs.dart';
import 'package:kagami_archive/providers.dart' show SuppliedPages;
import 'package:kagami_archive/tracking.dart';

import 'archive/device.dart';
import 'archive/page_browser.dart' show platformPageBrowser;
import 'archive/phone_check.dart';
import 'data/drive.dart';
import 'data/network.dart';
import 'data/catalog_recheck.dart' show catalogRecheckProvider;
import 'data/error_reports.dart' show ErrorReports;
import 'providers.dart';

/// La coda dei download dai siti, i suoi file nello spazio dell'app.
final archiveFilesProvider = Provider<ArchiveFiles>(
  (ref) => ArchiveFiles(ref.watch(appDirectoriesProvider).support),
);

/// Quello che la schermata «Scarica un manga» mostra: com'è la coda adesso.
class ArchiveView {
  const ArchiveView({
    this.status = const ArchiveStatus(),
    this.jobs = const [],
    this.history = const [],
    this.tracked = const [],
    this.check = const CheckSettings(),
    this.alive = false,
  });

  final ArchiveStatus status;
  final List<ArchiveJob> jobs;
  final List<ArchiveOutcome> history;
  final List<TrackedSeries> tracked;
  final CheckSettings check;

  /// Il giro tiene vivo il suo lucchetto: senza, lo stato «in corso» è
  /// quello rimasto da un processo morto a metà.
  final bool alive;

  /// Il lavoro che sta girando, se è ancora in coda.
  ArchiveJob? get current => status.state == ArchiveState.running && alive
      ? jobs.where((job) => job.id == status.jobId).firstOrNull
      : null;
}

/// Rilegge la coda dal disco ogni secondo finché qualcuno la guarda: il
/// giro la scrive da un altro motore, e non c'è un canale per saperlo prima.
class ArchiveController extends Notifier<ArchiveView> {
  Timer? _timer;
  String? _lastOutcome;

  @override
  ArchiveView build() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => unawaited(refresh()));
    ref.onDispose(() => _timer?.cancel());
    unawaited(refresh());
    return const ArchiveView();
  }

  ArchiveFiles get _files => ref.read(archiveFilesProvider);

  Future<void> refresh() async {
    final files = _files;
    final view = ArchiveView(
      status: await files.status(),
      jobs: await files.jobs(),
      history: await files.history(),
      tracked: await Tracking(files.ongoing).load(),
      check: await files.settings(),
      alive: await files.running(),
    );
    if (!ref.mounted) return;
    // Una serie finita cambia la libreria: la si rilegge, da Drive compresa.
    final latest = view.history.firstOrNull;
    final marker = latest == null ? '' : '${latest.finishedAt}';
    for (final outcome in view.history.where((outcome) => !outcome.ok && outcome.finishedAt.isAfter(ErrorReports.instance.started))) {
      ErrorReports.instance.jobFailed(outcome);
    }
    if (_lastOutcome != null && marker != _lastOutcome) {
      ref.read(driveRepositoryProvider)?.refresh();
      ref.invalidate(libraryCatalogProvider);
    }
    _lastOutcome = marker;
    state = view;
  }

  Future<void> enqueue(ArchiveJob job) async {
    await _files.enqueue(job);
    await const ArchiveScheduler().start();
    await refresh();
  }

  /// Toglie un lavoro dalla coda; se è quello che gira, lo ferma e fa
  /// ripartire la coda dal seguente.
  Future<void> remove(ArchiveJob job) async {
    final running = state.current?.id == job.id;
    if (running) await const ArchiveScheduler().stop();
    await _files.remove(job.id);
    if (running && (await _files.jobs()).isNotEmpty) {
      // Il lavoro fermato ha ancora qualche istante per chiudersi: la coda
      // riparte dopo, altrimenti WorkManager terrebbe quello vecchio.
      await Future<void>.delayed(const Duration(seconds: 2));
      await const ArchiveScheduler().start();
    }
    await refresh();
  }

  /// Fa ripartire una coda rimasta ferma, per esempio in attesa della rete.
  Future<void> resume() async {
    await const ArchiveScheduler().start();
    await refresh();
  }

  Future<void> clearHistory() async {
    await _files.clearHistory();
    await refresh();
  }

  /// Smette di seguire la serie: il telefono la dimentica e il controllo
  /// automatico, di chiunque sia, non la guarda più.
  Future<void> forget(TrackedSeries series) async {
    await Tracking(_files.ongoing).forget(series.key);
    await ref.read(unfollowedProvider.notifier).unfollow(series.key);
    await refresh();
  }

  Future<void> setCheck(CheckSettings settings) async {
    await _files.writeSettings(settings);
    await const ArchiveScheduler().apply(settings);
    await refresh();
  }

  /// Il controllo delle serie in corso adesso, qui nell'app, lo stesso del
  /// giro quotidiano: i capitoli nuovi li scarica poi la coda.
  Future<CheckReport> checkNow() async {
    final client = DriveClient(ref.read(driveAuthProvider).token, network: NetworkMonitor.instance);
    final CheckReport report;
    try {
      report = await checkFromPhone(
        _files,
        deviceEnvironment(_files, client, ref.read(appDirectoriesProvider).cache),
        browser: platformPageBrowser(),
        onProviderChanged: ref.read(catalogRecheckProvider).onChanged,
      );
    } finally {
      client.close();
    }
    if (report.queued.isNotEmpty) await const ArchiveScheduler().start();
    await refresh();
    return report;
  }

  /// Il controllo delle sole serie ferme alla verifica, con le loro pagine
  /// aperte a mano ([pages], per il link annotato in [GatedSeries.url]).
  Future<CheckReport> checkPages(Map<String, String> pages) async {
    final only = {for (final entry in await _files.gated()) if (pages.containsKey(entry.url)) entry.key};
    if (only.isEmpty) return CheckReport();
    final client = DriveClient(ref.read(driveAuthProvider).token, network: NetworkMonitor.instance);
    final CheckReport report;
    try {
      report = await checkFromPhone(
        _files,
        deviceEnvironment(_files, client, ref.read(appDirectoriesProvider).cache),
        browser: SuppliedPages(pages),
        only: only,
      );
    } finally {
      client.close();
    }
    if (report.queued.isNotEmpty || report.repaired.isNotEmpty) await const ArchiveScheduler().start();
    await refresh();
    return report;
  }
}

final archiveProvider =
    NotifierProvider.autoDispose<ArchiveController, ArchiveView>(ArchiveController.new);

/// La raccolta scelta l'ultima volta scaricando una serie (o importando
/// tanti link): la pagina di una serie nuova parte da lì. `null` è «nessuna
/// raccolta», anche come scelta fatta.
class ArchiveCollectionNotifier extends AsyncNotifier<String?> {
  static const String _key = 'archive.collection';

  @override
  Future<String?> build() async {
    final value = await ref.watch(userRepositoryProvider).readSetting(_key);
    return value == null || value.isEmpty ? null : value;
  }

  Future<void> choose(String? id) async {
    state = AsyncData(id);
    await ref.read(userRepositoryProvider).writeSetting(_key, id ?? '');
  }
}

final archiveCollectionProvider =
    AsyncNotifierProvider<ArchiveCollectionNotifier, String?>(ArchiveCollectionNotifier.new);
