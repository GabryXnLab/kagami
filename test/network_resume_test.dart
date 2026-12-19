// Il falso «nessuna connessione» al rientro e il «Riprova» che sembrava non
// fare niente (correzioni di dicembre, S6).
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kagami/l10n/app_localizations.dart';
import 'package:kagami/src/data/network.dart';
import 'package:kagami/src/ui/drive_ui.dart' show retryOffline;
import 'package:kagami/src/ui/widgets/kit.dart';

/// Una sonda che risponde, in ordine, con i valori dati; `null` = resta
/// appesa finché il test non la sblocca.
class ScriptedProbe {
  ScriptedProbe(this.answers);

  final List<bool?> answers;
  final hanging = <Completer<bool>>[];
  int calls = 0;

  Future<bool> call() {
    final answer = answers[calls.clamp(0, answers.length - 1)];
    calls++;
    if (answer != null) return Future.value(answer);
    final pending = Completer<bool>();
    hanging.add(pending);
    return pending.future;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('rientrando, una sonda fallita si riprova prima di dire offline', () async {
    final probe = ScriptedProbe([false, true]);
    final network = NetworkMonitor(probe: probe.call, channel: null, resumeRetry: Duration.zero);
    final seen = <bool>[];
    network.online.addListener(() => seen.add(network.online.value));

    expect(await network.resumed(), isTrue);
    expect(probe.calls, 2);
    expect(network.isOnline, isTrue);
    expect(seen, isNot(contains(false)), reason: 'il primo «no» del rientro non si mostra');
    network.dispose();
  });

  test('rientrando senza rete davvero, lo stato diventa offline', () async {
    final probe = ScriptedProbe([false, false]);
    final network = NetworkMonitor(probe: probe.call, channel: null, resumeRetry: Duration.zero);
    expect(await network.resumed(), isFalse);
    expect(network.isOnline, isFalse);
    network.dispose();
  });

  test('«Riprova» non aspetta la sonda rimasta appesa né ne eredita il «no»', () async {
    final probe = ScriptedProbe([null, true]);
    final network = NetworkMonitor(probe: probe.call, channel: null);
    final stale = network.check();
    expect(await network.recheck(), isTrue);
    expect(network.isOnline, isTrue);

    // La sonda di prima risponde «no» quando ormai non conta più.
    probe.hanging.single.complete(false);
    await stale;
    expect(network.isOnline, isTrue);
    network.dispose();
  });

  group('il pulsante «Riprova» di un avviso offline', () {
    late NetworkMonitor previous;
    setUp(() => previous = NetworkMonitor.instance);
    tearDown(() => NetworkMonitor.instance = previous);

    Future<void> pumpRetry(WidgetTester tester, Future<void> Function() onOnline) =>
        tester.pumpWidget(MaterialApp(
          locale: const Locale('it'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Builder(
              builder: (context) => KRetryButton(
                label: 'Riprova',
                onPressed: () => retryOffline(context, onOnline),
              ),
            ),
          ),
        ));

    testWidgets('gira subito, poi dice che la rete manca ancora; alla seconda riesce', (tester) async {
      final first = Completer<bool>();
      var calls = 0;
      NetworkMonitor.instance = NetworkMonitor(
        channel: null,
        probe: () => ++calls == 1 ? first.future : Future.value(true),
      );
      var reloaded = 0;
      await pumpRetry(tester, () async => reloaded++);

      await tester.tap(find.text('Riprova'));
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget, reason: 'il segno che il controllo è partito');
      // Un'altra pressione mentre gira non ne fa partire un secondo.
      await tester.tap(find.text('Riprova'));
      await tester.pump();
      expect(calls, 1);

      first.complete(false);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.textContaining('Ancora nessuna connessione'), findsOneWidget);
      expect(reloaded, 0);

      await tester.tap(find.text('Riprova'));
      await tester.pump();
      await tester.pump();
      expect(calls, 2);
      expect(reloaded, 1);
      expect(NetworkMonitor.instance.isOnline, isTrue);
      NetworkMonitor.instance.dispose();
    });
  });
}
