/// Il lettore: senza cornice, con ripresa esatta e passaggio al capitolo
/// successivo senza tornare all'elenco.
///
/// Tre vincoli ne decidono la forma:
///   * in modalità continua le tavole stanno attaccate, senza un pixel di
///     margine fra l'una e l'altra: un capitolo è una striscia sola, non un
///     elenco di figure. Lo spazio di scorrimento si riserva dalle dimensioni
///     in `pages.json` e si corregge con quelle vere appena l'immagine è
///     decodificata, perché una stima sbagliata è esattamente ciò che apre un
///     buco fra due tavole;
///   * la striscia è fatta di fasce, non di tavole: una tavola di webtoon
///     intera sarebbe cinquanta megabyte, e la lista ne tiene vive più d'una.
///     Chi le decodifica e chi le tiene stanno in `data/page_decoder.dart` e
///     `ui/page_bands.dart`, e si decodificano solo quelle visibili e le
///     adiacenti;
///   * niente ricostruisce la striscia al ritmo dello scorrimento: la
///     posizione è un valore osservabile, e su disco arriva dopo una pausa;
///   * un capitolo incompleto si apre per le pagine che ci sono.
library;

import 'dart:async';
import 'dart:io';

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:kagami_archive/http.dart' show CloudflareChallenge;
import 'package:kagami_archive/providers.dart' as site show Provider;
import 'package:wakelock_plus/wakelock_plus.dart';

import '../data/drive.dart';
import '../data/library.dart';
import '../data/network.dart';
import '../data/page_decoder.dart';
import '../data/phone_tiles.dart';
import '../data/reader_probe.dart';
import '../data/reader_settings.dart';
import '../data/site_stream.dart';
import '../data/user_repository.dart';
import '../format/malf.dart';
import '../format/reading.dart';
import '../l10n.dart';
import '../providers.dart';
import '../providers_stream.dart';
import 'page_bands.dart';
import 'reader_logic.dart';
import 'reader_offline.dart';
import 'reader_metrics.dart';
import 'reader_stream.dart';
import 'theme.dart';
import 'drive_ui.dart' show retryOffline;
import 'widgets/kit.dart';

part 'reader_view.dart';
part 'reader_pages.dart';
part 'reader_controls.dart';
part 'reader_sheets.dart';

/// Ogni quanto la posizione arriva su disco.
///
/// Scorrendo, la posizione cambia a ogni fotogramma. Scriverla subito voleva
/// dire due scritture ogni sette decimi di secondo e, peggio, rifare la
/// fotografia dello stato: la libreria sotto il lettore si riordinava da capo
/// mentre si leggeva. Ora la riga va giù dopo una pausa, e la fotografia si
/// rifà una volta sola quando si esce.
const Duration _progressDelay = Duration(milliseconds: 1500);

/// Quanto aspettano le impostazioni del lettore prima di andare su disco.
const Duration _settingsDelay = Duration(milliseconds: 600);

/// Quanta memoria può occupare il magazzino delle fasce, in schermate.
///
/// Il conto è sulle dimensioni dello schermo perché è lo schermo a dire
/// quanto pesa una schermata: tenerne una decina vuol dire poter tornare
/// indietro di qualche tavola senza ridecodificare niente, e non dipende
/// dall'altezza delle tavole del webtoon di turno.
const int _bandBudgetScreens = 6;

/// Quanto di un capitolo basta perché sia finito. L'ultima tavola è spesso una
/// nota dell'autore che nessuno scorre: aspettarla vorrebbe dire lasciare
/// mezza libreria segnata da leggere.
const double _finishedAt = 0.9;

/// Entra in lettura con una dissolvenza: la tavola prende lo schermo senza uno
/// scorrimento laterale che somigli al voltare pagina.
Future<void> openReader(
  BuildContext context, {
  required String seriesKey,
  required String chapterId,
  int? page,
  StreamSource? stream,
}) =>
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 160),
        reverseTransitionDuration: const Duration(milliseconds: 120),
        pageBuilder: (_, _, _) => ReaderScreen(
          seriesKey: seriesKey,
          chapterId: chapterId,
          page: page,
          stream: stream,
        ),
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );

class ReaderScreen extends ConsumerStatefulWidget {
  const ReaderScreen({
    required this.seriesKey,
    required this.chapterId,
    this.page,
    this.stream,
    super.key,
  });

