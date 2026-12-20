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
// hanno occupato di più il thread UI attorno al primo disegno (inclusivo ed
// esclusivo, in campioni da 1 ms) e, per ogni frame con build oltre 16 ms,
// quanti campioni gli cadono dentro e quali funzioni dell'app.
// ignore_for_file: depend_on_referenced_packages, avoid_print
import 'dart:async';
import 'dart:convert';
import 'dart:io';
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
  // Con start-paused si ferma all'avvio anche ogni isolate nato dopo (compute
  // compreso): senza riprenderli l'app resta ad aspettarli e si misura una
  // libreria vuota.
  service.onDebugEvent.listen((event) {
    if (event.kind == EventKind.kPauseStart) service.resume(event.isolate!.id!).ignore();
  });
  await service.streamListen(EventStreams.kDebug);
  final vm = await service.getVM();
  final isolate = vm.isolates!.first;
  final state = await service.getIsolate(isolate.id!);
  if (state.pauseEvent?.kind == EventKind.kPauseStart) {
    await service.resume(isolate.id!);
  }
  await first.future.timeout(const Duration(seconds: 60));
  final startMicros = (await service.getVMTimelineMicros()).timestamp!;
  // I campioni si chiedono subito, per i 5 s attorno al primo disegno, dove
  // sta il picco, e in HTTP: la risposta porta la tabella di tutte le funzioni
  // (~20 MB anche senza campioni) e sul websocket, attraverso il tunnel,
  // faceva cadere la connessione («Service connection disposed»).
  CpuSamples? samples;
  if (cpu) {
    await Future<void>.delayed(const Duration(seconds: 3));
    final http = HttpClient();
    final request = await http.getUrl(Uri.parse(uri).replace(
        scheme: 'http',
        path: '/getCpuSamples',
        queryParameters: {
          'isolateId': isolate.id!,
          'timeOriginMicros': '${startMicros - 2000000}',
          'timeExtentMicros': '5000000',
        }));
    final body = await (await request.close()).transform(utf8.decoder).join();
    http.close();
    final result = (jsonDecode(body) as Map<String, Object?>)['result'];
    samples = CpuSamples.parse(result as Map<String, Object?>);
  }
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

  if (samples != null) {
    final functions = samples.functions!;
    final inclusive = <int, int>{};
    for (final sample in samples.samples!) {
      for (final index in sample.stack!.toSet()) {
        inclusive[index] = (inclusive[index] ?? 0) + 1;
      }
    }
    print('campioni CPU del thread UI: ${samples.sampleCount}');
    String url(int index) {
      final f = functions[index].function;
      return f is FuncRef ? (f.location?.script?.uri ?? '') : '';
    }
    void show(String title, Map<int, int> counts, bool Function(int) keep, int n) {
      print(title);
      final ranked = counts.entries.where((e) => keep(e.key)).toList()
        ..sort((a, b) => b.value.compareTo(a.value));
      for (final e in ranked.take(n)) {
        final f = functions[e.key].function;
        final name = f is FuncRef
            ? '${f.owner is ClassRef ? '${(f.owner as ClassRef).name}.' : ''}${f.name}'
            : (f as dynamic).name;
        print('  ${e.value.toString().padLeft(6)} $name  ${url(e.key).split('/').skip(1).join('/')}');
      }
    }
    // Esclusivo: dove il thread stava davvero, foglia della pila.
    final exclusive = <int, int>{};
    for (final sample in samples.samples!) {
      if (sample.stack!.isEmpty) continue;
      exclusive[sample.stack!.first] = (exclusive[sample.stack!.first] ?? 0) + 1;
    }
    show('inclusivo, tutto:', inclusive, (_) => true, 25);
    show('inclusivo, codice dell\'app:', inclusive,
        (i) => url(i).startsWith('package:kagami'), 40);
    show('esclusivo:', exclusive, (_) => true, 30);
    // Per ogni frame con build oltre 16 ms: quanti campioni gli cadono dentro
    // (uno per ms di thread UI che lavora davvero: pochi campioni in un build
    // lungo vogliono dire thread fermo o tolto dalla CPU, non lavoro di Dart),
    // quanti sono di Java (thread UI e piattaforma sono lo stesso) e le
    // funzioni dell'app sulla pila.
    for (final slow in window.where((f) => ms(f, 'build') > 16000)) {
      final from = ms(slow, 'startTime'), to = from + ms(slow, 'build');
      final inFrame = <int, int>{};
      var count = 0, java = 0;
      for (final sample in samples.samples!) {
        final t = sample.timestamp!;
        if (t < from || t > to) continue;
        count++;
        if (sample.stack!.any((i) => '${functions[i].function}'.contains('libart') ||
            (functions[i].function is! FuncRef &&
                '${(functions[i].function as dynamic).name}'.contains('art::')))) {
          java++;
        }
        for (final index in sample.stack!.toSet()) {
          inFrame[index] = (inFrame[index] ?? 0) + 1;
        }
      }
      show('frame a ${((from - t0) / 1000).toStringAsFixed(0)} ms, build '
          '${(ms(slow, 'build') / 1000).toStringAsFixed(1)} ms: $count campioni, $java di Java; app:',
          inFrame, (i) => url(i).startsWith('package:kagami'), 15);
    }
  }
  await service.dispose();
}
