// Impronta, deduplica e testo ripulito degli eventi Sentry dell'archiviatore.
import 'package:flutter_test/flutter_test.dart';
import 'package:kagami/src/data/error_reports.dart';
import 'package:kagami_archive/jobs.dart' show ArchiveOutcome;
import 'package:kagami_archive/model.dart';
import 'package:sentry_flutter/sentry_flutter.dart' show SentryEvent;

void main() {
  late List<SentryEvent> sent;
  late ErrorReports reports;
  var enabled = true;

  setUp(() {
    sent = [];
    enabled = true;
    reports = ErrorReports(sink: sent.add, enabled: () => enabled);
  });

  ProviderChanged changed(String phase, [String? field]) =>
      ProviderChanged('rotto', fault: SiteFault(phase, field: field, url: 'https://x.test/a?q=segreto'));

  test('lo stesso guasto è un evento solo, un campo diverso un altro', () {
    expect(reports.siteFault('mangak', changed('series', 'series.title'), '3'), isTrue);
    expect(reports.siteFault('mangak', changed('series', 'series.title'), '3'), isFalse);
    expect(reports.siteFault('mangak', changed('series', 'series.cover'), '3'), isTrue);
    expect(sent, hasLength(2));
    expect(sent.first.fingerprint, ['site-fault', 'mangak', 'series', 'series.title']);
    expect(sent.first.tags, containsPair('field', 'series.title'));
    expect(sent.first.message?.formatted, isNot(contains('segreto')));
  });

  test('un lavoro non riuscito: impronta per sito e fase, mai un evento per serie', () {
    ArchiveOutcome out(String title) => ArchiveOutcome(
          title: title,
          ok: false,
          message: 'Errore su https://mangak.example/x?token=abc con me@example.com',
          finishedAt: DateTime(2026),
          seriesKey: 'mangak:1',
        );
    expect(reports.jobFailed(out('A')), isTrue);
    expect(reports.jobFailed(out('B')), isFalse);
    expect(sent.single.fingerprint, ['job', 'mangak', 'chapter', '-']);
    final text = sent.single.message!.formatted;
    expect(text, isNot(contains('token=')));
    expect(text, isNot(contains('me@example.com')));
  });

  test('esito riuscito e Sentry spento non mandano niente', () {
    expect(reports.jobFailed(ArchiveOutcome(title: 't', ok: true, message: '', finishedAt: DateTime(2026))), isFalse);
    enabled = false;
    expect(reports.siteFault('mangak', changed('search'), '3'), isFalse);
    expect(sent, isEmpty);
  });

  test('cleanText toglie indirizzi, email e chiavi lunghe e accorcia', () {
    expect(cleanText('a https://x.y/z?k=1 b'), 'a <url> b');
    expect(cleanText('ya29.${'a' * 40}'), '<token>');
    expect(cleanText(List.filled(100, 'parola').join(' ')).length, 200);
  });
}
