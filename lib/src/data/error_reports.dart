/// Gli esiti non riusciti dell'archiviatore (un sito cambiato, un lavoro finito
/// male) come eventi Sentry, raggruppati per impronta: sito + fase + campo,
/// come fa il server in `server/lib/src/alerts.dart`. Uno stesso guasto su cento
/// capitoli è una issue sola, e dentro una sessione parte una volta sola.
/// Niente email, token o indirizzi con parametri: il testo passa da [cleanText].
library;

import 'package:kagami_archive/jobs.dart' show ArchiveOutcome;
import 'package:kagami_archive/model.dart' show ProviderChanged;
import 'package:kagami_archive/providers.dart' show selectProvider;
import 'package:sentry_flutter/sentry_flutter.dart';

typedef ReportSink = void Function(SentryEvent event);

/// Il testo di un esito senza ciò che identifica l'utente: indirizzi, email e
/// sequenze lunghe che somigliano a chiavi; a capo ridotti, al più 200 caratteri.
String cleanText(String text) {
  final clean = text
      .replaceAll(RegExp(r'https?://\S+'), '<url>')
      .replaceAll(RegExp(r'\S+@\S+\.\S+'), '<email>')
      .replaceAll(RegExp(r'[A-Za-z0-9_\-.]{32,}'), '<token>')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  return clean.length <= 200 ? clean : '${clean.substring(0, 199)}…';
}

/// I tag di un guasto: solo fase e campo; `detail` e `url` restano sul telefono
/// perché l'indirizzo può contenere la ricerca dell'utente.
Map<String, String> sentryTags(ProviderChanged error, String site, String version) {
  final fault = error.fault;
  return {
    'site': site,
    'version': version,
    if (fault != null) 'phase': fault.phase,
    if (fault?.field != null) 'field': fault!.field!,
  };
}

class ErrorReports {
  ErrorReports({ReportSink? sink, bool Function()? enabled})
      : _sink = sink ?? ((event) => Sentry.captureEvent(event)),
        _enabled = enabled ?? (() => Sentry.isEnabled);

  static final ErrorReports instance = ErrorReports();

  final ReportSink _sink;
  final bool Function() _enabled;
  final Set<String> _sent = {};

  /// Dall'avvio del processo: gli esiti più vecchi non sono di questa sessione.
  final DateTime started = DateTime.now();

  bool _send(List<String> fingerprint, String message, Map<String, String> tags) {
    if (!_enabled() || !_sent.add(fingerprint.join('\u0000'))) return false;
    _sink(SentryEvent(
      message: SentryMessage(message),
      level: SentryLevel.error,
      fingerprint: fingerprint,
      tags: tags,
    ));
    return true;
  }

  /// Il sito [site] è cambiato alla versione [version] della definizione.
  /// `true` se l'evento è partito (non era già stato mandato in questa sessione).
  bool siteFault(String site, ProviderChanged error, String version) {
    final fault = error.fault;
    final phase = fault?.phase ?? '-';
    final field = fault?.field ?? '-';
    return _send(
      ['site-fault', site, phase, field],
      '$site: il sito è cambiato ($phase${field == '-' ? '' : ' $field'})',
      {...sentryTags(error, site, version), 'kind': 'site-fault'},
    );
  }

  /// Un lavoro finito male sul telefono. La fase dice solo dove: `series` se la
  /// serie non si è letta, `chapter` se mancano capitoli.
  bool jobFailed(ArchiveOutcome outcome) {
    if (outcome.ok) return false;
    final site = _siteOf(outcome.url ?? outcome.seriesKey?.split(':').first);
    final phase = outcome.seriesKey == null ? 'series' : 'chapter';
    return _send(
      ['job', site, phase, '-'],
      '$site: lavoro non riuscito ($phase): ${cleanText(outcome.message)}',
      {'site': site, 'phase': phase, 'kind': 'job'},
    );
  }

  static String _siteOf(String? urlOrId) {
    if (urlOrId == null) return 'unknown';
    if (!urlOrId.contains('/')) return urlOrId;
    try {
      return selectProvider(urlOrId).id;
    } on Object {
      return 'unknown';
    }
  }
}
