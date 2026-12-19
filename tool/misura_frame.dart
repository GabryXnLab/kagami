// Misura dei frame di una build profile, dal primo disegno (voce B4, S1).
//
// L'app si avvia ferma (`start-paused`) con la porta del VM service fissa:
// così nessun frame sfugge fra l'avvio e l'aggancio. Il giro intero, con
// emulatore e tunnel, è `scripts/agent/misura-frame.sh`; qui c'è solo il conto.
//
//   dart run tool/misura_frame.dart ws://127.0.0.1:18181/ws 30
//
// Un frame dura max(build, raster), come in DevTools; `build` è il lavoro del
// thread UI per quel frame. Con `--cpu` stampa anche le funzioni Dart che
// hanno occupato di più il thread UI nella finestra (inclusivo, in campioni).
// ignore_for_file: depend_on_referenced_packages, avoid_print
import 'dart:async';
import 'dart:math';

import 'package:vm_service/vm_service.dart';
import 'package:vm_service/vm_service_io.dart';

Future<void> main(List<String> args) async {
  final uri = args[0];
  final seconds = int.parse(args.length > 1 ? args[1] : '30');
  final cpu = args.contains('--cpu');
  final service = await vmServiceConnectUri(uri);
  final frames = <Map<String, Object?>>[];
  final first = Completer<void>();
  service.onExtensionEvent.listen((event) {
    if (event.extensionKind != 'Flutter.Frame') return;
    frames.add(event.extensionData!.data.cast<String, Object?>());
    if (!first.isCompleted) first.complete();
  });
  await service.streamListen(EventStreams.kExtension);
  final vm = await service.getVM();
  final isolate = vm.isolates!.first;
  final state = await service.getIsolate(isolate.id!);
  if (state.pauseEvent?.kind == EventKind.kPauseStart) {
    await service.resume(isolate.id!);
  }
  await first.future.timeout(const Duration(seconds: 60));
  final startMicros = (await service.getVMTimelineMicros()).timestamp!;
  await Future<void>.delayed(Duration(seconds: seconds + 2));

  final t0 = frames.first['startTime']! as int;
  final window = frames
      .where((f) => (f['startTime']! as int) - t0 <= seconds * 1000000)
      .toList();
  int ms(Map<String, Object?> f, String k) => f[k]! as int;
  final cost = [for (final f in window) max(ms(f, 'build'), ms(f, 'raster'))];
  final build = [for (final f in window) ms(f, 'build')];
  final raster = [for (final f in window) ms(f, 'raster')];
  String pct(List<int> v, double q) {
    final s = [...v]..sort();
    return (s[min(s.length - 1, (q * s.length).floor())] / 1000).toStringAsFixed(1);
  }
  String top(List<int> v) => (v.reduce(max) / 1000).toStringAsFixed(1);
  print('frame nei primi ${seconds}s dal primo disegno: ${window.length}');
  print('frame (max build/raster) p50 ${pct(cost, .5)} p90 ${pct(cost, .9)} '
      'max ${top(cost)} ms; >16 ms: ${cost.where((c) => c > 16000).length}, '
      '>32 ms: ${cost.where((c) => c > 32000).length}');
  print('build p90 ${pct(build, .9)} max ${top(build)} ms, somma '
      '${(build.fold(0, (a, b) => a + b) / 1000).toStringAsFixed(0)} ms; '
      'raster p90 ${pct(raster, .9)} max ${top(raster)} ms');
  final worst = [...window]
    ..sort((a, b) => max(ms(b, 'build'), ms(b, 'raster'))
        .compareTo(max(ms(a, 'build'), ms(a, 'raster'))));
  for (final f in worst.take(12)) {
    print('  a ${((ms(f, 'startTime') - t0) / 1000).toStringAsFixed(0)} ms: '
        'build ${(ms(f, 'build') / 1000).toStringAsFixed(1)} '
        'raster ${(ms(f, 'raster') / 1000).toStringAsFixed(1)}');
  }

  if (cpu) {
    final end = (await service.getVMTimelineMicros()).timestamp!;
    final samples = await service.getCpuSamples(
        isolate.id!, startMicros - 5000000, end - startMicros + 5000000);
    final functions = samples.functions!;
    final inclusive = <int, int>{};
    for (final sample in samples.samples!) {
      for (final index in sample.stack!.toSet()) {
        inclusive[index] = (inclusive[index] ?? 0) + 1;
      }
    }
    print('campioni CPU del thread UI: ${samples.sampleCount}');
    final ranked = inclusive.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    for (final e in ranked.take(60)) {
      final f = functions[e.key].function;
      final name = f is FuncRef
          ? '${f.owner is ClassRef ? '${(f.owner as ClassRef).name}.' : ''}${f.name}'
          : (f as dynamic).name;
      final url = f is FuncRef ? (f.location?.script?.uri ?? '') : '';
      print('  ${e.value.toString().padLeft(6)} $name  ${url.split('/').skip(2).join('/')}');
    }
  }
  await service.dispose();
}
