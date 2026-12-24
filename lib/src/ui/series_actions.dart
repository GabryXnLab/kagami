/// Scheda della serie: ripresa della lettura, primo scaricamento e gesti verso il sito.
part of 'series_screen.dart';

/// Da dove si riparte, con il gesto accanto: continuare dove si era rimasti o
/// saltare al capitolo dopo. È la scheda che si guarda per prima.
class _Resume extends ConsumerWidget {
  const _Resume({
    required this.signals,
    required this.next,
    required this.onOpen,
    this.waiting = 0,
    this.fetching = false,
    this.onFetch,
  });

  final SeriesSignals signals;
  final ChapterEntry? next;
  final ValueChanged<String> onOpen;

  /// Capitoli ancora da leggere che non si possono aprire: annunciati e non
  /// scaricati, né sul telefono né su Drive.
  final int waiting;

  /// Qualcuno di quelli è già in coda.
  final bool fetching;

  /// Scarica dal sito i prossimi; `null` se non si può o sono già in coda.
  final VoidCallback? onFetch;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final muted = context.tokens.muted;
    final state = signals.state;
    final index = ref.watch(seriesIndexProvider(signals.entry.key)).value;
    if (next == null && waiting > 0) {
      return KCard(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(LucideIcons.cloudDownload, size: 20, color: muted),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    fetching
                        ? context.l10n.seriesWaitingQueued(waiting)
                        : context.l10n.seriesWaitingChapters(waiting),
                    style: KagamiType.body(13.5, height: 1.5, color: muted),
                  ),
                ),
              ],
            ),
            if (onFetch != null) ...[
              const SizedBox(height: 14),
              KButton(
                label: context.l10n.seriesFetchNext,
                icon: LucideIcons.download,
                expand: true,
                onPressed: onFetch,
              ),
            ],
          ],
        ),
      );
    }
    if (next == null) {
      return KCard(
        child: Row(
          children: [
            Icon(LucideIcons.circleCheck, size: 20, color: context.tokens.success),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                context.l10n.seriesCaughtUpAll,
                style: KagamiType.body(13.5, color: muted),
              ),
            ),
          ],
        ),
      );
    }

    final chapter = next!;
    final progress = state.positions[chapter.id];
    final chapters = index?.readable.length ?? signals.entry.archivedChapterCount;
    final position = chapter.order + 1;

    return KCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(LucideIcons.bookOpen, size: 15, color: muted),
              const SizedBox(width: 8),
              Text(
                progress == null
                    ? (signals.isStarted
                        ? context.l10n.seriesResumeToContinue
                        : context.l10n.seriesResumeToStart)
                    : context.l10n.seriesResumeHalfway,
                style: KagamiType.overline(size: 10.5, color: muted),
              ),
              const Spacer(),
              Text(
                '$position / $chapters',
                style: KagamiType.figure(12, color: muted),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            chapter.label(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: KagamiType.title(17, weight: 700),
          ),
          if (progress != null) ...[
            const SizedBox(height: 10),
            KProgress(value: progress.fraction),
            const SizedBox(height: 6),
            Text(
              context.l10n.seriesResumePage(
                progress.page + 1,
                progress.pageCount,
              ),
              style: KagamiType.label(size: 11.5, color: muted),
            ),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: KButton(
                  label: progress == null
                      ? (signals.isStarted
                          ? context.l10n.seriesContinue
                          : context.l10n.seriesStart)
                      : context.l10n.seriesResume,
                  icon: LucideIcons.play,
                  expand: true,
                  onPressed: () => onOpen(chapter.id),
                ),
              ),
              const SizedBox(width: 10),
              KIconAction(
                icon: LucideIcons.skipForward,
                tooltip: context.l10n.seriesNextChapter,
                onPressed: () {
                  final after = nextReadableAfter(index?.readable ?? const [], chapter.order);
                  if (after != null) onOpen(after.id);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Una serie che è solo una scheda, sul sito e da scaricare: al posto di
/// «Riprendi», che non ha niente da riprendere, il gesto è scaricare; e, se
/// il sito si legge in streaming ([onRead]), leggere da lì il primo capitolo.
class _StartDownload extends StatelessWidget {
  const _StartDownload({required this.busy, required this.onStart, this.onRead});

  final bool busy;
  final VoidCallback onStart;
  final VoidCallback? onRead;

  @override
  Widget build(BuildContext context) => KCard(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              onRead == null ? context.l10n.seriesStartDownloadMessage : context.l10n.seriesStartReadMessage,
              style: KagamiType.body(13.5, height: 1.5, color: context.tokens.muted),
            ),
            if (onRead != null) ...[
              const SizedBox(height: 14),
              KButton(
                label: context.l10n.seriesReadFromSite,
                icon: LucideIcons.bookOpen,
                expand: true,
                onPressed: onRead,
              ),
            ],
            const SizedBox(height: 10),
            KButton(
              label: context.l10n.seriesStartDownload,
              icon: LucideIcons.download,
              expand: true,
              tone: onRead == null ? null : context.colors.surfaceContainerHighest,
              onPressed: busy ? null : onStart,
            ),
          ],
        ),
      );
}

