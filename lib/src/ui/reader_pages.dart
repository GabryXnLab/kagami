/// Lettore: messaggi, segnaposto e pezzi che stanno sopra le tavole.
part of 'reader_screen.dart';

class _ReaderMessage extends StatelessWidget {
  const _ReaderMessage(this.message, {this.onVerify});

  final String message;

  /// La verifica del sito, se è lei che ha fermato il capitolo.
  final Future<void> Function()? onVerify;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(backgroundColor: Colors.transparent),
        body: Padding(
          padding: const EdgeInsets.all(32),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: KagamiType.body(14, color: Colors.white70),
                ),
                if (onVerify case final verify?) ...[
                  const SizedBox(height: 14),
                  KRetryButton(
                    label: context.l10n.archiveImportVerify,
                    icon: LucideIcons.shieldCheck,
                    foreground: Colors.white70,
                    onPressed: verify,
                  ),
                ],
              ],
            ),
          ),
        ),
      );
}

/// Una tavola di Drive che la rete non ha portato.
///
/// Le tavole già scese restano visibili tutt'intorno: l'avviso sta solo su
/// quelle che mancano, e se ne va da solo quando la rete torna — il magazzino
/// delle fasce le riprova e al posto dell'avviso ricompare l'attesa. Il
/// pulsante serve a chi non vuole aspettare il prossimo tentativo.
class _OfflinePage extends StatelessWidget {
  const _OfflinePage({this.centered = false});

  final bool centered;

  @override
  Widget build(BuildContext context) {
    const muted = Colors.white54;
    final notice = Padding(
      padding: EdgeInsets.fromLTRB(32, centered ? 48 : 16, 32, 48),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(LucideIcons.cloudOff, color: muted),
          const SizedBox(height: 10),
          Text(
            context.l10n.readerPageNotDownloaded,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white70,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            context.l10n.readerPageOfflineHint,
            textAlign: TextAlign.center,
            style: TextStyle(color: muted, fontSize: 12),
          ),
          const SizedBox(height: 10),
          KRetryButton(
            label: context.l10n.readerRetryNow,
            foreground: Colors.white70,
            onPressed: () => retryOffline(context, () async => PageBandCache.instance.retryFailed()),
          ),
        ],
      ),
    );
    return Align(
      alignment: centered ? Alignment.center : Alignment.topCenter,
      child: notice,
    );
  }
}

/// Il posto di una tavola che si sta ancora aprendo. L'indicatore sta in alto
/// perché una tavola di un manhwa è alta quanto dieci schermate: al centro
/// finirebbe fuori dallo schermo proprio mentre la si aspetta.
/// I numeri di [ReaderProbe], sopra la tavola, finché la misura è accesa.
/// Si rileggono una volta al secondo: aggiornarli a ogni fotogramma
/// sarebbe proprio il lavoro che si sta cercando di misurare.
class _ProbeReadout extends StatefulWidget {
  const _ProbeReadout();

  @override
  State<_ProbeReadout> createState() => _ProbeReadoutState();
}

