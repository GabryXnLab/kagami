/// Scheda della serie: i numeri, lo scaffale e il voto.
part of 'series_screen.dart';

/// I numeri della serie: quanti capitoli, quanti letti, quanto manca, che
/// voto le è stato dato.
class _Numbers extends StatelessWidget {
  const _Numbers({required this.signals});

  final SeriesSignals signals;

  @override
  Widget build(BuildContext context) {
    final entry = signals.entry;
    return KCard(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: KFigureRow(
        children: [
          // Tutti, non solo gli archiviati: fra i letti ci sono anche quelli
          // mai scaricati, e un «Letti» più grande di «Capitoli» non si legge.
          KFigure(
            value: '${math.max(entry.chapterCount, entry.archivedChapterCount)}',
            label: context.l10n.seriesFigureChapters,
          ),
          KFigure(
            value: '${signals.readCount}',
            label: context.l10n.seriesFigureRead,
          ),
          KFigure(
            value: '${(signals.fraction * 100).round()}%',
            label: context.l10n.seriesFigureProgress,
          ),
          KFigure(
            value: signals.state.rating == null
                ? '—'
                : '${signals.state.rating}',
            label: context.l10n.seriesFigureRating,
            tint: signals.state.rating == null
                ? context.tokens.muted
                : ratingTint(context, signals.state.rating!),
          ),
        ],
      ),
    );
  }
}

/// Lo scaffale: stato, preferito, voto, raccolte, note. Sono le cose che si
/// cambiano stando sulla scheda, non leggendo.
class _Shelf extends ConsumerWidget {
  const _Shelf({required this.signals});

  final SeriesSignals signals;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = signals.state;
    final key = signals.entry.key;
    final reading = ref.read(readingProvider.notifier);
    final notes = state.notes ?? '';
    final chapters = ref.watch(seriesChaptersProvider(key)).value?.index.chapters ??
        const <ChapterEntry>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        KSection(context.l10n.seriesMyShelf),
        KChipBar(
          children: [
            for (final entry in shelfLabels.entries)
              KChip(
                label: entry.value,
                icon: shelfIcons[entry.key],
                active: entry.key == state.status,
                onTap: () => reading.setStatus(key, entry.key),
              ),
          ],
        ),
        const SizedBox(height: 12),
        KCard(
          padding: EdgeInsets.zero,
          child: KTile(
            icon: LucideIcons.bookMarked,
            title: context.l10n.seriesReachedTitle,
            subtitle:
                reachedLabel(chapters, state) ?? context.l10n.seriesReachedNone,
            trailing: Icon(
              LucideIcons.pencil,
              size: 18,
              color: context.tokens.muted,
            ),
            onTap: () => editReached(context, ref, key, chapters, state),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: KGhostButton(
                label: state.favorite
                    ? context.l10n.seriesFavoriteOn
                    : context.l10n.seriesFavoriteOff,
                icon: state.favorite ? LucideIcons.heart : LucideIcons.heart,
                expand: true,
                height: 46,
                onPressed: () => reading.toggleFavorite(key),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: KGhostButton(
                label: state.rating == null
                    ? context.l10n.seriesRatingButton
                    : context.l10n.seriesRatingOutOfTen(state.rating!),
                icon: LucideIcons.star,
                expand: true,
                height: 46,
                onPressed: () => _rate(context, ref, key, state.rating),
              ),
            ),
            const SizedBox(width: 10),
            KIconAction(
              icon: LucideIcons.listPlus,
              tooltip: context.l10n.seriesCollections,
              size: 46,
              onPressed: () => showCollectionSheet(context, [key]),
            ),
            const SizedBox(width: 10),
            KIconAction(
              icon: LucideIcons.notebookPen,
              tooltip: context.l10n.seriesNotes,
              size: 46,
              active: notes.isNotEmpty,
              onPressed: () => _editNotes(context, ref, key, state.notes),
            ),
          ],
        ),
        if (notes.isNotEmpty) ...[
          const SizedBox(height: 12),
          KCard(
            color: context.colors.surfaceContainerHigh,
            padding: const EdgeInsets.all(14),
            onTap: () => _editNotes(context, ref, key, notes),
            child: Text(notes, style: KagamiType.body(13)),
          ),
        ],
      ],
    );
  }

  static Future<void> _rate(
    BuildContext context,
    WidgetRef ref,
    String key,
    int? current,
  ) async {
    final chosen = await showRatingSheet(context, current);
    if (chosen == null) return;
    await ref
        .read(readingProvider.notifier)
        .setRating(key, chosen < 0 ? null : chosen);
  }

  Future<void> _editNotes(
    BuildContext context,
    WidgetRef ref,
    String key,
    String? current,
  ) async {
    final controller = TextEditingController(text: current ?? '');
    final saved = await showKagamiSheet<String>(
      context,
      title: context.l10n.seriesNotes,
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: controller,
              maxLines: 6,
              autofocus: true,
              decoration: InputDecoration(
                hintText: context.l10n.seriesNotesHint,
              ),
            ),
            const SizedBox(height: 16),
            KButton(
              label: context.l10n.seriesSave,
              expand: true,
              onPressed: () => Navigator.of(context).pop(controller.text),
            ),
          ],
        ),
      ),
    );
    controller.dispose();
    if (saved == null) return;
    await ref.read(readingProvider.notifier).setNotes(key, saved);
  }
}

