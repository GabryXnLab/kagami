/// Scheda della serie: intestazione, righe e selezione dei capitoli.
part of 'series_screen.dart';

/// Un capitolo che sta scendendo da Drive: l'anello si riempie tavola dopo
/// tavola, un tocco lo ferma. Se è andato male lo si riprova da lì.
class _DownloadState extends StatelessWidget {
  const _DownloadState({required this.progress, this.onCancel, this.onRetry});

  final DownloadProgress progress;
  final VoidCallback? onCancel;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    if (progress.error != null) {
      final label = context.l10n.seriesDownloadFailed('${progress.error}');
      return Tooltip(
        message: label,
        child: _TileAction(
          label: label,
          onTap: onRetry,
          child: Icon(LucideIcons.rotateCw,
              size: 18, color: context.tokens.danger),
        ),
      );
    }
    if (progress.waiting) {
      return _TileAction(
        label: context.l10n.seriesDownloadWaiting,
        onTap: onCancel,
        child: Icon(LucideIcons.cloudOff, size: 18, color: context.tokens.muted),
      );
    }
    return _TileAction(
      label: progress.queued
          ? context.l10n.seriesDownloadQueued
          : context.l10n.seriesDownloadCancel,
      onTap: onCancel,
      child: SizedBox.square(
        dimension: 20,
        child: Stack(
          alignment: Alignment.center,
          children: [
            CircularProgressIndicator(
              value: progress.queued || progress.total == 0
                  ? null
                  : progress.fraction,
              strokeWidth: 2.5,
            ),
            const Icon(LucideIcons.x, size: 10),
          ],
        ),
      ),
    );
  }
}

/// Un'azione in fondo alla riga di un capitolo.
///
/// Non è un `IconButton`: con tooltip, inchiostro e fuoco una riga che ne
/// ha due costa da costruire circa quattro volte tanto, e scorrendo un
/// elenco di capitoli le righe si costruiscono a ogni fotogramma. Il
/// riscontro del tocco c'è lo stesso: l'icona cambia.
class _TileAction extends StatelessWidget {
  const _TileAction({
    required this.label,
    required this.onTap,
    required this.child,
  });

  final String label;
  final VoidCallback? onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        enabled: onTap != null,
        label: label,
        excludeSemantics: true,
        child: GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: SizedBox.square(dimension: 48, child: Center(child: child)),
        ),
      );
}

class _ChapterHeader extends StatefulWidget {
  const _ChapterHeader({
    required this.total,
    required this.archived,
    required this.shown,
    required this.newestFirst,
    required this.onlyUnread,
    required this.onlyDownloaded,
    required this.blocks,
    required this.jump,
    required this.onJump,
    required this.onQuery,
    required this.onToggleOrder,
    required this.onToggleUnread,
    required this.onToggleDownloaded,
    required this.onMarkAll,
    required this.onDownloadAll,
    required this.cleanup,
    required this.onCleanup,
  });

  final int total;
  final int archived;
  final int shown;
  final bool newestFirst;
  final bool onlyUnread;
  final bool onlyDownloaded;
  final List<(int, int)> blocks;
  final int? jump;
  final ValueChanged<int?> onJump;
  final ValueChanged<String> onQuery;
  final VoidCallback onToggleOrder;
  final VoidCallback onToggleUnread;
  final VoidCallback onToggleDownloaded;
  final VoidCallback? onMarkAll;

  /// Scarica tutti i capitoli che si leggono da Drive; `null` se non ce ne
  /// sono.
  final VoidCallback? onDownloadAll;

  /// Quanto occupano sul telefono i capitoli già letti, detto in una riga;
  /// `null` se non occupano niente.
  final String? cleanup;
  final VoidCallback onCleanup;

  @override
  State<_ChapterHeader> createState() => _ChapterHeaderState();
}

