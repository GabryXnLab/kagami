/// Scheda della serie: cosa c'è, a che punto si è, e da dove si riparte.
///
/// L'ordine delle sezioni è quello delle domande: che serie è, a che punto
/// sono, di cosa parla, com'è fatta, che capitoli ci sono. Il pulsante che
/// riprende la lettura resta raggiungibile per tutta la scheda, perché è il
/// motivo per cui la scheda si apre.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:kagami_archive/model.dart' show ProviderError;
import 'package:kagami_archive/manual.dart' show manualProvider, normalizeLink;
import 'package:kagami_archive/providers.dart' as site;
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../archive/repair.dart' show repairAvailableProvider;
import '../data/auto_cleanup.dart' show shouldOfferCleanup;
import '../data/cleanup.dart';
import '../data/downloads.dart';
import '../data/library.dart';
import '../data/library_view.dart';
import '../data/read_ahead.dart' show readAheadWindow, unreadUnavailable;
import '../data/site_stream.dart' show SiteChapterStore;
import '../data/site_switch.dart';
import '../data/user_sites.dart' show siteOfKey;
import '../format/malf.dart';
import '../format/reading.dart';
import '../l10n.dart';
import '../providers.dart';
import '../providers_sources.dart' show downloadOriginProvider;
import '../providers_stream.dart';
import 'archive_flow.dart';
import 'archive_screen.dart' show ArchiveScreen;
import 'series_archive_own.dart';
import 'series_data_move.dart' show bringDataHere;
import 'series_logic.dart';
import 'archive_series.dart' show ArchiveChoice, ArchiveMode, ArchiveWhere, reachedChapterIndex;
import 'drive_ui.dart';
import 'elsewhere_section.dart';
import 'library_screen.dart' show seriesRoute;
import 'provider_switch.dart';
import 'reader_screen.dart';
import 'reader_stream.dart' show StreamSource;
import 'social_posts.dart' show SeriesSocialAction;
import 'theme.dart';
import 'widgets/cleanup_sheet.dart';
import 'widgets/collection_sheet.dart';
import 'widgets/kit.dart';
import 'widgets/origin.dart';
import 'widgets/rating_sheet.dart';
import 'widgets/reached_sheet.dart';
import 'widgets/remove_sheet.dart';
import 'widgets/series_cover.dart';

part 'series_header.dart';
part 'series_actions.dart';
part 'series_shelf.dart';
part 'series_details.dart';
part 'series_chapter_list.dart';

/// Un getter e non una costante: il testo dipende dalla lingua scelta.
Map<ShelfStatus, String> get shelfLabels {
  final l10n = currentL10n();
  return {
    ShelfStatus.none: l10n.seriesShelfNone,
    ShelfStatus.planned: l10n.seriesShelfPlanned,
    ShelfStatus.reading: l10n.seriesShelfReading,
    ShelfStatus.paused: l10n.seriesShelfPaused,
    ShelfStatus.completed: l10n.seriesShelfCompleted,
    ShelfStatus.dropped: l10n.seriesShelfDropped,
  };
}

const Map<ShelfStatus, IconData> shelfIcons = {
  ShelfStatus.none: LucideIcons.circleDashed,
  ShelfStatus.planned: LucideIcons.clock,
  ShelfStatus.reading: LucideIcons.bookOpen,
  ShelfStatus.paused: LucideIcons.pause,
  ShelfStatus.completed: LucideIcons.circleCheck,
  ShelfStatus.dropped: LucideIcons.circleX,
};

Map<ReleaseStatus, String> get releaseLabels {
  final l10n = currentL10n();
  return {
    ReleaseStatus.ongoing: l10n.seriesReleaseOngoing,
    ReleaseStatus.completed: l10n.seriesReleaseCompleted,
    ReleaseStatus.hiatus: l10n.seriesReleaseHiatus,
    ReleaseStatus.cancelled: l10n.seriesReleaseCancelled,
    ReleaseStatus.unknown: l10n.seriesReleaseUnknown,
  };
}

class SeriesScreen extends ConsumerStatefulWidget {
  const SeriesScreen({required this.seriesKey, super.key});

  final String seriesKey;

  @override
  ConsumerState<SeriesScreen> createState() => _SeriesScreenState();
}