class _ProbeReadoutState extends State<_ProbeReadout> {
  final ReaderProbe _probe = ReaderProbe.instance;
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    _probe.enabled.addListener(_sync);
    _sync();
  }

  @override
  void dispose() {
    _probe.enabled.removeListener(_sync);
    _tick?.cancel();
    super.dispose();
  }

  void _sync() {
    _tick?.cancel();
    _tick = _probe.on
        ? Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}))
        : null;
    if (mounted) setState(() {});
  }

  static String _ms(Duration value) =>
      (value.inMicroseconds / 1000).toStringAsFixed(1);

  @override
  Widget build(BuildContext context) {
    if (!_probe.on) return const SizedBox.shrink();
    final p = _probe;
    final bands = p.bands == 0 ? 1 : p.bands;
    final l10n = context.l10n;
    final lines = [
      l10n.readerProbeFrames('${p.frames}', _ms(p.budget)),
      l10n.readerProbeSlow('${p.slowBuild}', _ms(p.worstBuild),
          '${p.slowRaster}', _ms(p.worstRaster)),
      l10n.readerProbeLate('${p.lateStarts}', _ms(p.worstStart)),
      l10n.readerProbeScroll(
          '${p.scrollFrames}', '${p.missedFrames}', _ms(p.worstGap)),
      l10n.readerProbeSources('${p.tileBands}', '${p.wholeBands}',
          '${p.phoneBands}', '${p.phoneTiled}'),
      l10n.readerProbeNative(
          '${p.bands}', '${p.textureBands}', '${p.pageDecodes}'),
      l10n.readerProbeDecode(
          _ms(p.decodeTotal ~/ bands),
          _ms(p.decodeWorst),
          _ms(p.nativeTotal ~/ bands),
          _ms(p.nativeWorst)),
      l10n.readerProbeMemory(_ms(p.copyWorst), '${p.gcCount}',
          '${p.gcMillis}', '${p.blockingCount}', '${p.blockingMillis}'),
      l10n.readerProbeWaits('${p.driveWaits}', '${p.wholeDecodes}'),
      l10n.readerProbeJumps('${p.corrections}', '${p.jumps}',
          p.jumped.toStringAsFixed(0)),
    ];
    return Positioned(
      left: 8,
      top: MediaQuery.paddingOf(context).top + 8,
      child: GestureDetector(
        // Un tocco azzera: si misura da un punto preciso del capitolo.
        onTap: () => setState(p.reset),
        child: RepaintBoundary(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.72),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Text(
                lines.join('\n'),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  height: 1.35,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PageWaiting extends StatelessWidget {
  const _PageWaiting();

  @override
  Widget build(BuildContext context) => const Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: EdgeInsets.only(top: 56),
          child: SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Colors.white24,
            ),
          ),
        ),
      );
}

/// Una tavola che non si vede è un riquadro con il motivo: il capitolo resta
/// leggibile per il resto, e il motivo dice se manca il file — la
/// sincronizzazione può essere a metà — o se il file c'è e non si apre.
class _MissingPage extends StatelessWidget {
  const _MissingPage(this.reason, {this.onVerify});

  final String reason;

  /// La verifica del sito, se è lei che manca: una volta sola, a un tocco.
  final Future<void> Function()? onVerify;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(48),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(LucideIcons.imageOff, color: Colors.white38),
              const SizedBox(height: 8),
              Text(
                reason,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white38, fontSize: 12),
              ),
              if (onVerify case final verify?) ...[
                const SizedBox(height: 10),
                KRetryButton(
                  label: context.l10n.archiveImportVerify,
                  icon: LucideIcons.shieldCheck,
                  foreground: Colors.white70,
                  onPressed: verify,
                ),
              ],
            ],
          ),
        ),
      );
}

/// Il numero di pagina mentre i comandi sono nascosti: dice a che punto si è
/// senza occupare lo schermo.
class _PageNumber extends StatelessWidget {
  const _PageNumber({required this.page, required this.total});

  final int page;
  final int total;

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            child: Text(
              '${page + 1} / $total',
              style: KagamiType.figure(11.5, color: Colors.white70),
            ),
          ),
        ),
      );
}

/// Un'azione rotonda sopra la tavola, scura perché non deve illuminare la
/// pagina che copre.
class _RoundAction extends StatelessWidget {
  const _RoundAction({
    required this.icon,
    required this.onTap,
    this.tooltip,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final button = KPress(
      onTap: onTap,
      child: Opacity(
        opacity: onTap == null ? 0.35 : 1,
        child: Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.10),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
          ),
          child: Icon(icon, size: 19, color: Colors.white),
        ),
      ),
    );
    return tooltip == null ? button : Tooltip(message: tooltip!, child: button);
  }
}

class _ChapterFooter extends StatelessWidget {
  const _ChapterFooter({required this.label, required this.onNext});

  /// Fissa perché la lista conosce l'altezza di ogni elemento prima di
  /// costruirlo, e il piede è uno di quelli.
  static const double height = 220;

  final String? label;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (onNext == null)
              Text(
                context.l10n.readerLastChapterOnPhone,
                textAlign: TextAlign.center,
                style: KagamiType.body(13.5, color: Colors.white54),
              )
            else ...[
              Text(
                context.l10n.readerNextChapter,
                style:
                    KagamiType.overline(size: 10.5, color: Colors.white38),
              ),
              const SizedBox(height: 12),
              KButton(
                label: label ?? context.l10n.readerContinue,
                icon: LucideIcons.arrowDown,
                onPressed: onNext,
              ),
            ],
          ],
        ),
      );
}
