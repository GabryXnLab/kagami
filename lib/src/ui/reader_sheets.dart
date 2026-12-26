/// Lettore: elenco dei capitoli e impostazioni di lettura.
part of 'reader_screen.dart';

/// L'elenco dei capitoli dentro il lettore, con la sua ricerca: su una serie
/// di duecento capitoli scorrere fino al numero che si cerca è il gesto più
/// lungo dell'app.
class _ChaptersSheet extends StatefulWidget {
  const _ChaptersSheet({
    required this.chapters,
    required this.read,
    required this.currentId,
    required this.onPick,
  });

  final List<ChapterEntry> chapters;
  final Set<String> read;
  final String currentId;
  final ValueChanged<String> onPick;

  @override
  State<_ChaptersSheet> createState() => _ChaptersSheetState();
}

class _ChaptersSheetState extends State<_ChaptersSheet> {
  String _query = '';
  bool _newestFirst = true;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    final muted = context.tokens.muted;
    final query = _query.trim().toLowerCase();
    final chapters = widget.chapters
        .where((chapter) =>
            query.isEmpty || chapter.label().toLowerCase().contains(query))
        .toList();
    if (_newestFirst) chapters.sort((a, b) => b.order.compareTo(a.order));

    final current =
        widget.chapters.indexWhere((row) => row.id == widget.currentId) + 1;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  autofocus: false,
                  onChanged: (value) => setState(() => _query = value),
                  decoration: InputDecoration(
                    hintText: context.l10n.readerSearchChapter,
                    prefixIcon: const Icon(LucideIcons.search, size: 18),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              KIconAction(
                icon: _newestFirst
                    ? LucideIcons.arrowDownWideNarrow
                    : LucideIcons.arrowUpWideNarrow,
                tooltip: _newestFirst
                    ? context.l10n.readerNewestFirst
                    : context.l10n.readerOldestFirst,
                onPressed: () => setState(() => _newestFirst = !_newestFirst),
              ),
            ],
          ),
        ),
        Flexible(
          child: ListView.builder(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
            itemCount: chapters.length,
            itemBuilder: (context, index) {
              final chapter = chapters[index];
              final selected = chapter.id == widget.currentId;
              final read = widget.read.contains(chapter.id);
              return Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: KPress(
                  onTap: () => widget.onPick(chapter.id),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                    decoration: BoxDecoration(
                      color: selected ? scheme.primary : Colors.transparent,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          read ? LucideIcons.bookCheck : LucideIcons.book,
                          size: 17,
                          color: selected
                              ? scheme.onPrimary
                              : read
                                  ? context.tokens.success
                                  : muted,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            chapter.label(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: KagamiType.title(
                              14.5,
                              weight: selected ? 700 : 500,
                              color: selected
                                  ? scheme.onPrimary
                                  : read
                                      ? muted
                                      : scheme.onSurface,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        Divider(height: 1, color: context.tokens.line),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          // Il numero ha il suo stile dentro una frase che ogni lingua ordina
          // a modo suo: si traduce con un segnaposto e lo si rimette qui.
          child: Builder(builder: (context) {
            const mark = '\u{E000}';
            final parts = context.l10n
                .readerReadingNow(mark, widget.chapters.length)
                .split(mark);
            return Text.rich(
              TextSpan(
                style: KagamiType.body(13, color: muted),
                children: [
                  TextSpan(text: parts.first),
                  TextSpan(
                    text: '$current',
                    style: KagamiType.figure(13, color: scheme.onSurface),
                  ),
                  TextSpan(text: parts.skip(1).join()),
                ],
              ),
            );
          }),
        ),
      ],
    );
  }
}

/// Come si legge: le impostazioni della serie, raccolte in un foglio invece
/// che sparse sopra la tavola.
class _ReaderSettingsSheet extends StatefulWidget {
  const _ReaderSettingsSheet({
    required this.settings,
    required this.rotationLocked,
    required this.onChanged,
    required this.onToggleRotation,
  });

  final ReaderSettings settings;
  final bool rotationLocked;
  final ValueChanged<ReaderSettings> onChanged;
  final VoidCallback onToggleRotation;

  @override
  State<_ReaderSettingsSheet> createState() => _ReaderSettingsSheetState();
}

class _ReaderSettingsSheetState extends State<_ReaderSettingsSheet> {
  late ReaderSettings _settings = widget.settings;
  late bool _rotationLocked = widget.rotationLocked;

  void _apply(ReaderSettings settings) {
    setState(() => _settings = settings);
    widget.onChanged(settings);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final continuous = _settings.mode == ReaderMode.continuous;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          KSection(l10n.readerMode),
          KSegmented(
            options: [l10n.readerModeStrip, l10n.readerModePage],
            icons: const [LucideIcons.gripHorizontal, LucideIcons.square],
            index: continuous ? 0 : 1,
            onChanged: (index) => _apply(
              _settings.copyWith(
                mode: index == 0 ? ReaderMode.continuous : ReaderMode.paged,
              ),
            ),
          ),
          const SizedBox(height: 22),
          if (!continuous) ...[
            KSection(l10n.readerDirection),
            KSegmented(
              options: [l10n.readerDirectionLtr, l10n.readerDirectionRtl],
              index:
                  _settings.direction == ReaderDirection.rightToLeft ? 1 : 0,
              onChanged: (index) => _apply(
                _settings.copyWith(
                  direction: index == 1
                      ? ReaderDirection.rightToLeft
                      : ReaderDirection.leftToRight,
                ),
              ),
            ),
            const SizedBox(height: 22),
            KSection(l10n.readerFit),
            KSegmented(
              options: [for (final fit in ReaderFit.values) fit.label],
              index: _settings.fit.index,
              onChanged: (index) =>
                  _apply(_settings.copyWith(fit: ReaderFit.values[index])),
            ),
            const SizedBox(height: 22),
          ],
          KSection(l10n.readerBackground),
          KSegmented(
            options: [
              for (final background in ReaderBackground.values) background.label,
            ],
            index: _settings.background.index,
            onChanged: (index) => _apply(
              _settings.copyWith(background: ReaderBackground.values[index]),
            ),
          ),
          const SizedBox(height: 22),
          KSection(l10n.readerBrightness),
          Slider(
            value: _settings.brightness,
            min: 0.25,
            onChanged: (value) =>
                _apply(_settings.copyWith(brightness: value)),
          ),
          if (continuous) ...[
            const SizedBox(height: 6),
            KSection(
              l10n.readerAutoScroll,
              trailing: Text(
                _settings.autoScroll == 0
                    ? l10n.readerAutoScrollOff
                    : l10n.readerAutoScrollRate(_settings.autoScroll.round()),
                style: KagamiType.label(size: 12, color: context.tokens.muted),
              ),
            ),
            Slider(
              value: _settings.autoScroll,
              max: 12,
              divisions: 12,
              onChanged: (value) =>
                  _apply(_settings.copyWith(autoScroll: value)),
            ),
          ],
          const SizedBox(height: 14),
          KGroup(
            children: [
              _Toggle(
                icon: LucideIcons.hash,
                label: l10n.readerShowPageNumber,
                value: _settings.showPageNumber,
                onChanged: (value) =>
                    _apply(_settings.copyWith(showPageNumber: value)),
              ),
              _Toggle(
                icon: LucideIcons.listOrdered,
                label: l10n.readerShowProgress,
                value: _settings.showProgress,
                onChanged: (value) =>
                    _apply(_settings.copyWith(showProgress: value)),
              ),
              _Toggle(
                icon: LucideIcons.arrowUp,
                label: l10n.readerShowScrollTop,
                value: _settings.showScrollTop,
                onChanged: (value) =>
                    _apply(_settings.copyWith(showScrollTop: value)),
              ),
              _Toggle(
                icon: LucideIcons.lightbulb,
                label: l10n.readerKeepAwake,
                value: _settings.keepAwake,
                onChanged: (value) =>
                    _apply(_settings.copyWith(keepAwake: value)),
              ),
              if (!continuous)
                _Toggle(
                  icon: LucideIcons.bookOpen,
                  label: l10n.readerDoublePage,
                  value: _settings.doublePage,
                  onChanged: (value) =>
                      _apply(_settings.copyWith(doublePage: value)),
                ),
              _Toggle(
                icon: LucideIcons.rotateCcw,
                label: l10n.readerLockRotation,
                value: _rotationLocked,
                onChanged: (_) {
                  setState(() => _rotationLocked = !_rotationLocked);
                  widget.onToggleRotation();
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Toggle extends StatelessWidget {
  const _Toggle({
    required this.icon,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => KTile(
        icon: icon,
        title: label,
        onTap: () => onChanged(!value),
        trailing: Switch(value: value, onChanged: onChanged),
      );
}