  final String seriesKey;
  final String chapterId;

  /// I capitoli non scaricati della serie, dal sito: lo scaricato vince
  /// sempre, e con un sito si va avanti e indietro anche fra questi.
  final StreamSource? stream;

  /// Da quale pagina aprire, quando ci si arriva da un segnalibro invece che
  /// dalla ripresa.
  final int? page;

  @override
  ConsumerState<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends ConsumerState<ReaderScreen> {
  late String _chapterId = widget.chapterId;
  ReaderSettings _settings = const ReaderSettings();
  bool _controlsVisible = false;
  bool _rotationLocked = false;
  Timer? _progressTimer;
  Timer? _settingsTimer;
  late final ReaderSettingsStore _settingsStore;

  /// Se le tavole del capitolo aperto sono davvero sul telefono, chiesto una
  /// volta per capitolo.
  String? _checked;
  Future<bool>? _arrival;

  /// La lettura dal sito di [ReaderScreen.stream]: capitoli aperti,
  /// precarico del successivo e tetto della cache.
  StreamReading? _streaming;

  /// Il capitolo di cui si stanno portando giù le tavole da Drive.
  String? _warmed;
  List<List<String>> _warmedFiles = const [];
  int _warmedFrom = 0;

  /// Le prime tavole del capitolo seguente, quando si è vicini alla fine.
  List<String> _warmedAfter = const [];

  /// Se in questa lettura si è già chiesto di segnare letti i precedenti.
  bool _offeredEarlier = false;

  /// La sessione in corso. Serve a sapere quanto tempo si è letto, che nessun
  /// conteggio di capitoli sa dire; il repository si prende all'avvio e non
  /// alla chiusura, perché in `dispose` il `ref` non è più utilizzabile e la
  /// sessione si chiude proprio lì.
  late UserRepository _repository;

  /// Chi tiene la fotografia dei dati personali. Si prende all'avvio perché
  /// in `dispose` il `ref` non è più utilizzabile, ed è lì che la posizione
  /// diventa pubblica.
  late Reading _reading;
  late ReadAhead _readAhead;

  /// Il capitolo per cui si è già avvisato il «man mano».
  String? _aheadChapter;

  /// L'ultima posizione vista, in attesa di arrivare su disco.
  ReadingSpot? _pending;
  String? _pendingChapter;
  int _pendingCount = 0;

  DateTime? _sessionStart;
  DateTime _lastActivity = DateTime.now().toUtc();
  int _pagesRead = 0;
  bool _incognito = false;

  @override
  void initState() {
    super.initState();
    _repository = ref.read(userRepositoryProvider);
    _settingsStore = ref.read(readerSettingsProvider);
    _reading = ref.read(readingProvider.notifier);
    _readAhead = ref.read(readAheadProvider.notifier);
    AutoCleanup.holding.add(widget.seriesKey);
    if (widget.stream case final source?) {
      _streaming = StreamReading(
        source,
        maxBytes: ref.read(streamCacheBytesProvider),
        mayPrefetch: () => mounted && mayPrefetchAhead(onData: ref.read(streamPrefetchOnDataProvider)),
      );
      unawaited(_streaming!.start(widget.chapterId).catchError((Object _) {}));
    }
    _loadSettings();
    _hideSystemBars();
  }

  @override
  void dispose() {
    _flushSettings();
    _flushProgress();
    _progressTimer?.cancel();
    AutoCleanup.holding.remove(widget.seriesKey);
    _reading.commitProgress();
    _closeSession();
    unawaited(_streaming?.leave(_chapterId).catchError((Object _) {}));
    PhoneTiles.instance.stop();
    // Le fasce servivano a questa lettura: fuori dal lettore nessuno le
    // guarda più, e sono la parte pesante della memoria dell'app.
    PageBandCache.instance.clear();
    unawaited(WakelockPlus.disable());
    SystemChrome.setPreferredOrientations(DeviceOrientation.values);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  Future<void> _loadSettings() async {
    final settings =
        await ref.read(readerSettingsProvider).forSeries(widget.seriesKey);
    final incognito = await ref.read(incognitoProvider.future);
    if (!mounted) return;
    setState(() {
      _settings = settings;
      _incognito = incognito;
    });
    await _applyWakelock();
  }

  /// Le impostazioni cambiano subito sullo schermo e vanno su disco dopo una
  /// pausa: uno slider ne manda decine al secondo, e ognuna erano due
  /// scritture e una chiamata al sistema mentre si trascinava il dito.
  void _saveSettings(ReaderSettings settings) {
    final awake = settings.keepAwake != _settings.keepAwake;
    setState(() => _settings = settings);
    if (awake) unawaited(_applyWakelock());
    _settingsTimer?.cancel();
    _settingsTimer = Timer(_settingsDelay, _flushSettings);
  }

  void _flushSettings() {
    if (_settingsTimer == null) return;
    _settingsTimer!.cancel();
    _settingsTimer = null;
    unawaited(_settingsStore.save(widget.seriesKey, _settings));
  }

  /// Lo schermo non deve spegnersi su una tavola lunga: leggere non conta come
  /// inattività, ma il sistema non ha modo di saperlo.
  Future<void> _applyWakelock() =>
      WakelockPlus.toggle(enable: _settings.keepAwake);

  void _hideSystemBars() =>
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersive);

  void _toggleControls() {
    setState(() => _controlsVisible = !_controlsVisible);
    if (_controlsVisible) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual,
          overlays: SystemUiOverlay.values);
    } else {
      _hideSystemBars();
    }
  }

  void _toggleRotationLock() {
    final locked = !_rotationLocked;
    setState(() => _rotationLocked = locked);
    if (!locked) {
      SystemChrome.setPreferredOrientations(DeviceOrientation.values);
      return;
    }
    final size = MediaQuery.sizeOf(context);
    SystemChrome.setPreferredOrientations(
      size.width > size.height
          ? const [
              DeviceOrientation.landscapeLeft,
              DeviceOrientation.landscapeRight,
            ]
          : const [
              DeviceOrientation.portraitUp,
              DeviceOrientation.portraitDown,
            ],
    );
  }

  /// Segna che si sta ancora leggendo. Una pausa più lunga del limite chiude
  /// la sessione e ne apre un'altra: il lettore lasciato aperto non è tempo
  /// di lettura.
  void _noteActivity() {
    final now = DateTime.now().toUtc();
    if (_sessionStart == null ||
        now.difference(_lastActivity) > sessionIdleLimit) {
      _closeSession();
      _sessionStart = now;
      _pagesRead = 0;
    }
    _lastActivity = now;
    _pagesRead++;
  }

  void _closeSession() {
    final started = _sessionStart;
    _sessionStart = null;
    if (started == null || _incognito || _pagesRead == 0) return;
    unawaited(
      _repository.logSession(
        seriesKey: widget.seriesKey,
        chapterId: _chapterId,
        startedAt: started,
        endedAt: _lastActivity,
        pagesRead: _pagesRead,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final entry = ref.watch(seriesEntryProvider(widget.seriesKey));
    final library = ref.watch(libraryProvider);
    final chapters = ref.watch(seriesChaptersProvider(widget.seriesKey)).value;
    final index = chapters?.index;
    final pages = ref.watch(pagesIndexProvider(widget.seriesKey)).value;

    if (entry == null || library == null) {
      return _ReaderMessage(context.l10n.readerSeriesUnavailable);
    }
    final pagesState = ref.watch(pagesIndexProvider(widget.seriesKey));
    if (chapters != null && pagesState is AsyncData && pages == null) {
      // Le pagine della serie stanno in `pages.json`, e di una serie di Drive
      // mai aperta non ce n'è copia: senza rete non si può impaginare niente.
      return _ReaderMessage(
        NetworkMonitor.instance.isOnline
            ? context.l10n.readerNoPagesIndex
            : context.l10n.readerSeriesOffline,
      );
    }
    if (chapters == null || index == null || pages == null) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final streaming = _streaming != null;
    final order = readingOrder(index, streaming: streaming);
    final found = chapterNeighbours(order, _chapterId);
    if (found == null) {
      return _ReaderMessage(context.l10n.readerChapterNotOnPhone);
    }
    final (:position, :chapter, :previous, :next) = found;
    if (readsFromSite(chapter, streaming: streaming)) {
      return _buildStreamed(entry, order, position, next: next, previous: previous);
    }
    final files = library.pagePaths(entry, chapter, pages, chapters);
    if (files.isEmpty) {
      return _ReaderMessage(context.l10n.readerChapterNoPages);
    }
    final tiles = library.tilePaths(entry, chapter, pages, chapters);

    _sizeBandCache(context);
    if (_warmed != chapter.id) {
      _warmedAfter = const [];
      final sources = chapterSources(files, tiles);
      RemoteFiles.instance?.rememberChapter(
        widget.seriesKey,
        chapter.id,
        [...files, ...tiles.expand((row) => row)],
      );
      final from = _resumeSpot(chapter.id, files.length).page;
      _warm(chapter.id, sources, from: from);
      _planTiles(files, tiles, pages.of(chapter.id), from: from);
    }

    return FutureBuilder<bool>(
      future: _arrived(chapter.id, files.first),
      // Finché non si sa si apre il lettore: il controllo è una stat sola, e
      // un lampo di messaggio sarebbe peggio dell'attesa.
      builder: (context, arrived) {
        if (arrived.data == false) {
          return _ReaderMessage(context.l10n.readerPagesNotOnPhone);
        }
        return _readerView(
          entry: entry,
          chapter: chapter,
          files: files,
          tiles: tiles,
          pages: pages.of(chapter.id),
          chapterNumber: position + 1,
          readable: order,
          next: next,
          previous: previous,
        );
      },
    );
  }

  /// Un capitolo che non è né sul telefono né su Drive, dal sito: le tavole
  /// arrivano in SiteChapterStore mentre si legge.
  Widget _buildStreamed(
    SeriesEntry entry,
    List<ChapterEntry> order,
    int position, {
    ChapterEntry? next,
    ChapterEntry? previous,
  }) {
    final streaming = _streaming!;
    final chapter = order[position];
    final provider = streaming.source.provider;
    _sizeBandCache(context);
    return FutureBuilder<StreamedPages>(
      future: streaming.open(chapter.id, from: (count) => _resumeSpot(chapter.id, count).page),
      builder: (context, opened) {
        if (opened.hasError) {
          final error = opened.error!;
          return _ReaderMessage(
            siteProblemText(error, provider: provider, fallback: context.l10n.readerChapterNoPages),
            onVerify: error is CloudflareChallenge && provider.browser != null
                ? () async {
                    if (!await verifySite(context, streaming.source) || !mounted) return;
                    setState(() => streaming.forget(chapter.id));
                  }
                : null,
          );
        }
        final data = opened.data;
        if (data == null) {
          return const Scaffold(
            backgroundColor: Colors.black,
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (data.files.isEmpty) {
          return _ReaderMessage(context.l10n.readerChapterNoPages);
        }
        return _readerView(
          entry: entry,
          chapter: chapter,
          files: data.files,
          tiles: const [],
          pages: data.pages,
          chapterNumber: position + 1,
          readable: order,
          next: next,
          previous: previous,
          siteProvider: provider,
          onVerifySite: provider.browser == null ? null : _verifySite,
        );
      },
    );
  }

  /// La verifica del sito chiesta da una tavola: superata, si riprovano
  /// le tavole che l'aspettavano.
  Future<void> _verifySite() async {
    if (!await verifySite(context, _streaming!.source)) return;
    PageBandCache.instance.retryFailed((error) => error is CloudflareChallenge);
  }

  Widget _readerView({
    required SeriesEntry entry,
    required ChapterEntry chapter,
    required List<String> files,
    required List<List<String>> tiles,
    required List<PageEntry> pages,
    required int chapterNumber,
    required List<ChapterEntry> readable,
    ChapterEntry? next,
    ChapterEntry? previous,
    site.Provider? siteProvider,
    Future<void> Function()? onVerifySite,
  }) =>
      Scaffold(
          backgroundColor: switch (_settings.background) {
            ReaderBackground.black => Colors.black,
            ReaderBackground.grey => const Color(0xFF222226),
            ReaderBackground.white => Colors.white,
          },
          body: Stack(
            children: [
              _ChapterView(
                // Cambiando capitolo lo scorrimento va rifatto da zero.
                key: ValueKey(chapter.id),
                files: files,
                tiles: tiles,
                pages: pages,
                siteProvider: siteProvider,
                onVerifySite: onVerifySite,
                settings: _settings,
                initialSpot: _resumeSpot(chapter.id, files.length),
                controlsVisible: _controlsVisible,
                rotationLocked: _rotationLocked,
                chapterLabel: chapter.label(),
                chapterNumber: chapterNumber,
                chapterCount: readable.length,
                seriesTitle: entry.title,
                onToggleControls: _toggleControls,
                onToggleRotation: _toggleRotationLock,
                onSettings: _saveSettings,
                onClose: () => Navigator.of(context).pop(),
                onSpot: (spot, {required turned}) {
                  _remember(chapter.id, spot, files.length, turned: turned);
                  _streaming?.onPage(chapter.id, page: spot.page, count: files.length, next: next);
                },
                onFinished: () => _finish(chapter.id, next?.id),
                onNext: next == null ? null : () => _go(next.id),
                onPrevious: previous == null ? null : () => _go(previous.id),
                onBookmark: _bookmark,
                onShowBookmarks: () => _showBookmarks(context, readable),
                onShowChapters: () => _showChapters(context, readable),
                nextLabel: next?.label(),
              ),
              // Il velo sta sopra la tavola e sotto i comandi: attenua la
              // lettura, non l'interfaccia.
              if (_settings.brightness < 1)
                Positioned.fill(
                  child: IgnorePointer(
                    child: ColoredBox(
                      color: Colors.black.withValues(
                        alpha: 1 - _settings.brightness,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );

  /// Un capitolo può stare nell'indice e non sul telefono: gli indici pesano
  /// qualche centinaio di kilobyte e arrivano per primi, le tavole sono
  /// gigabyte e arrivano dopo. Si guarda la prima tavola: se manca quella
  /// manca il capitolo, e dirlo una volta vale più di sessanta riquadri vuoti.
  Future<bool> _arrived(String chapterId, String first) {
    if (_checked != chapterId) {
      _checked = chapterId;
      _arrival = pagesArrived(first);
    }
    return _arrival!;
  }

  /// Le tavole di Drive del capitolo aperto, nell'ordine del capitolo: una
  /// dopo l'altra, dalla prima all'ultima, qualunque cosa ci sia sullo
  /// schermo. Scaricare per prima la tavola sotto il dito sembrava più
  /// svelto e riempiva il capitolo a buchi, con decine di download iniziati
  /// e abbandonati da chi scorreva veloce. L'unica eccezione è la ripresa a
  /// metà capitolo: si parte dalla tavola dove si era rimasti, perché le
  /// venti prima non si guarderanno.
  void _warm(
    String chapterId,
    List<List<String>> sources, {
    int from = 0,
    List<String> after = const [],
  }) {
    if (_warmed == chapterId && after.isEmpty && from == _warmedFrom) return;
    _warmed = chapterId;
    _warmedFiles = sources;
    _warmedFrom = from;
    final ordered = warmOrder(sources, from: from, after: after).where(isRemote);
    if (ordered.isNotEmpty) RemoteFiles.instance?.warm(ordered);
  }

  /// Le tavole alte che l'archivio non ha tagliato si fanno tagliare al
  /// telefono, dalla tavola da cui si riprende in avanti: le altre hanno già
  /// le loro tessere, o sono basse abbastanza da leggersi intere.
  void _planTiles(
    List<String> files,
    List<List<String>> tiles,
    List<PageEntry> pages, {
    required int from,
  }) {
    if (!PageDecoder.instance.canDecodeRegions) return;
    final (files: tall, :start) = tallPages(files, tiles, pages, from: from);
    if (tall.isEmpty) {
      PhoneTiles.instance.stop();
      return;
    }
    unawaited(
      PhoneTiles.instance.plan(
        tall,
        from: start,
        bandHeight: pageBandHeight,
        targetWidth: (MediaQuery.sizeOf(context).width *
                MediaQuery.devicePixelRatioOf(context))
            .round(),
      ),
    );
  }

  ReadingSpot _resumeSpot(String chapterId, int pageCount) => resumeSpot(
        pageCount: pageCount,
        requestedPage: chapterId == widget.chapterId ? widget.page : null,
        progress: _reading.peek(widget.seriesKey).positions[chapterId],
      );

  /// Il magazzino delle fasce, dimensionato sullo schermo di questo telefono.
  void _sizeBandCache(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final ratio = MediaQuery.devicePixelRatioOf(context);
    final screen = (size.width * ratio * size.height * ratio * 4).round();
    PageBandCache.instance.budgetBytes = screen * _bandBudgetScreens;
  }

  /// Dove si è arrivati.
  ///
  /// La riga su disco aspetta una pausa; la fotografia in memoria aspetta
  /// l'uscita dal lettore. Pubblicarla a ogni movimento voleva dire
  /// ricalcolare segnali, filtri e ordinamenti di tutta la libreria — che sta
  /// ancora montata sotto il lettore — al ritmo dello scorrimento.
  void _remember(
    String chapterId,
    ReadingSpot spot,
    int pageCount, {
    required bool turned,
  }) {
    if (turned) _noteActivity();
    if (_incognito) return;
    _pending = spot;
    _pendingChapter = chapterId;
    _pendingCount = pageCount;
    _progressTimer?.cancel();
    _progressTimer = Timer(_progressDelay, _flushProgress);
  }

  void _flushProgress() {
    final spot = _pending;
    final chapterId = _pendingChapter;
    if (spot == null || chapterId == null) return;
    _progressTimer?.cancel();
    // Scritta una volta, non si riscrive: uscendo dal lettore si ripassa di
    // qui, e la stessa riga due volte è una scrittura per niente.
    _pending = null;
    final opened = chapterId != _aheadChapter;
    _aheadChapter = chapterId;
    unawaited(
      _reading.noteProgress(
        widget.seriesKey,
        chapterId: chapterId,
        page: spot.page,
        offset: spot.fraction,
        pageCount: _pendingCount,
      ),
    );
    if (opened) _readAhead.nudge();
  }

  /// Fine del capitolo: si segna letto e si precarica l'inizio del seguente,
  /// perché il gesto che arriva dopo è quasi sempre "avanti".
  void _finish(String chapterId, String? nextId) {
    if (!_incognito) {
      unawaited(_reading
          .noteChapterRead(widget.seriesKey, chapterId)
          .then((_) => _readAhead.nudge()));
      unawaited(_offerEarlier(chapterId));
    }
    if (nextId != null) _preload(nextId);
  }

  /// Finito un capitolo con dei precedenti ancora da leggere, chiede se
  /// segnarli letti. Una volta per lettura: chi ha detto di no al 21 non
  /// vuole sentirselo richiedere al 22.
  Future<void> _offerEarlier(String chapterId) async {
    if (_offeredEarlier) return;
    final chapters =
        ref.read(seriesChaptersProvider(widget.seriesKey)).value?.index.chapters;
    if (chapters == null) return;
    final earlier = unreadBefore(
      chapters,
      chapterId,
      _reading.peek(widget.seriesKey).readChapters,
    );
    if (earlier.isEmpty) return;
    _offeredEarlier = true;
    final chapter = chapters.firstWhere((row) => row.id == chapterId);
    final l10n = context.l10n;
    final sure = await showKagamiSheet<bool>(
      context,
      title: l10n.readerMarkEarlierTitle,
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.readerMarkEarlierBody(earlier.length, chapter.label()),
              style: KagamiType.body(13.5,
                  height: 1.5, color: context.tokens.muted),
            ),
            const SizedBox(height: 20),
            KButton(
              label: l10n.readerMarkEarlierConfirm(earlier.length),
              icon: LucideIcons.checkCheck,
              expand: true,
              onPressed: () => Navigator.of(context).pop(true),
            ),
            const SizedBox(height: 10),
            KGhostButton(
              label: l10n.readerMarkEarlierDecline,
              expand: true,
              onPressed: () => Navigator.of(context).pop(false),
            ),
          ],
        ),
      ),
    );
    if (sure != true) return;
    await _reading.noteChaptersRead(widget.seriesKey, earlier, estimated: true);
  }

  /// Le prime fasce del capitolo seguente, non le prime tavole: di una
  /// tavola di webtoon serve l'inizio, ed è anche tutto quello che si vedrà
  /// prima che ne arrivi il resto.
  void _preload(String chapterId) {
    final entry = ref.read(seriesEntryProvider(widget.seriesKey));
    final library = ref.read(libraryProvider);
    final chapters = ref.read(seriesChaptersProvider(widget.seriesKey)).value;
    final pages = ref.read(pagesIndexProvider(widget.seriesKey)).value;
    if (entry == null || library == null || chapters == null || pages == null) {
      return;
    }
    final chapter = chapters.index.chapters
        .firstWhereOrNull((row) => row.id == chapterId);
    if (chapter == null) return;
    final files = library.pagePaths(entry, chapter, pages, chapters);
    if (files.isEmpty) return;
    final tiles = library.tilePaths(entry, chapter, pages, chapters);
    // Da Drive, del capitolo seguente si portano giù i primi file: quelli
    // che servono a non aspettare voltando capitolo.
    _warmedAfter = chapterSources(files, tiles)
        .expand((row) => row)
        .take(6)
        .toList(growable: false);
    _warm(_chapterId, _warmedFiles, from: _warmedFrom, after: _warmedAfter);
    final strip = ChapterStrip(
      pageShapes(pages.of(chapter.id), files.length, tiles),
      bandHeight: PageDecoder.instance.canDecodeRegions
          ? pageBandHeight
          : wholePageBand,
    );
    final width = (MediaQuery.sizeOf(context).width *
            MediaQuery.devicePixelRatioOf(context))
        .round();
    // Più o meno una schermata: sei fasce, o due tavole dove non si taglia.
    final ahead = PageDecoder.instance.canDecodeRegions ? 6 : 2;
    for (var position = 0;
        position < strip.length && position < ahead;
        position++) {
      final band = strip.bands[position];
      PageBandCache.instance.prefetch(
        BandKey(
          path: files[band.page],
          top: band.height <= 0 ? 0 : band.top,
          height: band.height,
          width: width,
          tile: band.tile == null ? null : tiles[band.page][band.tile!],
          whole: band.whole,
        ),
      );
    }
  }

  void _go(String chapterId) {
    unawaited(_streaming?.leave(_chapterId, to: chapterId).catchError((Object _) {}));
    _flushProgress();
    _progressTimer?.cancel();
    _pending = null;
    _pendingChapter = null;
    setState(() => _chapterId = chapterId);
  }

  Future<void> _bookmark(int page) async {
    await _repository.addBookmark(
      seriesKey: widget.seriesKey,
      chapterId: _chapterId,
      page: page,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.readerBookmarkAdded(page + 1))),
    );
  }

  /// L'elenco dei capitoli senza uscire dal lettore: è il gesto con cui si
  /// torna indietro di tre capitoli, e passare dalla scheda serie per farlo
  /// significa perdere il posto.
  Future<void> _showChapters(
    BuildContext context,
    List<ChapterEntry> readable,
  ) =>
      showKagamiSheet<void>(
        context,
        title: context.l10n.readerChapters,
        scrollable: true,
        builder: (context) => _ChaptersSheet(
          chapters: readable,
          // Letto al momento e non osservato: il lettore non deve ricostruirsi
          // ogni volta che un capitolo cambia stato sotto di lui.
          read: _reading.peek(widget.seriesKey).readChapters,
          currentId: _chapterId,
          onPick: (id) {
            Navigator.of(context).pop();
            _go(id);
          },
        ),
      );

  Future<void> _showBookmarks(
    BuildContext context,
    List<ChapterEntry> readable,
  ) async {
    final bookmarks = await _repository.bookmarks(widget.seriesKey);
    if (!context.mounted) return;
    await showKagamiSheet<void>(
      context,
      title: context.l10n.readerBookmarks,
      scrollable: true,
      builder: (context) => bookmarks.isEmpty
          ? KEmpty(
              icon: LucideIcons.bookmark,
              compact: true,
              title: context.l10n.readerNoBookmarks,
              message: context.l10n.readerNoBookmarksHint,
            )
          : ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 20),
              children: [
                for (final bookmark in bookmarks)
                  KTile(
                    icon: LucideIcons.bookmark,
                    title: readable
                            .firstWhereOrNull(
                              (row) => row.id == bookmark.chapterId,
                            )
                            ?.label() ??
                        bookmark.chapterId,
                    subtitle: context.l10n.readerBookmarkPage(bookmark.page + 1),
                    trailing: IconButton(
                      tooltip: context.l10n.readerBookmarkRemove,
                      icon: const Icon(LucideIcons.trash2, size: 17),
                      onPressed: () async {
                        await _repository.deleteBookmark(bookmark.id);
                        if (context.mounted) Navigator.of(context).pop();
                      },
                    ),
                    onTap: () {
                      Navigator.of(context).pop();
                      _go(bookmark.chapterId);
                    },
                  ),
              ],
            ),
    );
  }
}
