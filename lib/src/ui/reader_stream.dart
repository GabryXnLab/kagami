// Lettura in streaming nel lettore (FASE-B6, punto 3): un capitolo non
// scaricato che il sito offre si apre con le tavole di SiteChapterStore.
import 'dart:async';
import 'dart:io';

import 'package:collection/collection.dart';
import 'package:flutter/widgets.dart' show BuildContext;
import 'package:kagami_archive/drive.dart' show isNetworkFailure;
import 'package:kagami_archive/http.dart' show CloudflareChallenge;
import 'package:kagami_archive/model.dart';
import 'package:kagami_archive/providers.dart' as site;

import '../data/library.dart' show isRemote;
import '../data/site_stream.dart';
import '../format/malf.dart' show ChapterEntry, PageEntry, SeriesIndex;
import '../l10n.dart';
import 'archive_flow.dart' show InspectedSeries, archiveErrorText, siteBrokenText;
import 'browser_check_page.dart' show BrowserCheckPage, BrowserPass;

/// Il capitolo da chiedere al sito: chi apre il lettore lo risolve.
class StreamedChapter {
  const StreamedChapter(this.provider, this.seriesId, this.chapter);

  final site.Provider provider;
  final String seriesId;
  final Chapter chapter;
}

/// Il capitolo [chapterId] della serie [seriesKey] sul sito di [provider].
///
/// La cartella della cache prende l'id della serie dalla chiave MALF
/// (`<sito>:<id>`), che c'è anche senza rete: un capitolo già tutto in cache
/// si apre così senza chiedere al sito la pagina della serie, che serve solo
/// per l'indirizzo del capitolo.
Future<StreamedChapter> streamTarget({
  required SiteChapterStore store,
  required site.Provider provider,
  required String seriesKey,
  required String chapterId,
  required Future<Series> Function() series,
}) async {
  final seriesId = seriesKey.substring(seriesKey.indexOf(':') + 1);
  if (store.isCachedOffline(provider.id, seriesId, chapterId)) {
    return StreamedChapter(provider, seriesId, Chapter(chapterId, '', '', ''));
  }
  final chapter = (await series()).chapters.firstWhereOrNull((row) => row.id == chapterId) ??
      (throw StateError('Il sito non elenca più il capitolo $chapterId'));
  return StreamedChapter(provider, seriesId, chapter);
}

/// I capitoli di una serie che il lettore può chiedere al sito: quelli non
/// scaricati, con [series] che dà l'elenco del sito solo se serve.
class StreamSource {
  StreamSource({
    required this.store,
    required this.provider,
    required this.seriesKey,
    required this.seriesUrl,
    required this.series,
  });

  final SiteChapterStore store;
  final site.Provider provider;
  final String seriesKey;

  /// La pagina della serie sul sito: la legge il precarico, e lì si fa la
  /// verifica anti-bot.
  final String seriesUrl;

  /// La serie letta come «Scarica», che se il sito lo chiede fa comparire la
  /// verifica: la sua [InspectedSeries.pass] passa alle tavole.
  final Future<InspectedSeries> Function() series;

  Future<Series>? _listed;

  String get seriesId => seriesKey.substring(seriesKey.indexOf(':') + 1);

  /// La chiave del capitolo per [SiteChapterStore.trim].
  String keyOf(String chapterId) => SiteChapterStore.keyOf(provider.id, seriesId, chapterId);

  /// Le tavole di [provider] passano con la verifica [pass].
  void usePass(BrowserPass pass) => store.usePass(provider, (userAgent: pass.userAgent, cookies: pass.cookies));

  /// L'elenco del sito, una volta per lettura. Senza [ask] (il precarico)
  /// non si mostra niente: la pagina si chiede col client dello store, e un
  /// sito che vuole la verifica fa fallire il precarico invece di aprire
  /// una WebView sopra a ciò che si sta leggendo.
  Future<Series> _series({required bool ask}) {
    if (_listed case final known?) return known;
    final pending = ask
        ? series().then((inspected) {
            if (inspected.pass case final pass?) usePass(pass);
            return inspected.series;
          })
        : store.fetchSeries(provider, seriesUrl);
    _listed = pending;
    pending.then<void>((_) {}, onError: (Object _) {
      if (identical(_listed, pending)) _listed = null;
    });
    return pending;
  }

  Future<StreamedChapter> target(String chapterId, {bool ask = true}) => streamTarget(
        store: store,
        provider: provider,
        seriesKey: seriesKey,
        chapterId: chapterId,
        series: () => _series(ask: ask),
      );
}

/// La verifica anti-bot del sito di [source], nella WebView, dalla pagina
/// della serie: superata, le tavole passano con i suoi cookie. Falso se il
/// sito non ne ha una o l'utente la chiude.
Future<bool> verifySite(BuildContext context, StreamSource source) async {
  final gate = source.provider.browser;
  if (gate == null) return false;
  final pass = await BrowserCheckPage.open(
    context,
    source.provider.canonical(source.seriesUrl),
    gate.hosts,
    ready: gate.seriesReady,
  );
  if (pass == null) return false;
  source.usePass(pass);
  return true;
}

/// I capitoli fra cui il lettore va avanti e indietro: con un sito anche
/// quelli non scaricati, che si leggono da lì; il numero e il totale del
/// capitolo si contano su questi.
List<ChapterEntry> readingOrder(SeriesIndex index, {required bool streaming}) =>
    (streaming ? index.chapters : index.readable).sorted((a, b) => a.order.compareTo(b.order));

/// Se [chapter] si legge dal sito: lo scaricato (telefono o Drive) vince.
bool readsFromSite(ChapterEntry chapter, {required bool streaming}) => streaming && !chapter.isReadable;