/// Il foglio del voto, anche per chi non è sulla scheda: il voto scelto, -1
/// per toglierlo, `null` se lo si chiude senza scegliere.
Future<int?> showRatingSheet(BuildContext context, int? current) =>
    showKagamiSheet<int>(
      context,
      title: context.l10n.seriesRatingSheetTitle,
      builder: (context) => _RatingSheet(current: current),
    );

/// Il voto da 1 a 10: una fila di dieci celle che si riempie fino al valore,
/// da toccare o da percorrere col dito. Il numero grande e la parola sopra
/// dicono cosa si sta per dare prima di confermarlo, perché un voto dato per
/// sbaglio con un tocco solo è un voto che nessuno corregge.
class _RatingSheet extends StatefulWidget {
  const _RatingSheet({required this.current});

  final int? current;

  @override
  State<_RatingSheet> createState() => _RatingSheetState();
}

class _RatingSheetState extends State<_RatingSheet> {
  List<String> _words(AppLocalizations l10n) => [
        l10n.seriesRatingWord1,
        l10n.seriesRatingWord2,
        l10n.seriesRatingWord3,
        l10n.seriesRatingWord4,
        l10n.seriesRatingWord5,
        l10n.seriesRatingWord6,
        l10n.seriesRatingWord7,
        l10n.seriesRatingWord8,
        l10n.seriesRatingWord9,
        l10n.seriesRatingWord10,
      ];

  late int? _value = widget.current;

  void _pick(double dx, double width) {
    final value = (dx / width * 10).floor().clamp(0, 9) + 1;
    if (value == _value) return;
    HapticFeedback.selectionClick();
    setState(() => _value = value);
  }

  @override
  Widget build(BuildContext context) {
    final value = _value;
    final muted = context.tokens.muted;
    final tint = value == null ? muted : ratingTint(context, value);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 180),
                style: KagamiType.figure(56, color: tint, height: 1),
                child: Text(value == null ? '—' : '$value'),
              ),
              const SizedBox(width: 6),
              Padding(
                padding: const EdgeInsets.only(bottom: 7),
                child: Text('/10', style: KagamiType.figure(20, color: muted)),
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 160),
                  child: Text(
                    value == null
                        ? context.l10n.seriesRatingNone
                        : _words(context.l10n)[value - 1],
                    key: ValueKey(value),
                    style: KagamiType.title(17, weight: 700, color: tint),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapDown: (details) => _pick(details.localPosition.dx, width),
                onHorizontalDragStart: (details) =>
                    _pick(details.localPosition.dx, width),
                onHorizontalDragUpdate: (details) =>
                    _pick(details.localPosition.dx, width),
                // Alta quanto la cella scelta: la fila non deve crescere
                // quando si dà il primo voto.
                child: SizedBox(
                  height: 56,
                  child: Row(
                    children: [
                      for (var cell = 1; cell <= 10; cell++) ...[
                        if (cell > 1) const SizedBox(width: 5),
                        Expanded(child: _RatingCell(cell: cell, value: value)),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                context.l10n.seriesRatingHint,
                style: KagamiType.body(12, color: muted),
              ),
              if (widget.current != null)
                Text(
                  context.l10n.seriesRatingBefore(widget.current!),
                  style: KagamiType.body(12, color: muted),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              if (widget.current != null) ...[
                Expanded(
                  child: KGhostButton(
                    label: context.l10n.seriesRatingRemove,
                    icon: LucideIcons.eraser,
                    expand: true,
                    onPressed: () => Navigator.of(context).pop(-1),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                flex: 2,
                child: KButton(
                  label: context.l10n.seriesRatingSave,
                  icon: LucideIcons.star,
                  expand: true,
                  tone: value == null ? null : tint,
                  onPressed: value == null || value == widget.current
                      ? null
                      : () => Navigator.of(context).pop(value),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RatingCell extends StatelessWidget {
  const _RatingCell({required this.cell, required this.value});

  final int cell;
  final int? value;

  @override
  Widget build(BuildContext context) {
    final rating = value;
    final tint =
        rating != null && cell <= rating ? ratingTint(context, rating) : null;
    return AnimatedContainer(
      // Le celle si accendono una dopo l'altra, da sinistra: si vede
      // riempirsi la fila invece di un blocco che cambia colore.
      duration: Duration(milliseconds: 120 + cell * 12),
      curve: Curves.easeOutCubic,
      height: cell == rating ? 56 : 48,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: tint ?? context.colors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        '$cell',
        style: KagamiType.figure(
          15,
          color: tint == null
              ? context.tokens.muted
              : tint.computeLuminance() > 0.45
                  ? Colors.black
                  : Colors.white,
        ),
      ),
    );
  }
}
