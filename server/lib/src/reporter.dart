/// Il client degli errori: un evento alla volta, in un envelope HTTP del
/// protocollo di Sentry, verso il DSN di `KAGAMI_SENTRY_DSN` (Sentry o un
/// servizio compatibile). Senza variabile non esiste, e nessuno chiama niente.
///
/// Niente SDK `sentry`: il pacchetto Dart puro (9.30) porta ~23 000 righe e sei
/// dipendenze (`http`, `ffi`, `web`, `uuid`…) e un hub globale, mentre qui
/// servono un POST, l'impronta scelta da chi chiama e il controllo su cosa
/// esce: il server tiene le dipendenze al minimo (`docs/server.md`).
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'config.dart' show serverVersion;

/// Chi porta l'envelope: [url], intestazioni e corpo; torna lo stato HTTP.
typedef EnvelopePost = Future<int> Function(Uri url, Map<String, String> headers, List<int> body);

/// Il DSN letto: `https://<chiave>@<host>[:porta][/<prefisso>]/<progetto>`.
class SentryDsn {
  SentryDsn._(this.raw, this.publicKey, this.envelope);

  /// `null` se [value] non ha la forma di un DSN.
  static SentryDsn? tryParse(String value) {
    final uri = Uri.tryParse(value.trim());
    if (uri == null || !(uri.scheme == 'https' || uri.scheme == 'http') || uri.host.isEmpty) return null;
    final key = uri.userInfo.split(':').first;
    final segments = uri.pathSegments.where((segment) => segment.isNotEmpty).toList();
    if (key.isEmpty || segments.isEmpty) return null;
    final project = segments.removeLast();
    final envelope = uri.replace(
      userInfo: '',
      pathSegments: [...segments, 'api', project, 'envelope', ''],
      query: null,
      fragment: null,
    );
    return SentryDsn._(value.trim(), key, envelope);
  }

  final String raw;
  final String publicKey;

  /// `…/api/<progetto>/envelope/`.
  final Uri envelope;
}

class ErrorReporter {
  ErrorReporter(this.dsn, {EnvelopePost? post, this.quiet = const Duration(hours: 1), this.log = _stderr})
      : _post = post ?? _httpPost;

  /// Da `KAGAMI_SENTRY_DSN`; `null` senza variabile o con un DSN illeggibile
  /// (lo dice [log]).
  static ErrorReporter? fromEnvironment(
    Map<String, String> env, {
    EnvelopePost? post,
    void Function(String line) log = _stderr,
  }) {
    final value = env['KAGAMI_SENTRY_DSN']?.trim() ?? '';
    if (value.isEmpty) return null;
    final dsn = SentryDsn.tryParse(value);
    if (dsn == null) {
      log('KAGAMI_SENTRY_DSN non è un DSN valido: errori non inviati.');
      return null;
    }
    return ErrorReporter(dsn, post: post, log: log);
  }

  final SentryDsn dsn;
  final EnvelopePost _post;

  /// La stessa impronta, prima di questo, non riparte: il raggruppamento
  /// lo fa il servizio, questo evita solo di mandargli cento copie di fila.
  final Duration quiet;
  final void Function(String line) log;

  final Map<String, DateTime> _sent = {};
  final Random _random = Random.secure();

  static void _stderr(String line) => stderr.writeln(line);

  /// Manda un evento. Torna lo stato HTTP, o `null` se non è partito (stessa
  /// impronta da meno di [quiet], rete assente). Non lancia mai: un errore
  /// nel riferire un errore non deve fermare il giro.
  Future<int?> capture(
    String message, {
    required List<String> fingerprint,
    String level = 'error',
    Map<String, String> tags = const {},
    Map<String, Object?> extra = const {},
    Object? error,
    StackTrace? stack,
  }) async {
    final key = fingerprint.join('\u0000');
    final now = DateTime.now();
    final last = _sent[key];
    if (last != null && now.difference(last) < quiet) return null;
    _sent[key] = now;
    final id = _eventId();
    final event = <String, Object?>{
      'event_id': id,
      'timestamp': now.toUtc().toIso8601String(),
      'platform': 'dart',
      'level': level,
      'logger': 'kagami-server',
      'release': 'kagami-server@$serverVersion',
      'message': {'formatted': scrub(message)},
      'fingerprint': fingerprint,
      'tags': {for (final MapEntry(:key, :value) in tags.entries) key: scrub(value)},
      'extra': {
        for (final MapEntry(:key, :value) in extra.entries) key: _scrubValue(value),
        if (stack != null) 'stack': scrub('$stack'),
      },
      if (error != null)
        'exception': {
          'values': [
            {'type': '${error.runtimeType}', 'value': scrub('$error')},
          ],
        },
    };
    final body = envelope(id, event, sentAt: now);
    try {
      final status = await _post(dsn.envelope, {
        'Content-Type': 'application/x-sentry-envelope',
        'X-Sentry-Auth': 'Sentry sentry_version=7, sentry_client=kagami-server/$serverVersion, '
            'sentry_key=${dsn.publicKey}',
      }, body);
      if (status >= 300) log('Errore non accettato da ${dsn.envelope.host}: HTTP $status.');
      return status;
    } on Object catch (failure) {
      log('Errore non inviato a ${dsn.envelope.host}: $failure');
      return null;
    }
  }

