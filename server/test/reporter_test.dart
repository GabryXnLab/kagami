// Il client degli errori: l'envelope di Sentry e il comando di prova.
// Il trasporto è finto: si guarda l'envelope che sarebbe partito.
import 'dart:convert';
import 'dart:io';

import 'package:kagami_server/kagami_server.dart';
import 'package:test/test.dart';

import 'reporter_fakes.dart';

void main() {
  late List<SentEnvelope> sent;
  Future<int> post(Uri url, Map<String, String> headers, List<int> body) async {
    sent.add(SentEnvelope(url, headers, body));
    return 200;
  }

  ErrorReporter reporter() => ErrorReporter.fromEnvironment({'KAGAMI_SENTRY_DSN': testDsn}, post: post, log: (_) {})!;

  setUp(() => sent = []);

  group('ErrorReporter', () {
    test('senza KAGAMI_SENTRY_DSN non esiste, e un DSN illeggibile nemmeno', () {
      expect(ErrorReporter.fromEnvironment({}, post: post), isNull);
      expect(ErrorReporter.fromEnvironment({'KAGAMI_SENTRY_DSN': ' '}, post: post), isNull);
      final said = <String>[];
      expect(ErrorReporter.fromEnvironment({'KAGAMI_SENTRY_DSN': 'non un dsn'}, post: post, log: said.add), isNull);
      expect(said.single, contains('non è un DSN valido'));
      expect(sent, isEmpty);
    });

    test('envelope: URL dal DSN, X-Sentry-Auth con la chiave, tre righe con la lunghezza giusta', () async {
      final status = await reporter().capture('qualcosa', fingerprint: ['job', 'x'], tags: {'site': 'x'});
      expect(status, 200);
      final one = sent.single;
      expect('${one.url}', 'https://errors.example.com/prefix/api/42/envelope/');
      expect(one.headers['X-Sentry-Auth'], allOf(contains('sentry_key=abc123'), contains('sentry_version=7')));
      expect(one.headers['Content-Type'], 'application/x-sentry-envelope');
      final [header, item, event] = one.lines;
      expect(header['event_id'], event['event_id']);
      expect(header['event_id'], matches(RegExp(r'^[0-9a-f]{32}$')));
      expect(header['dsn'], testDsn);
      expect(item['type'], 'event');
      final payload = const LineSplitter().convert(utf8.decode(one.body))[2];
      expect(item['length'], utf8.encode(payload).length);
      expect(event['fingerprint'], ['job', 'x']);
      expect((event['message'] as Map)['formatted'], 'qualcosa');
      expect(event['tags'], {'site': 'x'});
    });

    test('la stessa impronta non riparte entro un\'ora, un\'altra sì', () async {
      final errors = reporter();
      expect(await errors.capture('a', fingerprint: ['job', 'x']), 200);
      expect(await errors.capture('a', fingerprint: ['job', 'x']), isNull);
      expect(await errors.capture('b', fingerprint: ['job', 'y']), 200);
      expect(sent, hasLength(2));
    });

    test('email, token, cookie e parametri degli indirizzi non escono', () async {
      await reporter().capture(
        'utente mario.rossi@gmail.com con Bearer ya29.segretissimo',
        fingerprint: ['t'],
        extra: {
          'message': 'GET https://site.example/x?token=abc&sig=def fallito; cookie: cf_clearance=zzz',
          'list': ['eyJhbGciOi.eyJzdWIiOi.firma'],
        },
      );
      final text = utf8.decode(sent.single.body);
      for (final secret in ['mario.rossi', 'ya29', 'token=abc', 'sig=def', 'cf_clearance=zzz', 'eyJhbGciOi']) {
        expect(text, isNot(contains(secret)), reason: secret);
      }
      expect(text, contains('https://site.example/x'));
    });

    test('un servizio che non risponde non fa lanciare capture', () async {
      final said = <String>[];
      final errors = ErrorReporter(SentryDsn.tryParse(testDsn)!,
          post: (_, _, _) async => throw const SocketException('giù'), log: said.add);
      expect(await errors.capture('a', fingerprint: ['a']), isNull);
      expect(said.single, contains('non inviato'));
    });
  });

  group('sentry-test', () {
    test('senza DSN esce con 1 e non chiama niente', () async {
      final said = <String>[];
      expect(await sentryTest({}, post: post, say: said.add), 1);
      expect(sent, isEmpty);
      expect(said.single, contains('KAGAMI_SENTRY_DSN'));
    });

    test('con DSN manda un evento con la sua impronta', () async {
      expect(await sentryTest({'KAGAMI_SENTRY_DSN': testDsn}, post: post, say: (_) {}), 0);
      expect(sent.single.fingerprint, ['sentry-test']);
    });

    test('un rifiuto del servizio è 1', () async {
      expect(await sentryTest({'KAGAMI_SENTRY_DSN': testDsn}, post: (_, _, _) async => 403, say: (_) {}), 1);
    });
  });

}