class _SeriesScreenState extends ConsumerState<SeriesScreen> {
  /// I capitoli più recenti in cima: su una serie in corso è lì che si guarda.
  bool _newestFirst = true;
  bool _onlyUnread = false;
  bool _onlyDownloaded = false;
  String _chapterQuery = '';

  /// Il blocco di capitoli mostrato, quando la serie è troppo lunga per
  /// scorrerla tutta. `null` significa tutti.
  int? _jump;

  /// I capitoli selezionati. Vuoto significa che non si sta selezionando.
  final Set<String> _selected = {};

  bool _touched = false;

  /// La serie letta dal sito, una volta per apertura della scheda: ogni
  /// capitolo da scaricare passa da qui, e rileggere la pagina a ogni tocco
  /// sarebbe una richiesta (e, su certi siti, una verifica) per capitolo.
  Future<InspectedSeries>? _inspected;

  /// Una lettura dal sito è in corso: gli altri gesti verso il sito aspettano.
  bool _siteBusy = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_touched) return;
    _touched = true;
    // Aprire la scheda è la risposta a "hai visto cosa è arrivato?": da qui in
    // poi i capitoli già presenti non sono più una novità. Lo si scrive a
    // transizione finita, e anche a schede interne entrate: pubblicarlo rifà
    // i segnali di tutta la libreria, e durante l'ingresso della scheda era un
    // fotogramma perso.
    final animation = ModalRoute.of(context)?.animation;
    if (animation == null || animation.isCompleted) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _touch());
      return;
    }
    void arrived(AnimationStatus status) {
      if (!status.isCompleted) return;
      animation.removeStatusListener(arrived);
      Future<void>.delayed(const Duration(milliseconds: 300), _touch);
    }

    animation.addStatusListener(arrived);
  }

  void _touch() {
    if (!mounted) return;
    ref.read(readingProvider.notifier).touch(widget.seriesKey);
    ref.read(arrivalsProvider.notifier).acknowledge(widget.seriesKey);
    _offerSheets();
  }

  /// Aprendo la scheda: prima la proposta di liberare spazio, poi, alla sua
  /// chiusura, l'invito a votare. Mai insieme, un foglio sopra l'altro; e
  /// prima la pulizia perché è quella che ha qualcosa da fare subito.
  Future<void> _offerSheets() async {
    await _offerCleanup();
    await _offerRating();
  }

  /// Se dei capitoli già letti occupano ancora spazio sul telefono, propone
  /// di toglierli — finché l'utente non dice di smettere, e non dove la
  /// pulizia automatica li toglie già.
  Future<void> _offerCleanup() async {
    final auto = await ref.read(autoCleanupSettingsProvider.future);
    final excluded = ref.read(readingProvider).value?.traitsOf(widget.seriesKey).keepChapters ?? false;
    if (!shouldOfferCleanup(autoRead: auto.read, excluded: excluded) || !mounted) return;
    final quiet = await ref.read(cleanupQuietProvider.future);
    if (quiet.contains(widget.seriesKey) || !mounted) return;
    final leftovers =
        await ref.read(readLeftoversProvider(widget.seriesKey).future);
    if (leftovers.isEmpty || !mounted) return;
    // Chi è già entrato nel lettore nel frattempo non va interrotto.
    if (!(ModalRoute.of(context)?.isCurrent ?? false)) return;
    await offerCleanup(context, ref, widget.seriesKey, leftovers, asked: true);
  }

  /// Una serie senza voto, con l'invito acceso, propone di votarla.
  Future<void> _offerRating() async {
    final invite = await ref.read(ratingInviteProvider.future);
    if (!invite || !mounted) return;
    if (ref.read(readingProvider).value?.traitsOf(widget.seriesKey).noRatingInvite ?? false) return;
    if (ref.read(seriesSignalsProvider(widget.seriesKey))?.state.rating != null) return;
    if (!(ModalRoute.of(context)?.isCurrent ?? false)) return;
    await offerRating(
      context,
      ref,
      onRate: () => _Shelf._rate(context, ref, widget.seriesKey, null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final library = ref.watch(libraryProvider);
    final signals = ref.watch(seriesSignalsProvider(widget.seriesKey));
    if (library == null || signals == null) {
      return Scaffold(
        body: Center(child: Text(context.l10n.seriesNotFound)),
      );
    }
    final index = ref.watch(seriesChaptersProvider(widget.seriesKey));
    final sources = index.value;
    final chapters = sources?.index.chapters ?? const <ChapterEntry>[];
    final downloads = ref.watch(downloadsProvider);
    final leftovers = ref.watch(readLeftoversProvider(widget.seriesKey)).value;
    // Si scarica da dove la sorgente lo permette: il Drive dell'account, le
    // sorgenti per percorsi e le librerie condivise con «anche scaricare».
    bool downloadable(String chapterId) {
      final source = sources?.sourceOf(chapterId);
      return source != null && ref.watch(downloadOriginProvider(source)) != null;
    }

    final onDrive = [
      for (final chapter in chapters)
        if (downloadable(chapter.id)) chapter.id,
    ];
    final ordered = sortChapters(chapters, newestFirst: _newestFirst);
    final onDriveIds = onDrive.toSet();
    final visible = visibleChapters(
      ordered,
      signals.state,
      remote: onDriveIds,
      query: _chapterQuery,
      onlyUnread: _onlyUnread,
      onlyDownloaded: _onlyDownloaded,
      jump: _jump,
    );
    final next = resumeTarget(chapters, signals.state);
    final blocks = chapterBlocks(chapters.length);
    final siteSource = _downloadableSource(signals.entry);
    final archiveOwn = archiveOwnOffer(
      ref.watch(seriesHoldersProvider(widget.seriesKey)),
      signals.entry.source,
      _knownSite,
    );
    // Dal sito si scarica ciò che non c'è né sul telefono né su Drive.
    final missing = siteSource == null
        ? const <String>{}
        : missingChapters(chapters, (id) => sources?.originOf(id) != null);
    // Fra questi, quelli già interi nella cache dello streaming: letti dal
    // disco una volta (provider), non a ogni ricostruzione di una riga.
    final cached = siteSource == null || missing.isEmpty
        ? const <String>{}
        : ref
                .watch(streamCachedChaptersProvider(streamCachedKey(
                  site.resolveLink(siteSource).provider.id,
                  widget.seriesKey.substring(widget.seriesKey.indexOf(':') + 1),
                  missing,
                )))
                .value ??
            const <String>{};
    final queued = siteSource == null
        ? const <String>{}
        : ref
            .watch(_siteQueuedProvider(siteSource))
            .split('\u0000')
            .where((id) => id.isNotEmpty)
            .toSet();
    // Da leggere ma non ancora leggibili, in ordine: il riquadro di ripresa
    // non è «in pari» finché ce ne sono.
    final waiting = unreadUnavailable(chapters, signals.state);
    final window = ref.watch(readAheadWindowProvider).value ?? readAheadWindow;
    final toFetch = waiting.where((id) => missing.contains(id) && !queued.contains(id)).take(window).toList();
    final offerStart = siteSource != null &&
        index.hasValue &&
        chapters.isNotEmpty &&
        !chapters.any((c) => c.isReadable);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          _Cover(signals: signals),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Entrance(child: _Identity(signals: signals)),
                  const SizedBox(height: 18),
                  Entrance(
                    index: 1,
                    child: offerStart
                        ? _StartDownload(
                            busy: _siteBusy,
                            onStart: () => _startDownload(siteSource, ArchiveMode.ahead),
                            // I capitoli sono più in basso, dopo i dettagli:
                            // il primo da leggere si apre da qui, dal sito.
                            onRead: switch (firstToRead(chapters, signals.state)) {
                              final first? when SiteChapterStore.instance != null => () => _open(first.id, siteSource),
                              _ => null,
                            },
                          )
                        : _Resume(
                            signals: signals,
                            next: next,
                            onOpen: (chapterId) => _open(chapterId, siteSource),
                            waiting: waiting.length,
                            fetching: waiting.any(queued.contains),
                            onFetch: toFetch.isEmpty || _siteBusy
                                ? null
                                : () => _downloadFromSite(siteSource!, toFetch),
                          ),
                  ),
                  const SizedBox(height: 12),
                  Entrance(
                    index: 1,
                    child: _SiteActions(
                      busy: _siteBusy,
                      onOpen: signals.entry.source == null
                          ? null
                          : () => openInBrowser(context, signals.entry.source!),
                      onLink: signals.entry.provider == manualProvider
                          ? () => _linkToSite(signals.entry)
                          : null,
                      onSwitch: signals.entry.provider == manualProvider
                          ? null
                          : () => _switchProvider(signals.entry),
                      onRefresh: siteSource == null ? null : () => _refreshCard(siteSource),
                      onRepair: signals.entry.provider == manualProvider || !(ref.watch(repairAvailableProvider).value ?? false)
                          ? null
                          : () => startRepair(
                              context,
                              ref,
                              keys: {signals.entry.key},
                              sources: {if (signals.entry.source != null) signals.entry.key: signals.entry.source!},
                            ),
                      onMore: siteSource == null || offerStart || missing.isEmpty
                          ? null
                          : () => _startDownload(siteSource),
                      onBringData: () => bringDataHere(context, ref, signals.entry),
                      archiveOwn: archiveOwn,
                      onArchiveOwn: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(builder: (_) => ArchiveScreen(link: signals.entry.source)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Entrance(index: 2, child: _Numbers(signals: signals)),
                  const SizedBox(height: 22),
                  Entrance(
                    index: 3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _Shelf(signals: signals),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  Entrance(
                    index: 4,
                    child: _Details(
                      seriesKey: widget.seriesKey,
                      signals: signals,
                    ),
                  ),
                  if (signals.entry.provider != manualProvider && site.providerById(signals.entry.provider) != null) ...[
                    const SizedBox(height: 22),
                    ElsewhereSection(
                      entry: signals.entry,
                      onSwitch: (link) => _switchProvider(signals.entry, found: link),
                    ),
                  ],
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: _ChapterHeader(
              total: chapters.length,
              archived: chapters.where((c) => c.isReadable).length,
              shown: visible.length,
              newestFirst: _newestFirst,
              onlyUnread: _onlyUnread,
              onlyDownloaded: _onlyDownloaded,
              blocks: blocks,
              jump: _jump,
              onJump: (value) => setState(() => _jump = value),
              onQuery: (value) => setState(() => _chapterQuery = value),
              onToggleOrder: () => setState(() => _newestFirst = !_newestFirst),
              onToggleUnread: () => setState(() => _onlyUnread = !_onlyUnread),
              onToggleDownloaded: () =>
                  setState(() => _onlyDownloaded = !_onlyDownloaded),
              onMarkAll: chapters.isEmpty
                  ? null
                  : () => _markAll(chapters, signals.state),
              onDownloadAll: onDrive.isEmpty
                  ? null
                  : () => _download(onDrive, confirm: true),
              cleanup: leftovers == null || !leftovers.offersAnything
                  ? null
                  : _cleanupLabel(context.l10n, leftovers),
              onCleanup: () {
                if (leftovers != null) {
                  offerCleanup(context, ref, widget.seriesKey, leftovers);
                }
              },
            ),
          ),
          if (!index.hasValue)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              ),
            )
          else if (chapters.isEmpty && !ref.watch(networkOnlineProvider))
            SliverToBoxAdapter(
              child: KEmpty(
                icon: LucideIcons.cloudOff,
                title: context.l10n.seriesOfflineTitle,
                message: context.l10n.seriesOfflineMessage,
              ),
            )
          else if (chapters.isEmpty && signals.entry.provider == manualProvider)
            SliverToBoxAdapter(
              child: KEmpty(
                icon: LucideIcons.stickyNote,
                title: context.l10n.seriesCardEmptyTitle,
                message: context.l10n.seriesCardEmptyMessage,
              ),
            )
          else if (chapters.isEmpty)
            SliverToBoxAdapter(
              child: KEmpty(
                icon: LucideIcons.fileQuestion,
                title: context.l10n.seriesNoIndexTitle,
                message: context.l10n.seriesNoIndexMessage,
              ),
            )
          else if (visible.isEmpty)
            SliverToBoxAdapter(
              child: KEmpty(
                icon: LucideIcons.listFilter,
                compact: true,
                title: context.l10n.seriesNoChaptersTitle,
                message: context.l10n.seriesNoChaptersMessage,
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              sliver: SliverList.builder(
                itemCount: visible.length,
                itemBuilder: (context, position) {
                  final chapter = visible[position];
                  final origin = sources?.originOf(chapter.id);
                  final download = downloads[
                      downloadKey(widget.seriesKey, chapter.id)];
                  return _ChapterTile(
                    chapter: chapter,
                    fromDrive: origin?.isRemote ?? false,
                    download: download,
                    onDownload: onDriveIds.contains(chapter.id)
                        ? () => _download([chapter.id])
                        : null,
                    onDownloadFromSite: missing.contains(chapter.id)
                        ? () => _downloadFromSite(siteSource!, [chapter.id])
                        : null,
                    siteQueued: queued.contains(chapter.id),
                    cachedOffline: cached.contains(chapter.id),
                    onCancelDownload: download == null
                        ? null
                        : () => ref
                            .read(downloadsProvider.notifier)
                            .cancel(widget.seriesKey, chapter.id),
                    read: signals.state.readChapters.contains(chapter.id),
                    selected: _selected.contains(chapter.id),
                    selecting: _selected.isNotEmpty,
                    progress: signals.state.positions[chapter.id],
                    onTap: () {
                      if (_selected.isNotEmpty) {
                        _toggleSelected(chapter.id);
                      } else if (chapter.isReadable || missing.contains(chapter.id)) {
                        _open(chapter.id, siteSource);
                      }
                    },
                    onToggleRead: () =>
                        ref.read(readingProvider.notifier).setChapterRead(
                              widget.seriesKey,
                              chapter.id,
                              !signals.state.readChapters.contains(chapter.id),
                            ),
                    onLongPress: () => _toggleSelected(chapter.id),
                  );
                },
              ),
            ),
          SliverToBoxAdapter(child: _Similar(seriesKey: widget.seriesKey)),
          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
      bottomNavigationBar: _selected.isEmpty
          ? null
          : _ChapterSelectionBar(
              count: _selected.length,
              onRead: () => _markSelected(true),
              onUnread: () => _markSelected(false),
              onReadThrough: () => _readThrough(ordered),
              onDownload: _selected.any(onDrive.contains)
                  ? () {
                      _download(_selected.where(onDrive.contains));
                      setState(_selected.clear);
                    }
                  : null,
              onDownloadFromSite: _selected.any(missing.contains)
                  ? () {
                      _downloadFromSite(siteSource!, _selected.where(missing.contains));
                      setState(_selected.clear);
                    }
                  : null,
              onClear: () => setState(_selected.clear),
            ),
    );
  }

  /// Il link della serie sul sito, solo se Kagami sa scaricarne i capitoli:
  /// una scheda manuale o un sito non supportato hanno il link ma non il
  /// download.
  String? _downloadableSource(SeriesEntry entry) {
    final source = entry.source;
    if (source == null || entry.provider == manualProvider) return null;
    return _knownSite(source) ? source : null;
  }

  bool _knownSite(String link) =>
      site.providers.any((provider) => provider.accepts(link)) ||
      site.providers.any((provider) => provider.seriesOfChapter(link) != null);

  /// «Collega a un sito»: una scheda manuale diventa la serie vera di un
  /// sito che Kagami sa scaricare. Si chiede il link (già scritto, se la
  /// scheda ne ha uno di un sito ora supportato), si apre la scelta con ciò
  /// che la scheda sa, si mette in coda il lavoro e solo allora i dati
  /// personali passano alla chiave vera e la scheda manuale si toglie.
  Future<void> _linkToSite(SeriesEntry entry) async {
    if (_siteBusy) return;
    final source = entry.source;
    final link = await _askLink(source != null && _knownSite(source) ? source : '');
    if (link == null || !mounted) return;
    setState(() => _siteBusy = true);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final l10n = context.l10n;
    try {
      final InspectedSeries inspected;
      try {
        inspected = await inspectArchiveLink(context, link);
      } on ProviderError catch (error) {
        messenger.showSnackBar(SnackBar(content: Text(archiveErrorText(error, url: link))));
        return;
      }
      if (!mounted) return;
      final choice = await chooseArchive(
        context,
        ref,
        inspected,
        where: _where(card: true),
        mode: ArchiveMode.card,
        stateKey: entry.key,
      );
      if (choice == null || !mounted) return;
      final manual = ref.read(seriesStateProvider(entry.key));
      if (!await enqueueArchive(context, ref, inspected, choice) || !mounted) return;
      final reading = ref.read(readingProvider.notifier);
      final key = inspected.series.key;
      await reading.moveSeries(entry.key, key);
      // Il silenzio è del lettore, non della scelta appena fatta: lo scrive
      // chi ha salvato la scheda, che non lo conosce.
      if (manual.muted && !ref.read(seriesStateProvider(key)).muted) {
        await reading.toggleMuted(key);
      }
      // Scaricando senza passare dalla scheda i letti stimati non sono stati
      // scritti: il punto di lettura dichiarato vale anche per la serie vera.
      final reached = reachedChapterIndex(
        inspected.series.chapters,
        reachedNumber: manual.reachedChapter,
      );
      if (choice.card == null && reached >= 0) {
        await reading.setReachedThrough(
          key,
          chapterEntriesOf(inspected.series),
          inspected.series.chapters[reached].id,
        );
      }
      if (!mounted) return;
      final removed = await removeSeriesNow(
        context,
        ref,
        [entry],
        keepUrls: {normalizeLink(inspected.series.url)},
        announce: false,
      );
      messenger.showSnackBar(SnackBar(
        content: Text(l10n.seriesLinkDone(inspected.series.title)),
      ));
      if (removed) navigator.maybePop();
    } finally {
      if (mounted) setState(() => _siteBusy = false);
    }
  }

  /// «Cambia provider»: la serie si riscarica da un altro provider, con
  /// un'altra chiave. Quale serie del provider lo decide [ProviderSwitchPage];
  /// poi, come per «Collega a un sito», solo a lavoro in coda i dati
  /// personali passano alla serie nuova — i capitoli abbinati per numero
  /// ([matchChapters]) — e la copia di ora si toglie. La scelta parte dai
  /// capitoli che la serie ha già, perché ciò che si toglie torni.
  ///
  /// Con [found], il link che «Su altri siti» ha già trovato, la scelta del
  /// provider si salta e si prosegue da lì.
  Future<void> _switchProvider(SeriesEntry entry, {String? found}) async {
    if (_siteBusy) return;
    final l10n = context.l10n;
    var link = found;
    if (link == null) {
      final manifest = await ref.read(seriesManifestProvider(entry.key).future);
      final metadata = manifest?['metadata'];
      final alternatives = metadata is Map ? metadata['alternativeTitles'] : null;
      if (!mounted) return;
      link = await ProviderSwitchPage.open(context, entry, [
        entry.title,
        if (alternatives is List)
          for (final title in alternatives)
            if (title is String && title.trim().isNotEmpty) title,
      ]);
    }
    if (link == null || !mounted) return;
    setState(() => _siteBusy = true);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      final InspectedSeries inspected;
      try {
        inspected = await inspectArchiveLink(context, link);
      } on ProviderError catch (error) {
        messenger.showSnackBar(SnackBar(content: Text(archiveErrorText(error, url: link))));
        return;
      }
      if (!mounted) return;
      final fresh = inspected.series;
      final old = ref.read(seriesChaptersProvider(entry.key)).value?.index.chapters ?? const <ChapterEntry>[];
      final chapters = matchChapters(old, fresh.chapters);
      final picked = {
        for (final chapter in old)
          if (chapter.isReadable) ?chapters[chapter.id],
      };
      final mode = picked.isEmpty
          ? ArchiveMode.card
          : picked.length == fresh.chapters.length
              ? ArchiveMode.all
              : ArchiveMode.pick;
      final choice = await chooseArchive(
        context,
        ref,
        inspected,
        where: _where(card: mode == ArchiveMode.card),
        mode: mode,
        picked: picked,
      );
      if (choice == null || !mounted) return;
      if (!await enqueueArchive(context, ref, inspected, choice) || !mounted) return;
      final read = ref.read(seriesStateProvider(entry.key)).readChapters;
      await ref.read(readingProvider.notifier).moveSeries(entry.key, fresh.key, chapters: chapters);
      if (!mounted) return;
      final removed = await removeSeriesNow(
        context,
        ref,
        [entry],
        keepUrls: {normalizeLink(fresh.url)},
        announce: false,
      );
      final missing = read.where((id) => !chapters.containsKey(id)).length;
      final provider = site.providerById(fresh.provider);
      messenger.showSnackBar(SnackBar(
        content: Text([
          l10n.seriesSwitchDone(fresh.title, provider?.name ?? fresh.provider),
          if (missing > 0) l10n.seriesSwitchMissing(missing),
        ].join(' ')),
      ));
      if (removed) navigator.maybePop();
    } finally {
      if (mounted) setState(() => _siteBusy = false);
    }
  }

  Future<String?> _askLink(String initial) async {
    final controller = TextEditingController(text: initial);
    final link = await showKagamiSheet<String>(
      context,
      title: context.l10n.seriesLinkTitle,
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.l10n.seriesLinkMessage,
              style: KagamiType.body(13.5, height: 1.5, color: context.tokens.muted),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: controller,
              autofocus: true,
              keyboardType: TextInputType.url,
              textInputAction: TextInputAction.done,
              onSubmitted: (text) => Navigator.of(context).pop(text.trim()),
              decoration: InputDecoration(hintText: context.l10n.seriesLinkHint),
            ),
            const SizedBox(height: 16),
            KButton(
              label: context.l10n.seriesLinkContinue,
              icon: LucideIcons.link,
              expand: true,
              onPressed: () => Navigator.of(context).pop(controller.text.trim()),
            ),
          ],
        ),
      ),
    );
    controller.dispose();
    return link == null || link.isEmpty ? null : link;
  }

  /// Dove va ciò che si scarica da qui: dove la serie già sta. Sul telefono
  /// se è tutta lì; altrimenti il server, se c'è (una scheda no: la scrive
  /// il telefono), o Drive.
  ArchiveWhere _where({bool card = false}) {
    if (ref.read(seriesPlaceProvider(widget.seriesKey)) == SeriesPlace.local) {
      return ArchiveWhere.phone;
    }
    final destinations = archiveDestinations(ref, siteId: siteOfKey(widget.seriesKey));
    if (!card && destinations.contains(ArchiveWhere.server)) return ArchiveWhere.server;
    return destinations.contains(ArchiveWhere.drive) ? ArchiveWhere.drive : ArchiveWhere.phone;
  }

  /// Legge la serie dal sito, o dà quella già letta; con [fresh] la rilegge.
  /// Un errore si dice con uno snackbar e dà `null`.
  Future<InspectedSeries?> _inspect(String source, {bool fresh = false}) async {
    if (fresh) _inspected = null;
    final pending = _inspected ??= inspectArchiveLink(context, source);
    try {
      return await pending;
    } on ProviderError catch (error) {
      if (identical(_inspected, pending)) _inspected = null;
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(archiveErrorText(error, url: source))));
      }
      return null;
    }
  }

  /// «Inizia a scaricare» (una scheda, aperta su «Man mano» dal primo da
  /// leggere) e «Scarica altri capitoli» (su «Dal capitolo»): la pagina in
  /// cui si sceglie.
  Future<void> _startDownload(String source, [ArchiveMode mode = ArchiveMode.from]) async {
    if (_siteBusy) return;
    setState(() => _siteBusy = true);
    try {
      final inspected = await _inspect(source);
      if (inspected == null || !mounted) return;
      final choice = await chooseArchive(
        context,
        ref,
        inspected,
        where: _where(),
        mode: mode,
      );
      if (choice == null || !mounted) return;
      await enqueueArchive(context, ref, inspected, choice);
    } finally {
      if (mounted) setState(() => _siteBusy = false);
    }
  }

  /// «Aggiorna scheda»: rilegge la pagina e mette in coda un lavoro senza
  /// capitoli, che riscrive metadati, copertina e indice. Lo stato, il voto e
  /// la nota dell'utente non si toccano.
  Future<void> _refreshCard(String source) async {
    if (_siteBusy) return;
    setState(() => _siteBusy = true);
    try {
      final inspected = await _inspect(source, fresh: true);
      if (inspected == null || !mounted) return;
      await enqueueArchive(
        context,
        ref,
        inspected,
        ArchiveChoice(where: _where(card: true), delayMs: 200, ids: const {}),
      );
    } finally {
      if (mounted) setState(() => _siteBusy = false);
    }
  }

  /// Archivia dal sito i capitoli indicati, senza aprire la scelta.
  Future<void> _downloadFromSite(String source, Iterable<String> chapterIds) async {
    final ids = chapterIds.toSet();
    final inspected = await _inspect(source);
    if (inspected == null || !mounted) return;
    await enqueueArchive(
      context,
      ref,
      inspected,
      ArchiveChoice(where: _where(), delayMs: 200, ids: ids),
    );
  }

  void _toggleSelected(String chapterId) => setState(() {
        if (!_selected.remove(chapterId)) _selected.add(chapterId);
      });

  void _markSelected(bool read) {
    ref
        .read(readingProvider.notifier)
        .setAllRead(widget.seriesKey, _selected.toList(), read);
    setState(_selected.clear);
  }

  /// Porta dei capitoli da Drive al telefono. Tutti insieme si chiede
  /// prima: su una serie lunga sono gigabyte.
  Future<void> _download(Iterable<String> chapterIds, {bool confirm = false}) async {
    final ids = chapterIds.toList(growable: false);
    if (confirm) {
      final sure = await showKagamiSheet<bool>(
        context,
        title: context.l10n.seriesDownloadAllTitle(ids.length),
        builder: (context) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                context.l10n.seriesDownloadAllMessage,
                style: KagamiType.body(13.5,
                    height: 1.5, color: context.tokens.muted),
              ),
              const SizedBox(height: 20),
              KButton(
                label: context.l10n.seriesDownload,
                icon: LucideIcons.download,
                expand: true,
                onPressed: () => Navigator.of(context).pop(true),
              ),
            ],
          ),
        ),
      );
      if (sure != true || !mounted) return;
    }
    await downloadChapters(context, ref, widget.seriesKey, ids);
  }

  /// Con il sito della serie ([source]) il lettore va fra tutti i capitoli,
  /// anche aperto da uno scaricato: quelli non scaricati li legge dal sito,
  /// e la pagina della serie la chiede solo se serve.
  void _open(String chapterId, String? source) {
    final store = SiteChapterStore.instance;
    final link = source == null ? null : site.resolveLink(source);
    final stream = store == null || link == null ? null : StreamSource(
      store: store,
      provider: link.provider,
      seriesKey: widget.seriesKey,
      seriesUrl: link.seriesUrl,
      series: () async {
        final pending = _inspected ??= inspectArchiveLink(context, source!);
        try {
          return await pending;
        } on Object {
          if (identical(_inspected, pending)) _inspected = null;
          rethrow;
        }
      },
    );
    unawaited(openReader(
      context,
      seriesKey: widget.seriesKey,
      chapterId: chapterId,
      stream: stream,
    ).then((_) {
      // Leggendo il capitolo può essere finito per intero nella cache.
      if (mounted && stream != null) ref.invalidate(streamCachedChaptersProvider);
    }));
  }

  /// Segna letto tutto fino al più recente fra i selezionati: è il gesto con
  /// cui si recupera una serie letta altrove senza toccarne cento a uno a uno.
  /// Anche i capitoli non scaricati: una serie archiviata dal 126 i primi
  /// 125 li ha letti altrove, ed è proprio lì che il gesto serve.
  void _readThrough(List<ChapterEntry> ordered) {
    final ids = readThroughIds(ordered, _selected);
    if (ids.isEmpty) return;
    ref.read(readingProvider.notifier).setReadThrough(widget.seriesKey, ids);
    setState(_selected.clear);
  }

  static String _cleanupLabel(AppLocalizations l10n, ReadLeftovers leftovers) {
    final count = leftovers.chapterCount;
    if (count == 0) return l10n.seriesCleanupRemote(leftovers.remote.length);
    final size = formatBytes(leftovers.folderBytes + leftovers.cacheBytes);
    return l10n.seriesCleanupLocal(count, size);
  }

  void _markAll(List<ChapterEntry> chapters, SeriesState state) {
    final (:ids, :read) = markAllTarget(chapters, state.readChapters);
    ref
        .read(readingProvider.notifier)
        .setAllRead(widget.seriesKey, ids, read);
  }
}
