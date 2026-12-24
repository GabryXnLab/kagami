/// Lo scaricamento «man mano» davanti al lettore.
library;

import 'dart:async';
import 'dart:io';

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kagami_archive/http.dart';
import 'package:kagami_archive/jobs.dart';
import 'package:kagami_archive/remote.dart';
import 'package:kagami_archive/tracking.dart';

import 'archive/device.dart';
import 'data/auto_cleanup.dart';
import 'data/read_ahead.dart';
import 'data/catalog_sync.dart' show catalogProvider;
import 'data/user_sites.dart' show engineForSite, serverSitesProvider;
import 'providers.dart';

/// Le serie scaricate «man mano»: a ogni stato di lettura pubblicato —
/// uscendo dal lettore —, a ogni capitolo aperto o finito ([nudge]) e a ogni
/// libreria riletta si guarda se davanti al
/// lettore mancano capitoli, e si mettono in coda. Vive accanto alla shell,
/// come [arrivalsProvider], perché si legge da ogni destinazione.
///
/// Le serie le segue chi le scarica: la coda del telefono o il server
/// collegato. Il server non sa cosa si legge, quindi anche per le sue i
/// capitoli li chiede l'app: quelli che l'indice conosce in coda sul server
/// (`POST /v2/jobs` con `ahead` e `automatic`), quelli nuovi del sito con
/// `PUT /v2/ongoing/{key}`, che li fa cercare a lui.
///
/// Finché i capitoli chiesti non sono arrivati si torna a guardare la coda,
/// con l'app in primo piano: nessun altro lo fa, se la schermata «Scarica un
/// manga» è chiusa, e senza si vedrebbero solo alla prossima uscita dal
/// lettore.
class ReadAhead extends Notifier<void> {
  ReadAhead({this.followEvery = const Duration(seconds: 15)});

  /// Ogni quanto si ripassa mentre si aspetta un capitolo.
  final Duration followEvery;

  Future<void> _work = Future.value();
  Timer? _soon;
  Timer? _follow;

  /// L'ultima volta che si è chiesto qualcosa a chi scarica: per un po' il
  /// lavoro può non essere ancora in coda (il controllo del sito, sul
  /// server, lo mette dopo).
  DateTime? _askedAt;

  /// L'ultimo download finito visto qui, dal telefono e dal server, con i
  /// capitoli già pronti del lavoro in corso ([_progress]): uno più recente
  /// vuol dire capitoli che la libreria in memoria non conosce ancora, e che
  /// altrimenti si rimetterebbero in coda o non si potrebbero aprire.
  String? _seenLocal;
  String? _seenServer;
  bool _serverPending = false;

  /// Il controllo sul sito per una serie arrivata in fondo: non a ogni
  /// uscita dal lettore, che in fondo alla serie sono tutte uguali.
  static const Duration _recheck = Duration(hours: 6);

  static const Duration _askedWindow = Duration(minutes: 2);

  @override
  void build() {
    ref.listen(readingProvider, (_, _) => _schedule());
    ref.listen(libraryCatalogProvider, (_, _) => _schedule());
    ref.listen(readAheadWindowProvider, (_, _) => _schedule());
    // Tornando in primo piano la libreria non sempre si rilegge: il giro
    // fermato in background riparte da qui.
    final lifecycle = AppLifecycleListener(onResume: _schedule);
    ref.onDispose(() {
      _soon?.cancel();
      _follow?.cancel();
      lifecycle.dispose();
    });
  }

  /// Ancora lavoro in arrivo: si ripassa fra poco. In background no, per non
  /// tenere sveglia la radio; al ritorno ci pensa [build].
  void _followUp(bool pending) {
    _follow?.cancel();
    final asked = _askedAt != null && DateTime.now().difference(_askedAt!) < _askedWindow;
    if (!pending && !asked) return;
    if (WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) return;
    _follow = Timer(followEvery, _schedule);
  }

  /// Il lettore ha aperto o finito un capitolo. Dentro il lettore lo stato
  /// non si pubblica ([Reading.noteProgress]), quindi [build] non lo sente:
  /// senza questo i capitoli davanti partivano solo all'uscita.
  void nudge() => _schedule();

  /// Pubblicare lo stato e rileggere la libreria arrivano spesso insieme.
  void _schedule() {
    _soon?.cancel();
    _soon = Timer(const Duration(seconds: 2), () {
      _work = _work.then((_) => _plan()).catchError((Object _) {});
    });
  }