class _ChapterHeaderState extends State<_ChapterHeader> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final muted = context.tokens.muted;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(context.l10n.seriesChaptersTitle, style: KagamiType.display(19)),
              const SizedBox(width: 10),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: context.colors.primary.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Text(
                  '${widget.archived}',
                  style:
                      KagamiType.figure(12, color: context.colors.primary),
                ),
              ),
              const Spacer(),
              if (widget.archived != widget.total)
                Text(
                  context.l10n.seriesChaptersOf(widget.total),
                  style: KagamiType.label(size: 12, color: muted),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  onChanged: widget.onQuery,
                  decoration: InputDecoration(
                    isDense: true,
                    hintText: context.l10n.seriesSearchChapter,
                    prefixIcon: const Icon(LucideIcons.search, size: 18),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              KIconAction(
                icon: widget.newestFirst
                    ? LucideIcons.arrowDownWideNarrow
                    : LucideIcons.arrowUpWideNarrow,
                tooltip: widget.newestFirst
                    ? context.l10n.seriesSortNewest
                    : context.l10n.seriesSortOldest,
                onPressed: widget.onToggleOrder,
              ),
              const SizedBox(width: 8),
              KIconAction(
                icon: LucideIcons.checkCheck,
                tooltip: context.l10n.seriesMarkAll,
                onPressed: widget.onMarkAll,
              ),
              if (widget.onDownloadAll != null) ...[
                const SizedBox(width: 8),
                KIconAction(
                  icon: LucideIcons.cloudDownload,
                  tooltip: context.l10n.seriesDownloadFromDrive,
                  onPressed: widget.onDownloadAll,
                ),
              ],
            ],
          ),
          if (widget.cleanup case final cleanup?) ...[
            const SizedBox(height: 10),
            KPress(
              onTap: widget.onCleanup,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Icon(LucideIcons.hardDrive, size: 15, color: muted),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        cleanup,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: KagamiType.label(size: 12, color: muted),
                      ),
                    ),
                    Text(
                      context.l10n.seriesFreeSpace,
                      style: KagamiType.label(
                        size: 12,
                        color: context.colors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),
          KChipBar(
            children: [
              KChip(
                label: context.l10n.seriesFilterUnread,
                active: widget.onlyUnread,
                onTap: widget.onToggleUnread,
              ),
              KChip(
                label: context.l10n.seriesFilterDownloaded,
                active: widget.onlyDownloaded,
                onTap: widget.onToggleDownloaded,
              ),
              // Il salto esiste solo sulle serie lunghe: sotto il blocco
              // l'elenco si scorre e basta.
              if (widget.blocks.isNotEmpty) ...[
                KChip(
                  label: context.l10n.seriesFilterAll,
                  active: widget.jump == null,
                  onTap: () => widget.onJump(null),
                ),
                for (var i = 0; i < widget.blocks.length; i++)
                  KChip(
                    label: '${widget.blocks[i].$1}–${widget.blocks[i].$2}',
                    active: widget.jump == i,
                    onTap: () => widget.onJump(i),
                  ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// Le azioni sui capitoli selezionati.
class _ChapterSelectionBar extends StatelessWidget {
  const _ChapterSelectionBar({
    required this.count,
    required this.onRead,
    required this.onUnread,
    required this.onReadThrough,
    required this.onDownload,
    required this.onDownloadFromSite,
    required this.onClear,
  });

  final int count;
  final VoidCallback onRead;
  final VoidCallback onUnread;
  final VoidCallback onReadThrough;
  final VoidCallback? onDownload;

  /// Scarica dal sito i selezionati che non sono da nessuna parte; `null` se
  /// non ce n'è nessuno.
  final VoidCallback? onDownloadFromSite;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) => Container(
        color: context.colors.surfaceContainer,
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
            child: Row(
              children: [
                IconButton(
                  onPressed: onClear,
                  icon: const Icon(LucideIcons.x),
                ),
                Expanded(
                  child: Text(
                    context.l10n.seriesSelectedCount(count),
                    style: KagamiType.title(14.5),
                  ),
                ),
                IconButton(
                  tooltip: context.l10n.seriesMarkReadMany,
                  onPressed: onRead,
                  icon: const Icon(LucideIcons.check),
                ),
                IconButton(
                  tooltip: context.l10n.seriesMarkUnread,
                  onPressed: onUnread,
                  icon: const Icon(LucideIcons.undo2),
                ),
                IconButton(
                  tooltip: context.l10n.seriesMarkReadThrough,
                  onPressed: onReadThrough,
                  icon: const Icon(LucideIcons.listChecks),
                ),
                if (onDownload != null)
                  IconButton(
                    tooltip: context.l10n.seriesDownloadFromDrive,
                    onPressed: onDownload,
                    icon: const Icon(LucideIcons.cloudDownload),
                  ),
                if (onDownloadFromSite != null)
                  IconButton(
                    tooltip: context.l10n.seriesDownloadFromSite,
                    onPressed: onDownloadFromSite,
                    icon: const Icon(LucideIcons.download),
                  ),
              ],
            ),
          ),
        ),
      );
}

class _ChapterTile extends StatelessWidget {
  const _ChapterTile({
    required this.chapter,
    required this.read,
    required this.selected,
    required this.selecting,
    required this.progress,
    required this.onTap,
    required this.onToggleRead,
    required this.onLongPress,
    this.fromDrive = false,
    this.download,
    this.onDownload,
    this.onCancelDownload,
    this.onDownloadFromSite,
    this.siteQueued = false,
    this.cachedOffline = false,
  });

  final ChapterEntry chapter;

  /// Non scaricato, ma intero nella cache dello streaming: si apre senza rete.
  final bool cachedOffline;

  /// Si legge da Drive: lo dice l'icona accanto al titolo, e il pulsante in
  /// fondo lo porta sul telefono.
  final bool fromDrive;
  final DownloadProgress? download;
  final VoidCallback? onDownload;
  final VoidCallback? onCancelDownload;

  /// Archivia il capitolo dal sito; `null` se è già da qualche parte o la
  /// serie non si scarica.
  final VoidCallback? onDownloadFromSite;

  /// Il download dal sito di questo capitolo è in coda o in corso.
  final bool siteQueued;
  final bool read;
  final bool selected;
  final bool selecting;
  final ReadingProgress? progress;
  final VoidCallback onTap;
  final VoidCallback onToggleRead;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    final muted = context.tokens.muted;
    // Un capitolo annunciato dal provider e non ancora scaricato resta in
    // elenco, spento: su una serie in corso è la normalità, non un difetto.
    final available = chapter.isReadable;
    final dim = read || !available;
    final l10n = context.l10n;
    final subtitle = <String>[
      if (!available) l10n.seriesChapterNotDownloaded,
      if (!chapter.listed) l10n.seriesChapterUnlisted,
      if (fromDrive) l10n.seriesPlaceDrive,
      if (chapter.archivedAt != null)
        _shortDate(l10n, chapter.archivedAt!),
      if (available && chapter.pageCount > 0)
        l10n.seriesChapterPages(chapter.pageCount),
    ].join(' · ');

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: KPress(
        // Un capitolo che il sito offre si apre anche non scaricato: in streaming.
        onTap: available || selecting || onDownloadFromSite != null ? onTap : null,
        onLongPress: onLongPress,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: selected
                ? scheme.primary.withValues(alpha: 0.18)
                : scheme.surfaceContainer,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              SizedBox.square(
                dimension: 26,
                child: progress != null && !read
                    ? CircularProgressIndicator(
                        value: progress!.fraction,
                        strokeWidth: 3,
                      )
                    : Icon(
                        available
                            ? (read
                                ? LucideIcons.circleCheck
                                : LucideIcons.circle)
                            : LucideIcons.cloudDownload,
                        size: 20,
                        color: read ? scheme.primary : muted,
                      ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        if (fromDrive) ...[
                          Icon(LucideIcons.cloud, size: 14, color: muted),
                          const SizedBox(width: 6),
                        ],
                        Expanded(
                          child: Text(
                            chapter.label(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: KagamiType.title(
                              14.5,
                              weight: read ? 500 : 600,
                              color: dim ? muted : scheme.onSurface,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (subtitle.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        style: KagamiType.label(size: 11.5, color: muted),
                      ),
                    ],
                  ],
                ),
              ),
              if (!selecting && download != null)
                _DownloadState(
                  progress: download!,
                  onCancel: onCancelDownload,
                  onRetry: onDownload,
                )
              else if (!selecting && onDownload != null)
                _TileAction(
                  label: context.l10n.seriesDownloadToPhone,
                  onTap: onDownload,
                  child: Icon(LucideIcons.download, size: 18, color: muted),
                ),
              if (cachedOffline && !selecting)
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: Semantics(
                    label: context.l10n.seriesChapterCachedOffline,
                    child: Icon(LucideIcons.hardDriveDownload, size: 18, color: muted),
                  ),
                ),
              if (!selecting && siteQueued)
                _TileAction(
                  label: context.l10n.seriesDownloadFromSiteQueued,
                  onTap: null,
                  child: const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2.5),
                  ),
                )
              else if (!selecting && onDownloadFromSite != null)
                _TileAction(
                  label: context.l10n.seriesDownloadFromSite,
                  onTap: onDownloadFromSite,
                  child: Icon(LucideIcons.download, size: 18, color: muted),
                ),
              if (available && !selecting)
                _TileAction(
                  label: read
                      ? context.l10n.seriesMarkUnread
                      : context.l10n.seriesMarkRead,
                  onTap: onToggleRead,
                  child: Icon(
                    read ? LucideIcons.undo2 : LucideIcons.check,
                    size: 18,
                    color: muted,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  String _shortDate(AppLocalizations l10n, DateTime value) =>
      DateFormat.yMd(l10n.localeName).format(value.toLocal());
}