/// Se precaricare dal sito il capitolo dopo: su una rete a consumo solo con
/// «precarica anche con i dati» ([onData]). [metered] nullo vuol dire che
/// non si sa, e l'app oggi non lo sa mai: si precarica.
bool mayPrefetchAhead({bool? metered, required bool onData}) => metered != true || onData;

/// Quante tavole alla fine del capitolo fanno partire il precarico del dopo.
const int streamAheadPages = 3;

/// I capitoli in streaming di una lettura: quello aperto, il precarico del
/// successivo e la pulizia della cache all'apertura del lettore e a ogni
/// capitolo chiuso, che non butta mai né l'uno né l'altro.
class StreamReading {
  StreamReading(this.source, {required this.maxBytes, required this.mayPrefetch});

  final StreamSource source;
  final int maxBytes;

  /// Letto al momento di partire: rete e impostazione possono cambiare.
  final bool Function() mayPrefetch;

  final Map<String, Future<StreamedPages>> _opened = {};

  /// Il capitolo che si sta precaricando, e quello dalla cui fine è partito.
  String? _ahead;
  String? _armed;

  String? get ahead => _ahead;

  /// Apre [chapterId] dal sito e ne mette in coda le tavole, da quella che
  /// [from] dà per il numero di tavole: una volta per capitolo.
  /// Senza [ask] (il precarico) non si fa comparire la verifica del sito.
  Future<StreamedPages> open(String chapterId, {int Function(int count)? from, bool ask = true}) =>
      _opened[chapterId] ??= () async {
        final opened = await openStreamed(source.store, await source.target(chapterId, ask: ask));
        if (opened.files.isNotEmpty) {
          source.store.prefetch(opened.chapter, from: from?.call(opened.files.length) ?? 0);
        }
        return opened;
      }();

  /// All'apertura del lettore su [chapterId]: la cache torna nel tetto.
  Future<void> start(String chapterId) => _trim({chapterId});

  /// Si è a [page] (da 0) di [count] tavole di [chapterId]: fra le ultime
  /// [streamAheadPages], e con le tavole del capitolo tutte pronte o in
  /// errore se è dal sito, si precarica [next] se non è scaricato.
  void onPage(String chapterId, {required int page, required int count, ChapterEntry? next}) {
    if (next == null || next.isReadable || _armed == chapterId) return;
    if (count - 1 - page > streamAheadPages) return;
    _armed = chapterId;
    final current = _opened[chapterId];
    final settled = current == null ? Future<void>.value() : current.then((opened) => source.store.settled(opened.chapter));
    unawaited(settled.then((_) {
      if (_armed != chapterId || !mayPrefetch()) return;
      _ahead = next.id;
      // Un precarico fallito non resta: aprendo il capitolo si riprova.
      unawaited(open(next.id, ask: false).then<void>((_) {}, onError: (Object _) {
        if (_ahead == next.id) _opened.remove(next.id);
      }));
    }, onError: (Object _) {}));
  }

  /// Si lascia [from] per [to] (nullo: si chiude il lettore). Se [from] era
  /// dal sito la cache torna nel tetto, tenendo il capitolo aperto e quello
  /// in precarico.
  Future<void> leave(String from, {String? to}) {
    final streamed = _opened.containsKey(from);
    final current = to ?? from;
    if (to == _ahead) _ahead = null;
    _armed = null;
    _opened.removeWhere((id, _) => id != current && id != _ahead);
    return streamed ? _trim({current}) : Future.value();
  }

  /// Dimentica l'apertura fallita di [chapterId], perché la si rifaccia:
  /// dopo la verifica del sito.
  void forget(String chapterId) {
    _opened.remove(chapterId);
  }

  Future<void> _trim(Set<String> chapters) => source.store.trim(
        maxBytes: maxBytes,
        keep: {for (final id in {...chapters, ?_ahead}) source.keyOf(id)},
      );
}

/// Un capitolo aperto in streaming, come il lettore lo vuole: gli indirizzi
/// `site:` al posto dei file e le dimensioni che il sito dà (nulle: la
/// tavola si chiede intera e il rapporto arriva dal file).
typedef StreamedPages = ({SiteChapter chapter, List<String> files, List<PageEntry> pages});

Future<StreamedPages> openStreamed(SiteChapterStore store, StreamedChapter target) async {
  final chapter = await store.open(target.provider, target.seriesId, target.chapter);
  final files = chapter.addresses;
  return (
    chapter: chapter,
    files: files,
    pages: [
      for (var i = 0; i < files.length; i++)
        PageEntry(file: files[i], width: chapter.pages[i].width, height: chapter.pages[i].height),
    ],
  );
}

/// Se le tavole del capitolo che comincia con [first] ci sono: quelle di
/// Drive e di un sito ci sono per definizione, arrivano mentre si legge.
Future<bool> pagesArrived(String first) =>
    isRemote(first) || isSiteAddress(first) ? Future.value(true) : File(first).exists();

/// Il testo di un errore del sito, non di rete, su una tavola o sul
/// capitolo: quello dell'archiviatore, con il nome del sito se è cambiato.
String siteProblemText(Object error, {site.Provider? provider, String? fallback}) {
  if (isNetworkFailure(error)) return currentL10n().archiveErrOffline;
  if (error is CloudflareChallenge) return currentL10n().archiveImportNeedsCheck;
  if (error is ProviderChanged && provider != null) return siteBrokenText(provider.name, error.message);
  if (error is ProviderError) return archiveErrorText(error);
  return fallback ?? currentL10n().readerPageUnreadable;
}