  /// Il catalogo è più vecchio dell'ultimo download finito: lo si rilegge,
  /// e il catalogo nuovo fa ripartire il giro.
  bool _stale(String? latest, String? seen) {
    if (seen == null || latest == null || latest == seen) return false;
    ref.read(driveRepositoryProvider)?.refresh();
    ref.invalidate(libraryCatalogProvider);
    return true;
  }

  /// Cosa manca davanti al lettore per la serie [key], con [pending]
  /// capitoli già in coda; `null` se la libreria non la conosce ancora.
  Future<AheadPlan?> _planOf(String key, int window, Set<String> pending) async {
    final catalog = ref.read(libraryCatalogProvider).value;
    final library = ref.read(libraryProvider);
    final reading = ref.read(readingProvider).value;
    if (catalog == null || library == null || reading == null) return null;
    // La pulizia automatica toglie i capitoli da leggere di una serie
    // lasciata: rimetterli in coda vorrebbe dire scaricarli e toglierli a
    // ogni giro. Si riprende quando si torna a leggerla.
    final cleanup = ref.read(autoCleanupSettingsProvider).value;
    final activity = ref.read(seriesActivityProvider).value;
    if (cleanup != null && activity != null && idleForReadAhead(
          cleanup,
          activity[key],
          DateTime.now(),
          excluded: reading.traitsOf(key).keepChapters,
        )) {
      return null;
    }
    final row = catalog.index.series.firstWhereOrNull((row) => row.key == key);
    if (row == null) return null;
    final chapters = await library.loadSeries(row, catalog.holders[key] ?? const []);
    if (chapters == null) return null;
    return planAhead(
      chapters: chapters.index.chapters,
      // Anche quello scritto in silenzio dal lettore ancora aperto.
      state: ref.read(readingProvider.notifier).peek(key),
      pending: pending,
      window: window,
    );
  }

  /// Un capitolo conta in `done` quando gli indici lo elencano già
  /// (`Archiver.download`): leggibile anche se il lavoro ne ha altri.
  static String _progress(ArchiveOutcome? last, ArchiveStatus status) =>
      '${last?.finishedAt.toIso8601String()} ${status.jobId} ${status.done}';

  static bool _due(DateTime? checked) => checked == null || DateTime.now().difference(checked) > _recheck;

  /// «Man mano» lo fa tutto chi l'utente ha scelto ([archiveEngineProvider]):
  /// le serie seguite dall'altro restano ferme finché non si torna a lui.
  /// Fanno eccezione i siti degli utenti che il server non sa usare
  /// ([engineForSite]): le loro serie le scarica il telefono, e lo segue lui.
  Future<void> _plan() async {
    final window = await ref.read(readAheadWindowProvider.future);
    if (ref.read(archiveEngineProvider) == ArchiveEngine.server) {
      await _planServer(window);
      final sites = await ref.read(serverSitesProvider.future);
      final phoneSerial = ref.read(catalogProvider).serial;
      await _planPhone(
        window,
        only: (entry) =>
            engineForSite(ArchiveEngine.server, entry.provider, server: sites, phoneCatalogSerial: phoneSerial) ==
            ArchiveEngine.phone,
      );
    } else {
      await _planPhone(window);
    }
  }

  Future<void> _planServer(int window) async {
    final link = ref.read(serverLinkProvider).value;
    if (link == null) return;
    final client = serverClient(ref, link);
    var pending = false;
    try {
      final smart = [for (final series in await client.ongoing()) if (series.ahead != null) series];
      if (smart.isEmpty) return;
      final sites = (await client.info()).check.sites;
      final broken = {for (final MapEntry(:key, :value) in sites.entries) if (value.broken) key};
      final queue = await client.queue();
      final urls = {for (final series in smart) series.url};
      pending = queue.jobs.any((job) => urls.contains(job.url));
      final seen = _seenServer;
      _seenServer = _progress(queue.history.firstOrNull, queue.status);
      if (_stale(_seenServer, seen)) return;
      for (final series in smart) {
        if (aheadHeldBack(key: series.key, problem: series.problem, brokenSites: broken)) continue;
        final same = [for (final job in queue.jobs) if (job.url == series.url) job];
        if (same.any((job) => job.ids == null)) continue;
        final plan = await _planOf(series.key, window, {for (final job in same) ...?job.ids});
        if (plan == null) continue;
        if (plan.enqueue.isNotEmpty) {
          await client.enqueue(
            url: series.url,
            title: series.title,
            ids: plan.enqueue.toSet(),
            ahead: window,
            automatic: true,
          );
          _askedAt = DateTime.now();
        }
        if (plan.wanted != series.wanted) {
          await client.want(series.key, plan.wanted);
          if (plan.wanted > 0) _askedAt = DateTime.now();
        }
      }
    } on ServerException {
      // Server spento, account non ammesso, versione vecchia: ci si riprova
      // alla prossima uscita dal lettore.
    } on IOException {
      // Lo stesso, senza rete.
    } finally {
      client.close();
      _serverPending = pending;
      _followUp(pending);
    }
  }

