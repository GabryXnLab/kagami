/// Lettore: il capitolo aperto, a striscia o a pagine.
part of 'reader_screen.dart';

/// Un capitolo, nella modalità scelta per la serie.
class _ChapterView extends StatefulWidget {
  const _ChapterView({
    required this.files,
    required this.tiles,
    required this.pages,
    required this.settings,
    this.siteProvider,
    this.onVerifySite,
    required this.initialSpot,
    required this.controlsVisible,
    required this.rotationLocked,
    required this.chapterLabel,
    required this.chapterNumber,
    required this.chapterCount,
    required this.seriesTitle,
    required this.onToggleControls,
    required this.onToggleRotation,
    required this.onSettings,
    required this.onClose,
    required this.onSpot,
    required this.onFinished,
    required this.onNext,
    required this.onPrevious,
    required this.onBookmark,
    required this.onShowBookmarks,
    required this.onShowChapters,
    required this.nextLabel,
    super.key,
  });

  final List<String> files;

  /// Le tessere di ogni tavola, vuote dove non ce ne sono.
  final List<List<String>> tiles;
  final List<PageEntry> pages;

  /// Il sito delle tavole `site:`, per dire il suo nome sopra un suo errore.
  final site.Provider? siteProvider;

  /// Apre la verifica anti-bot del sito, se ne ha una: il gesto sotto una
  /// tavola che il sito ha rifiutato per quello.
  final Future<void> Function()? onVerifySite;
  final ReaderSettings settings;

  /// Da dove riprendere: la tavola e quanto se n'era già scorso.
  final ReadingSpot initialSpot;
  final bool controlsVisible;
  final bool rotationLocked;
  final String chapterLabel;
  final int chapterNumber;
  final int chapterCount;
  final String seriesTitle;
  final VoidCallback onToggleControls;
  final VoidCallback onToggleRotation;
  final ValueChanged<ReaderSettings> onSettings;
  final VoidCallback onClose;

  /// Dove si è arrivati. `turned` distingue l'aver cambiato tavola
  /// dall'essersi mossi dentro la stessa: la prima cosa conta come una pagina
  /// letta, la seconda no.
  final void Function(ReadingSpot spot, {required bool turned}) onSpot;
  final VoidCallback onFinished;
  final VoidCallback? onNext;
  final VoidCallback? onPrevious;
  final ValueChanged<int> onBookmark;
  final VoidCallback onShowBookmarks;
  final VoidCallback onShowChapters;
  final String? nextLabel;

  @override
  State<_ChapterView> createState() => _ChapterViewState();
}

