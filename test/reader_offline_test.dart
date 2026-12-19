/// L'avviso «senza connessione» del lettore: uno solo, attaccato sotto
/// l'ultima tavola arrivata, non una posizione a caso dentro i posti vuoti.
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kagami/src/data/drive.dart';
import 'package:kagami/src/data/page_decoder.dart';
import 'package:kagami/src/ui/page_bands.dart';
import 'package:kagami/src/ui/reader_metrics.dart';
import 'package:kagami/src/ui/reader_offline.dart';

import 'page_bands_test.dart' show CountingDecoder;

class FlakyDecoder extends CountingDecoder {
  /// Le tavole che la rete non porta.
  final Set<String> offline = {};

  @override
  Future<DecodedBand> decodeImage(String address,
      {required int targetWidth}) async {
    if (offline.contains(address)) throw const DriveOffline();
    return super.decodeImage(address, targetWidth: targetWidth);
  }
}

const _band = StripBand(page: 0, index: 0, count: 1, top: 0, height: 0, ratio: 1);

/// Le decodifiche finte sono asincrone: si lascia girare il loop vero.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump();
  }
}

void main() {
  testWidgets('un solo avviso, subito sotto l\'ultima tavola caricata',
      (tester) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final decoder = FlakyDecoder()..offline.addAll(['/p2', '/p3', '/p4']);
    final cache = PageBandCache(decoder: decoder);
    final registry = OfflineRegistry();
    addTearDown(() {
      cache.clear();
      registry.dispose();
    });

    await tester.pumpWidget(MaterialApp(
      home: ListView.builder(
        itemCount: 5,
        itemBuilder: (context, position) => SizedBox(
          height: 300,
          child: PageBandView(
            path: '/p$position',
            band: _band,
            width: 400,
            fit: BoxFit.fitWidth,
            cache: cache,
            errorBuilder: (context, error) => OfflineSlot(
              key: ValueKey(position),
              position: position,
              registry: registry,
              child: Align(
                alignment: Alignment.topCenter,
                child: TextButton(
                  key: const Key('riprova'),
                  onPressed: cache.retryFailed,
                  child: const Text('Riprova'),
                ),
              ),
            ),
          ),
        ),
      ),
    ));
    await settle(tester);

    expect(find.byKey(const Key('riprova')), findsOneWidget);
    // Le tavole 0 e 1 sono caricate (600 px): l'avviso comincia lì sotto.
    final top = tester.getTopLeft(find.byKey(const Key('riprova'))).dy;
    final slot = tester.getTopLeft(find.byType(OfflineSlot).first).dy;
    expect(slot, closeTo(600, 1));
    expect(top, greaterThanOrEqualTo(600));
    expect(top, lessThan(600 + 20));

    // La rete torna: l'avviso se ne va, e non ne compare un altro.
    decoder.offline.clear();
    cache.retryFailed();
    await settle(tester);
    expect(find.byKey(const Key('riprova')), findsNothing);
  });
}