  /// Con [only] solo le serie che lo accettano; il ripasso resta acceso anche
  /// se lo voleva il giro del server appena fatto.
  Future<void> _planPhone(int window, {bool Function(TrackedSeries entry)? only}) async {
    final files = ref.read(archiveFilesProvider);
    final tracking = Tracking(files.ongoing);
    final smart = [
      for (final entry in await tracking.load())
        if (entry.ahead != null && (only?.call(entry) ?? true)) entry
    ];
    if (smart.isEmpty) return;
    final jobs = await files.jobs();
    final urls = {for (final entry in smart) entry.url};
    _followUp(jobs.any((job) => urls.contains(job.url)) || (only != null && _serverPending));
    final seen = _seenLocal;
    _seenLocal = _progress((await files.history()).firstOrNull, await files.status());
    if (_stale(_seenLocal, seen)) return;
    var queued = false;
    final check = <String>{};
    final health = await files.health.load();
    final broken = {for (final MapEntry(:key, :value) in health.entries) if (value.broken) key};
    for (final entry in smart) {
      if (aheadHeldBack(key: entry.key, problem: entry.problem, brokenSites: broken)) continue;
      final same = [for (final job in jobs) if (job.url == entry.url) job];
      // Una serie che scende per intero, o da un capitolo in poi, porta già
      // tutto quello che si potrebbe chiedere.
      if (same.any((job) => job.ids == null)) continue;
      final plan = await _planOf(entry.key, window, {for (final job in same) ...?job.ids});
      if (plan == null) continue;
      if (plan.enqueue.isNotEmpty) {
        await files.enqueue(ArchiveJob(
          id: 'ahead-${entry.key}-${DateTime.now().millisecondsSinceEpoch}',
          url: entry.url,
          title: entry.title,
          target: entry.target,
          ids: plan.enqueue.toSet(),
          automatic: true,
          ahead: window,
        ));
        queued = true;
        _askedAt = DateTime.now();
        _followUp(true);
      }
      await tracking.want(entry.key, plan.wanted);
      if (plan.wanted > 0 && _due(entry.checkedAt)) check.add(entry.key);
    }
    if (check.isNotEmpty) {
      try {
        final report = await tracking.check(
          files,
          (provider) => SiteHttp(provider.allowedHost, publicOnly: !provider.builtIn),
          only: check,
          skip: ref.read(unfollowedProvider).value ?? const {},
        );
        if (report.queued.isNotEmpty) queued = true;
      } on ProviderOffline {
        // Lo rifà il controllo quotidiano, o la prossima uscita dal lettore.
      }
    }
    if (queued) await const ArchiveScheduler().start();
  }
}

final readAheadProvider = NotifierProvider<ReadAhead, void>(ReadAhead.new);

/// Quanti capitoli tenere pronti davanti al lettore, per tutte le serie man
/// mano: vale anche per quelle già seguite, che ne avevano chiesti altri.
class ReadAheadWindowNotifier extends AsyncNotifier<int> {
  static const String _key = 'archive.ahead';

  /// Lo stesso limite del server (`ahead`, `docs/server-api.md`).
  static const int max = 50;

  @override
  Future<int> build() async {
    final value = int.tryParse(await ref.watch(userRepositoryProvider).readSetting(_key) ?? '');
    return value == null ? readAheadWindow : value.clamp(1, max);
  }

  Future<void> change(int window) async {
    state = AsyncData(window);
    await ref.read(userRepositoryProvider).writeSetting(_key, '$window');
  }
}

final readAheadWindowProvider =
    AsyncNotifierProvider<ReadAheadWindowNotifier, int>(ReadAheadWindowNotifier.new);
