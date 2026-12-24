/// Lettore: i comandi a schermo.
part of 'reader_screen.dart';

/// I comandi, che esistono solo mentre servono: una barra in alto per uscire e
/// mettere da parte, una pastiglia in basso per muoversi fra capitoli e
/// pagine. Tutto il resto sta in due fogli, perché una fila di venti icone
/// sopra una tavola è una fila di venti icone da leggere ogni volta.
class _Controls extends StatelessWidget {
  const _Controls({
    required this.title,
    required this.seriesTitle,
    required this.settings,
    required this.rotationLocked,
    required this.page,
    required this.pageCount,
    required this.chapterNumber,
    required this.chapterCount,
    required this.onSeek,
    required this.onSettings,
    required this.onClose,
    required this.onNext,
    required this.onPrevious,
    required this.onToggleRotation,
    required this.onBookmark,
    required this.onShowBookmarks,
    required this.onShowChapters,
    required this.onToTop,
  });

  final String title;
  final String seriesTitle;
  final ReaderSettings settings;
  final bool rotationLocked;
  final int page;
  final int pageCount;
  final int chapterNumber;
  final int chapterCount;
  final ValueChanged<int> onSeek;
  final ValueChanged<ReaderSettings> onSettings;
  final VoidCallback onClose;
  final VoidCallback? onNext;
  final VoidCallback? onPrevious;
  final VoidCallback onToggleRotation;
  final VoidCallback onBookmark;
  final VoidCallback onShowBookmarks;
  final VoidCallback onShowChapters;
  final VoidCallback onToTop;

  @override
  Widget build(BuildContext context) => Positioned.fill(
        child: Column(
          children: [
            _Veil(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(4, 6, 8, 12),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: onClose,
                        icon: const Icon(LucideIcons.arrowLeft,
                            color: Colors.white),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              seriesTitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: KagamiType.label(
                                size: 11,
                                color: Colors.white54,
                              ),
                            ),
                            Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: KagamiType.title(15,
                                  weight: 700, color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: context.l10n.readerBookmarkThisPage,
                        onPressed: onBookmark,
                        icon: const Icon(LucideIcons.bookmarkPlus,
                            color: Colors.white),
                      ),
                      IconButton(
                        tooltip: context.l10n.readerBookmarks,
                        onPressed: onShowBookmarks,
                        icon: const Icon(LucideIcons.bookmark,
                            color: Colors.white),
                      ),
                      IconButton(
                        tooltip: context.l10n.readerHowToRead,
                        onPressed: () => _showSettings(context),
                        icon: const Icon(LucideIcons.settings2,
                            color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const Spacer(),
            _Veil(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const SizedBox(width: 4),
                          Text(
                            '${page + 1}',
                            style: KagamiType.figure(12.5,
                                color: Colors.white70),
                          ),
                          Expanded(
                            child: Slider(
                              value: page.clamp(0, pageCount - 1).toDouble(),
                              max: (pageCount - 1).toDouble(),
                              divisions: pageCount > 1 ? pageCount - 1 : null,
                              label: '${page + 1} / $pageCount',
                              onChanged: (value) => onSeek(value.round()),
                            ),
                          ),
                          Text(
                            '$pageCount',
                            style: KagamiType.figure(12.5,
                                color: Colors.white70),
                          ),
                          const SizedBox(width: 4),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _ChapterPill(
                              title: title,
                              position: '$chapterNumber/$chapterCount',
                              onPrevious: onPrevious,
                              onNext: onNext,
                              onTap: onShowChapters,
                            ),
                          ),
                          const SizedBox(width: 10),
                          _RoundAction(
                            icon: LucideIcons.chevronUp,
                            tooltip: context.l10n.readerToTop,
                            onTap: onToTop,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      );

  void _showSettings(BuildContext context) => showKagamiSheet<void>(
        context,
        title: context.l10n.readerHowToRead,
        scrollable: true,
        builder: (context) => _ReaderSettingsSheet(
          settings: settings,
          rotationLocked: rotationLocked,
          onChanged: onSettings,
          onToggleRotation: onToggleRotation,
        ),
      );
}

/// Il velo sotto le barre: un gradiente, non una fascia piena, perché la
/// tavola sotto deve continuare a vedersi.
class _Veil extends StatelessWidget {
  const _Veil({required this.begin, required this.end, required this.child});

  final Alignment begin;
  final Alignment end;
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: begin,
            end: end,
            colors: [
              Colors.black.withValues(alpha: 0.88),
              Colors.black.withValues(alpha: 0.72),
              Colors.transparent,
            ],
            stops: const [0, 0.65, 1],
          ),
        ),
        child: child,
      );
}

/// La pastiglia del capitolo: indietro, il nome con la sua posizione, avanti.
/// Toccando il centro si apre l'elenco.
class _ChapterPill extends StatelessWidget {
  const _ChapterPill({
    required this.title,
    required this.position,
    required this.onPrevious,
    required this.onNext,
    required this.onTap,
  });

  final String title;
  final String position;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Container(
        height: 52,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
        ),
        child: Row(
          children: [
            IconButton(
              tooltip: context.l10n.readerPreviousChapter,
              onPressed: onPrevious,
              icon: const Icon(LucideIcons.chevronLeft, color: Colors.white),
            ),
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onTap,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: KagamiType.title(14,
                            weight: 700, color: Colors.white),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      position,
                      style: KagamiType.figure(12, color: Colors.white54),
                    ),
                    const Icon(LucideIcons.chevronDown,
                        size: 16, color: Colors.white54),
                  ],
                ),
              ),
            ),
            IconButton(
              tooltip: context.l10n.readerNextChapterTooltip,
              onPressed: onNext,
              icon: const Icon(LucideIcons.chevronRight, color: Colors.white),
            ),
          ],
        ),
      );
}