class _ChapterViewState extends State<_ChapterView>
    with SingleTickerProviderStateMixin {
  final TransformationController _zoom = TransformationController();
  final FocusNode _keyboard = FocusNode();

  /// La striscia in fasce: la geometria della lettura continua. I rapporti
  /// misurati hanno la precedenza su quelli dichiarati, ed è ciò che la tiene
  /// senza giunture anche quando `pages.json` è vecchio o incompleto.
  late final ChapterStrip _strip = ChapterStrip(
    _shapes(),
    // Senza ritagli non si taglia: chiedere un pezzo costerebbe comunque
    // decodificare tutto, e allora tanto vale una tavola sola.
    bandHeight: PageDecoder.instance.canDecodeRegions
        ? pageBandHeight
        : wholePageBand,
  );

  /// La stessa striscia senza tagli: nella lettura a pagine una tavola sta
  /// tutta nello schermo, quindi la si chiede intera e ridotta a quanto si
  /// vede — che è sempre molto meno di com'è.
  late final ChapterStrip _whole =
      ChapterStrip(_shapes(), bandHeight: wholePageBand, useTiles: false);

  final Map<int, double> _pending = {};
  bool _flushing = false;

  /// Dove si è arrivati. È un valore osservabile e non uno stato del widget
  /// perché cambia a ogni fotogramma di scorrimento: ricostruire la lista per
  /// aggiornare un numero di pagina è esattamente ciò che fa scattare la
  /// lettura.
  final ValueNotifier<ReadingSpot> _spot =
      ValueNotifier(const ReadingSpot(0, 0));
  final ValueNotifier<bool> _atTop = ValueNotifier(true);

  /// Quale fascia senza rete porta l'avviso: una sola, la prima.
  final OfflineRegistry _offline = OfflineRegistry();

  ScrollController? _scroll;
  PageController? _pager;
  Ticker? _autoScroll;
  Duration _lastTick = Duration.zero;
  bool _reportedEnd = false;
  double _scale = 1;

  int get _page => _spot.value.page;

  List<PageShape> _shapes() =>
      pageShapes(widget.pages, widget.files.length, widget.tiles);

  @override
  void initState() {
    super.initState();
    _spot.value = widget.initialSpot;
  }

  @override
  void didUpdateWidget(_ChapterView old) {
    super.didUpdateWidget(old);
    if (old.settings.autoScroll != widget.settings.autoScroll ||
        old.settings.mode != widget.settings.mode) {
      _syncAutoScroll();
    }
  }

  @override
  void dispose() {
    _autoScroll?.dispose();
    _zoom.dispose();
    _keyboard.dispose();
    _scroll?.dispose();
    _pager?.dispose();
    _spot.dispose();
    _atTop.dispose();
    _offline.dispose();
    super.dispose();
  }

  bool get _continuous => widget.settings.mode == ReaderMode.continuous;

  /// Due tavole affiancate solo quando lo schermo è più largo che alto: in
  /// verticale sarebbero due francobolli.
  bool _spread(Size size) =>
      widget.settings.doublePage && !_continuous && size.width > size.height;

  List<List<int>> _pairs() => pagePairs(widget.files.length);

  /// Una fascia è stata decodificata e il suo rapporto vero è noto. Le
  /// correzioni si accumulano e si applicano a fine fotogramma: arrivano
  /// mentre la lista si costruisce, e ricostruirla da dentro la costruzione
  /// non si può.
  void _noteRatio(int band, double ratio) {
    if (!_continuous) return;
    if (!_strip.worthApplying(band, ratio, MediaQuery.sizeOf(context).width)) {
      return;
    }
    _pending[band] = ratio;
    if (_flushing) return;
    _flushing = true;
    WidgetsBinding.instance.addPostFrameCallback((_) => _applyRatios());
  }

  void _applyRatios() {
    _flushing = false;
    if (!mounted || _pending.isEmpty) return;
    final width = MediaQuery.sizeOf(context).width;
    final scroll = _scroll;
    final shift = _strip.apply(
      _pending,
      width: width,
      top: scroll != null && scroll.hasClients ? scroll.offset : 0,
    );
    _pending.clear();
    ReaderProbe.instance.noteCorrection(shift);
    setState(() {});
    if (shift.abs() < 0.5 || scroll == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!scroll.hasClients) return;
      scroll.jumpTo(
        (scroll.offset + shift).clamp(0, scroll.position.maxScrollExtent),
      );
    });
  }

  /// Dove si è arrivati, riferito a chi tiene il conto. Una posizione che non
  /// si discosta da quella di prima non è una notizia: fra due fotogrammi di
  /// scorrimento non cambia niente che valga una scrittura.
  void _reportSpot(ReadingSpot spot) {
    final previous = _spot.value;
    if (spot.near(previous)) return;
    _spot.value = spot;
    widget.onSpot(spot, turned: spot.page != previous.page);
    if (reachesEnd(spot.page, widget.files.length, finishedAt: _finishedAt)) {
      _reportEnd();
    }
  }

  void _reportPage(int page) => _reportSpot(ReadingSpot(page, 0));

  void _reportEnd() {
    if (_reportedEnd) return;
    _reportedEnd = true;
    widget.onFinished();
  }

  /// Lo scorrimento automatico: tante tavole al minuto quante ne dice
  /// l'impostazione, tradotte nell'altezza che quelle tavole occupano.
  void _syncAutoScroll() {
    _autoScroll?.dispose();
    _autoScroll = null;
    final speed = widget.settings.autoScroll;
    if (speed <= 0 || !_continuous) return;
    _lastTick = Duration.zero;
    _autoScroll = createTicker((elapsed) {
      final scroll = _scroll;
      if (scroll == null || !scroll.hasClients) return;
      final delta = elapsed - _lastTick;
      _lastTick = elapsed;
      final width = MediaQuery.sizeOf(context).width;
      final pixels = _strip.pageHeight(_page, width) *
          speed /
          60 *
          delta.inMilliseconds /
          1000;
      final target = scroll.offset + pixels;
      if (target >= scroll.position.maxScrollExtent) {
        scroll.jumpTo(scroll.position.maxScrollExtent);
        widget.onSettings(widget.settings.copyWith(autoScroll: 0));
        return;
      }
      scroll.jumpTo(target);
    })
      ..start();
  }

  void _toggleZoom(Offset focal) {
    setState(() {
      if (_scale > 1) {
        _zoom.value = Matrix4.identity();
        _scale = 1;
      } else {
        _zoom.value = Matrix4.identity()
          ..translateByDouble(-focal.dx, -focal.dy, 0, 1)
          ..scaleByDouble(2, 2, 1, 1);
        _scale = 2;
      }
    });
  }

  void _toTop() {
    final scroll = _scroll;
    if (scroll == null || !scroll.hasClients) {
      _pager?.jumpToPage(0);
      return;
    }
    scroll.animateTo(
      0,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return Stack(
      children: [
        // I tasti servono sul desktop, dove il tocco non c'è: frecce e barra
        // spaziatrice fanno quello che ci si aspetta.
        Focus(
          focusNode: _keyboard,
          autofocus: true,
          onKeyEvent: (_, event) => _onKey(event, size),
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTapUp: (details) => _onTap(details.localPosition, size),
            onDoubleTapDown: (details) => _toggleZoom(details.localPosition),
            onDoubleTap: () {},
            child: _continuous ? _buildContinuous(size) : _buildPaged(size),
          ),
        ),
        if (widget.settings.showPageNumber && !widget.controlsVisible)
          Positioned(
            right: 12,
            bottom: MediaQuery.paddingOf(context).bottom + 14,
            child: ValueListenableBuilder<ReadingSpot>(
              valueListenable: _spot,
              builder: (context, spot, _) =>
                  _PageNumber(page: spot.page, total: widget.files.length),
            ),
          ),
        // Il pulsante che riporta in cima al capitolo: su una striscia di
        // duecento tavole il gesto alternativo è scorrere all'indietro per un
        // minuto.
        if (widget.settings.showScrollTop &&
            _continuous &&
            !widget.controlsVisible)
          Positioned(
            left: 16,
            bottom: MediaQuery.paddingOf(context).bottom + 14,
            child: ValueListenableBuilder<bool>(
              valueListenable: _atTop,
              builder: (context, atTop, child) =>
                  atTop ? const SizedBox.shrink() : child!,
              child: _RoundAction(
                icon: LucideIcons.arrowUp,
                tooltip: context.l10n.readerToTop,
                onTap: _toTop,
              ),
            ),
          ),
        // L'avanzamento resta visibile anche a comandi nascosti: è una riga di
        // quattro pixel in fondo allo schermo, non un'interfaccia.
        if (widget.settings.showProgress && !widget.controlsVisible)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: IgnorePointer(
              child: ValueListenableBuilder<ReadingSpot>(
                valueListenable: _spot,
                builder: (context, spot, _) => LinearProgressIndicator(
                  value: chapterFraction(spot, widget.files.length),
                  minHeight: 3,
                  backgroundColor: Colors.white12,
                ),
              ),
            ),
          ),
        const _ProbeReadout(),
        if (widget.controlsVisible)
          ValueListenableBuilder<ReadingSpot>(
            valueListenable: _spot,
            builder: (context, spot, _) => _Controls(
              title: widget.chapterLabel,
              seriesTitle: widget.seriesTitle,
              settings: widget.settings,
              rotationLocked: widget.rotationLocked,
              page: spot.page,
              pageCount: widget.files.length,
              chapterNumber: widget.chapterNumber,
              chapterCount: widget.chapterCount,
              onSeek: (page) => _seek(page, size),
              onSettings: widget.onSettings,
              onClose: widget.onClose,
              onNext: widget.onNext,
              onPrevious: widget.onPrevious,
              onToggleRotation: widget.onToggleRotation,
              onBookmark: () => widget.onBookmark(spot.page),
              onShowBookmarks: widget.onShowBookmarks,
              onShowChapters: widget.onShowChapters,
              onToTop: _toTop,
            ),
          ),
      ],
    );
  }

  KeyEventResult _onKey(KeyEvent event, Size size) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final forward = event.logicalKey == LogicalKeyboardKey.arrowRight ||
        event.logicalKey == LogicalKeyboardKey.arrowDown ||
        event.logicalKey == LogicalKeyboardKey.space ||
        event.logicalKey == LogicalKeyboardKey.pageDown;
    final backward = event.logicalKey == LogicalKeyboardKey.arrowLeft ||
        event.logicalKey == LogicalKeyboardKey.arrowUp ||
        event.logicalKey == LogicalKeyboardKey.pageUp;
    if (!forward && !backward) return KeyEventResult.ignored;
    if (_continuous) {
      final scroll = _scroll;
      if (scroll == null || !scroll.hasClients) return KeyEventResult.ignored;
      scroll.animateTo(
        (scroll.offset + (forward ? 1 : -1) * size.height * 0.85)
            .clamp(0, scroll.position.maxScrollExtent),
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
      );
    } else {
      _turn(forward);
    }
    return KeyEventResult.handled;
  }

  /// Salto rapido: la barra di avanzamento porta dove si vuole senza
  /// attraversare le pagine in mezzo, e quindi senza decodificarle.
  void _seek(int page, Size size) {
    final target = page.clamp(0, widget.files.length - 1);
    _reportPage(target);
    if (_continuous) {
      _scroll?.jumpTo(_strip.offsetOf(ReadingSpot(target, 0), size.width));
      return;
    }
    if (_spread(size)) {
      _pager?.jumpToPage(pairOf(_pairs(), target));
      return;
    }
    _pager?.jumpToPage(target);
  }

  void _onTap(Offset position, Size size) {
    // Il terzo centrale richiama i comandi; ai lati, in paginata, si cambia
    // tavola — il gesto con cui si legge non deve spostare la mano.
    final third = size.width / 3;
    if (_continuous || (position.dx > third && position.dx < third * 2)) {
      widget.onToggleControls();
      return;
    }
    final forward = widget.settings.direction == ReaderDirection.rightToLeft
        ? position.dx < third
        : position.dx > third * 2;
    _turn(forward);
  }

  void _turn(bool forward) {
    final pager = _pager;
    if (pager == null) return;
    final current = pager.page?.round() ?? 0;
    final target = current + (forward ? 1 : -1);
    if (target < 0) {
      widget.onPrevious?.call();
      return;
    }
    final last = _spread(MediaQuery.sizeOf(context))
        ? _pairs().length
        : widget.files.length;
    if (target >= last) {
      _reportEnd();
      widget.onNext?.call();
      return;
    }
    pager.animateToPage(
      target,
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
    );
  }

  /// La striscia: tutte le fasce del capitolo una sotto l'altra, attaccate.
  ///
  /// Niente margini, niente separatori, niente riquadri — ogni fascia occupa
  /// esattamente l'altezza che le tocca alla larghezza dello schermo, quindi
  /// il bordo inferiore dell'una è il bordo superiore dell'altra e un capitolo
  /// si legge come una pagina sola.
  ///
  /// Che le fasce siano gli elementi della lista, e non le tavole, è la
  /// ragione per cui scorrere un webtoon non fa crescere la memoria: la lista
  /// costruisce e butta via quello che passa, e quello che passa è una
  /// schermata, non una tavola da cinquanta megabyte.
  Widget _buildContinuous(Size size) {
    _scroll ??= ScrollController(
      initialScrollOffset: _strip.screenOffsetOf(
        widget.initialSpot,
        size.width,
        size.height,
      ),
    );
    if (_autoScroll == null && widget.settings.autoScroll > 0) {
      // Il ticker parte solo quando c'è una lista a cui attaccarsi.
      WidgetsBinding.instance.addPostFrameCallback((_) => _syncAutoScroll());
    }
    return InteractiveViewer(
      transformationController: _zoom,
      minScale: 1,
      maxScale: 4,
      // Con scala 1 il trascinamento deve restare allo scorrimento della
      // lista, altrimenti il lettore non scorre più.
      panEnabled: _scale > 1,
      onInteractionEnd: (_) =>
          setState(() => _scale = _zoom.value.getMaxScaleOnAxis()),
      child: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          if (notification is ScrollStartNotification) {
            ReaderProbe.instance.scrolling = true;
          } else if (notification is ScrollEndNotification) {
            ReaderProbe.instance.scrolling = false;
          }
          if (notification is ScrollUpdateNotification ||
              notification is ScrollEndNotification) {
            final metrics = notification.metrics;
            _reportSpot(
              _strip.spotOnScreen(metrics.pixels, size.width, size.height),
            );
            _atTop.value = metrics.pixels <= size.height * 0.5;
            if (metrics.pixels >= metrics.maxScrollExtent - size.height * 0.15) {
              _reportEnd();
            }
          }
          return false;
        },
        child: ListView.builder(
          controller: _scroll,
          padding: EdgeInsets.zero,
          // Una schermata di margine: si decodifica la fascia che sta per
          // entrare, non tutto il capitolo.
          scrollCacheExtent: const ScrollCacheExtent.viewport(1),
          itemCount: _strip.length + 1,
          // Le altezze la lista le sa prima di costruire niente: la striscia
          // è lunga quanto tutto il capitolo anche dove nessuna tavola è
          // ancora arrivata, e un salto con la barra non costruisce — né
          // chiede — ogni fascia che sta in mezzo.
          // Le chiede dalla prima a ogni disposizione, quindi le prende dai
          // bordi già calcolati invece di rifare ogni divisione.
          itemExtentBuilder: (position, _) {
            if (position > _strip.length) return null;
            if (position == _strip.length) return _ChapterFooter.height;
            final offsets = _strip.offsets(size.width);
            return offsets[position + 1] - offsets[position];
          },
          itemBuilder: (context, position) {
            if (position == _strip.length) {
              return _ChapterFooter(
                label: widget.nextLabel,
                onNext: widget.onNext,
              );
            }
            final band = _strip.bands[position];
            final path = widget.files[band.page];
            final tile = band.tile;
            // Il nero sta sotto ogni fascia, qualunque sia lo sfondo scelto:
            // è il posto della tavola che non è ancora arrivata.
            return ColoredBox(
              color: Colors.black,
              child: PageBandView(
                path: path,
                tile: tile == null ? null : widget.tiles[band.page][tile],
                band: band,
                width: size.width,
                fit: BoxFit.fitWidth,
                alignment: Alignment.topCenter,
                onRatio: (ratio) => _noteRatio(position, ratio),
                // L'attesa si annuncia una volta per tavola: una fascia in
                // mezzo a una tavola già cominciata è solo il seguito.
                placeholder:
                    band.index == 0 ? const _PageWaiting() : const SizedBox(),
                errorBuilder: (context, error) => isNetworkFailure(error)
                    ? OfflineSlot(
                        key: ValueKey(position),
                        position: position,
                        registry: _offline,
                        child: const _OfflinePage(),
                      )
                    : _pageProblem(path, error),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildPaged(Size size) {
    final pairs = _spread(size) ? _pairs() : null;
    _pager ??= PageController(
      initialPage: pairs == null
          ? widget.initialSpot.page
          : pairOf(pairs, widget.initialSpot.page),
    );
    return PageView.builder(
      controller: _pager,
      reverse: widget.settings.direction == ReaderDirection.rightToLeft,
      // Precarica la tavola adiacente: è quella che serve fra un secondo.
      allowImplicitScrolling: true,
      itemCount: pairs?.length ?? widget.files.length,
      onPageChanged: (page) {
        _reportPage(pairs == null ? page : pairs[page].first);
        if (page == (pairs?.length ?? widget.files.length) - 1) _reportEnd();
      },
      itemBuilder: (context, position) {
        final indices = pairs == null ? [position] : pairs[position];
        return InteractiveViewer(
          transformationController: indices.contains(_page) ? _zoom : null,
          minScale: 1,
          maxScale: 4,
          onInteractionEnd: (_) =>
              setState(() => _scale = _zoom.value.getMaxScaleOnAxis()),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            // Affiancate si leggono nello stesso verso in cui si sfoglia.
            textDirection:
                widget.settings.direction == ReaderDirection.rightToLeft
                    ? TextDirection.rtl
                    : TextDirection.ltr,
            children: [
              for (final index in indices)
                Expanded(
                  child: PageBandView(
                    path: widget.files[index],
                    band: _whole.bands[index],
                    width: _pagedWidth(size, index, indices.length),
                    fit: switch (widget.settings.fit) {
                      ReaderFit.width => BoxFit.contain,
                      ReaderFit.height => BoxFit.fitHeight,
                      ReaderFit.original => BoxFit.none,
                    },
                    alignment: Alignment.center,
                    placeholder: const _PageWaiting(),
                    errorBuilder: (context, error) => isNetworkFailure(error)
                        ? const _OfflinePage(centered: true)
                        : _pageProblem(widget.files[index], error),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  double _pagedWidth(Size size, int index, int count) => pagedPageWidth(
        width: size.width,
        height: size.height,
        count: count,
        ratio: _whole.ratioOf(index),
        original: widget.settings.fit == ReaderFit.original,
      );

  /// Perché la tavola non c'è, quando non c'è: distinguere il file che non è
  /// ancora arrivato da quello che non si è potuto aprire è l'unica cosa che
  /// l'utente possa usare per capire a chi chiedere.
  Widget _pageProblem(String path, Object error) => _MissingPage(
        onVerify: isSiteAddress(path) && error is CloudflareChallenge ? widget.onVerifySite : null,
        isSiteAddress(path)
            ? siteProblemText(error, provider: widget.siteProvider)
            : isRemote(path)
            ? context.l10n.readerPageNotFromDrive
            : File(path).existsSync()
                ? context.l10n.readerPageUnreadable
                : context.l10n.readerPageNotSynced,
      );
}