  /// L'envelope di un evento solo: intestazione, intestazione dell'elemento,
  /// l'evento, una riga ciascuno.
  List<int> envelope(String id, Map<String, Object?> event, {required DateTime sentAt}) {
    final payload = utf8.encode(jsonEncode(event));
    return [
      ...utf8.encode(jsonEncode({'event_id': id, 'dsn': dsn.raw, 'sent_at': sentAt.toUtc().toIso8601String()})),
      0x0a,
      ...utf8.encode(jsonEncode({'type': 'event', 'length': payload.length, 'content_type': 'application/json'})),
      0x0a,
      ...payload,
      0x0a,
    ];
  }

  String _eventId() => [for (var i = 0; i < 16; i++) _random.nextInt(256).toRadixString(16).padLeft(2, '0')].join();

  static Object? _scrubValue(Object? value) => switch (value) {
        String() => scrub(value),
        List() => [for (final item in value) _scrubValue(item)],
        Map() => {for (final MapEntry(:key, :value) in value.entries) '$key': _scrubValue(value)},
        _ => value,
      };

  static Future<int> _httpPost(Uri url, Map<String, String> headers, List<int> body) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 5);
    try {
      final request = await client.postUrl(url).timeout(const Duration(seconds: 10));
      headers.forEach(request.headers.set);
      request.add(body);
      final response = await request.close().timeout(const Duration(seconds: 10));
      await response.drain<void>().timeout(const Duration(seconds: 10));
      return response.statusCode;
    } finally {
      client.close(force: true);
    }
  }
}

/// `kagami-server sentry-test`: un evento finto, con un'impronta sua, per
/// vedere arrivare l'avviso. 0 se il servizio l'ha accettato.
Future<int> sentryTest(Map<String, String> env, {EnvelopePost? post, required void Function(String) say}) async {
  final reporter = ErrorReporter.fromEnvironment(env, post: post, log: say);
  if (reporter == null) {
    say('KAGAMI_SENTRY_DSN non è impostato: il server non manda errori.');
    return 1;
  }
  final status = await reporter.capture(
    'Evento di prova di Kagami Server (sentry-test)',
    level: 'info',
    fingerprint: ['sentry-test'],
    tags: {'kind': 'test'},
  );
  say(status == null
      ? 'Evento non inviato a ${reporter.dsn.envelope}.'
      : 'Evento inviato a ${reporter.dsn.envelope}: HTTP $status.');
  return status != null && status < 300 ? 0 : 1;
}

final List<(RegExp, String)> _secrets = [
  (RegExp(r'eyJ[\w-]+\.[\w-]+\.[\w-]+'), '<jwt>'),
  (RegExp(r'Bearer\s+\S+', caseSensitive: false), 'Bearer <token>'),
  (RegExp(r'[\w.+-]+@[\w-]+(\.[\w-]+)+'), '<email>'),
  (RegExp(r'((?:token|key|cookie|password|secret|code|sig)[\w-]*\s*[=:]\s*)[^\s&;,]+', caseSensitive: false), r'$1<…>'),
  (RegExp(r'(https?://[^\s?#]+)[?#][^\s]*'), r'$1?<…>'),
];

/// Toglie da un testo ciò che ha la forma di un segreto o di un dato personale:
/// JWT, `Bearer`, email, `token=`/`cookie:`/…, parametri degli indirizzi.
String scrub(String text) {
  var out = text;
  for (final (pattern, replacement) in _secrets) {
    out = out.replaceAllMapped(pattern, (match) {
      var result = replacement;
      for (var group = 1; group <= match.groupCount; group++) {
        result = result.replaceAll('\$$group', match.group(group) ?? '');
      }
      return result;
    });
  }
  return out.length <= 2000 ? out : '${out.substring(0, 1999)}…';
}