/// I gesti verso il sito della serie. Senza rete o col sito che non
/// risponde, chi li chiama lo dice con uno snackbar.
class _SiteActions extends StatelessWidget {
  const _SiteActions({
    required this.busy,
    required this.onOpen,
    required this.onRefresh,
    required this.onMore,
    required this.onBringData,
    this.archiveOwn = ArchiveOwnOffer.none,
    this.onArchiveOwn,
    this.onLink,
    this.onSwitch,
    this.onRepair,
  });

  final bool busy;

  /// `null` se la serie non ha un link.
  final VoidCallback? onOpen;

  /// Solo per una scheda manuale: legarla a un sito che Kagami sa scaricare.
  final VoidCallback? onLink;

  /// Per le altre: riscaricarla da un altro provider.
  final VoidCallback? onSwitch;

  /// Rileggerla dal suo sito e correggere ciò che è cambiato; `null` dove il
  /// motore di adesso non può.
  final VoidCallback? onRepair;

  /// `null` se Kagami non sa leggere quel sito.
  final VoidCallback? onRefresh;
  final VoidCallback? onMore;

  /// «Porta qui i miei dati» da un'altra serie in libreria (F5.16).
  final VoidCallback onBringData;

  /// Una serie che si legge solo da una libreria condivisa: archiviarla nel
  /// proprio Drive (F5.15).
  final ArchiveOwnOffer archiveOwn;
  final VoidCallback? onArchiveOwn;

  @override
  Widget build(BuildContext context) => Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          if (onOpen != null)
            KChip(
              label: context.l10n.seriesOpenSite,
              icon: LucideIcons.externalLink,
              onTap: onOpen,
            ),
          if (onLink != null)
            KChip(
              label: context.l10n.seriesLinkSite,
              icon: LucideIcons.link,
              onTap: busy ? null : onLink,
            ),
          if (onSwitch != null)
            KChip(
              label: context.l10n.seriesSwitchProvider,
              icon: LucideIcons.arrowLeftRight,
              onTap: busy ? null : onSwitch,
            ),
          if (onRepair != null)
            KChip(
              label: context.l10n.archiveRepairSeries,
              icon: LucideIcons.wrench,
              onTap: busy ? null : onRepair,
            ),
          if (onMore != null)
            KChip(
              label: context.l10n.seriesDownloadMore,
              icon: LucideIcons.download,
              onTap: busy ? null : onMore,
            ),
          KChip(
            label: context.l10n.seriesBringData,
            icon: LucideIcons.arrowRightLeft,
            onTap: busy ? null : onBringData,
          ),
          if (archiveOwn != ArchiveOwnOffer.none)
            ArchiveOwnChip(offer: archiveOwn, busy: busy, onArchive: onArchiveOwn!),
          if (onRefresh != null)
            KChip(
              label: context.l10n.seriesRefreshCard,
              icon: LucideIcons.refreshCw,
              onTap: busy ? null : onRefresh,
            ),
        ],
      );
}

/// I capitoli di [source] in coda o in corso, sul telefono e sul server,
/// separati da `\u0000`: una stringa e non un insieme, perché `select` rifaccia
/// la scheda solo quando cambiano davvero — la coda si rilegge ogni secondo.
final _siteQueuedProvider = Provider.autoDispose.family<String, String>((ref, source) {
  final wanted = normalizeLink(source);
  final phone = ref.watch(archiveProvider.select((view) => _queuedIds([
        for (final job in view.jobs) (job.url, job.ids),
      ], wanted)));
  final server = ref.watch(remoteArchiveProvider.select((view) => _queuedIds([
        for (final job in view.queue.jobs) (job.url, job.ids),
      ], wanted)));
  return '$phone\u0000$server';
});

String _queuedIds(Iterable<(String, Set<String>?)> jobs, String wanted) => [
      for (final (url, ids) in jobs)
        if (ids != null && normalizeLink(url) == wanted) ...ids,
    ].join('\u0000');
