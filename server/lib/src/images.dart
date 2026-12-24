/// Miniature e tessere sul server, con libvips.
///
/// È ciò che sul telefono fa `ArchiveImages.kt`, con gli stessi numeri
/// (`images.dart` del pacchetto): miniatura WebP q80 dentro 360×540, mai
/// ingrandita; tessere WebP q[tileQuality] alte quanto dice [tileHeights].
/// libvips perché decodifica a strisce: una tavola da 16383 pixel non passa
/// mai intera dalla memoria, ed è in ogni distribuzione e nell'immagine
/// Docker. Senza `vips` si rinuncia come sul Linux dell'app: la libreria
/// resta valida, il lettore legge la tavola.
library;

import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:kagami_archive/image_tools.dart';
import 'package:kagami_archive/images.dart';
import 'package:path/path.dart' as p;

/// Tetti sulla tavola da convertire, controllati con `vipsheader` prima di
/// `vips copy`, che la espande in memoria: una tavola dichiarata enorme
/// (bomba di decompressione) farebbe esaurire la RAM del server.
const maxPageHeight = 40000;
const maxPagePixels = 150000000;

class VipsImageTools implements ImageTools {
  VipsImageTools(this.scratch,
      {this.vips = 'vips', this.header = 'vipsheader', this.timeout = const Duration(minutes: 2)});

  /// Quanto può durare una chiamata: un file fatto apposta non deve fermare
  /// il giro per sempre.
  final Duration timeout;

  final Directory scratch;
  final String vips;
  final String header;

  /// Se `vips` c'è: altrimenti il server usa [NoImageTools].
  static Future<bool> available({String vips = 'vips'}) async {
    try {
      return (await Process.run(vips, ['--version'])).exitCode == 0;
    } on ProcessException {
      return false;
    }
  }

  Future<T?> _inTemp<T>(Future<T?> Function(Directory dir) body) async {
    await scratch.create(recursive: true);
    final dir = await scratch.createTemp('vips-');
    try {
      return await body(dir);
    } finally {
      await dir.delete(recursive: true);
    }
  }

  /// L'uscita di [command], o `null` se fallisce o va oltre [timeout] (e
  /// allora si uccide).
  Future<String?> _exec(String command, List<String> args) async {
    final process = await Process.start(command, args);
    final out = process.stdout.transform(systemEncoding.decoder).join();
    unawaited(process.stderr.drain<void>());
    final timer = Timer(timeout, () => process.kill(ProcessSignal.sigkill));
    final code = await process.exitCode;
    timer.cancel();
    return code == 0 ? await out : null;
  }

  Future<bool> _run(String command, List<String> args) async => await _exec(command, args) != null;

  /// Larghezza e altezza dichiarate, o `null` se non si leggono o passano i
  /// tetti: si controllano prima di dare il file a `vips`.
  Future<(int, int)?> _size(File image) async {
    Future<int?> field(String name) async => int.tryParse((await _exec(header, ['-f', name, image.path]))?.trim() ?? '');

    final width = await field('width');
    final height = await field('height');
    if (width == null || height == null) return null;
    if (height > maxPageHeight || width * height > maxPagePixels) return null;
    return (width, height);
  }

  @override
  Future<Uint8List?> thumbnail(File cover) => _inTemp((dir) async {
        // Anche la copertina arriva dal sito: un PNG interlacciato enorme
        // si decodifica intero.
        if (await _size(cover) == null) return null;
        final out = p.join(dir.path, 'thumb.webp');
        final ok = await _run(vips, [
          'thumbnail',
          cover.path,
          '$out[Q=80]',
          '$thumbnailWidth',
          '--height',
          '$thumbnailHeight',
          // Come il Kotlin: una copertina piccola resta com'è.
          '--size',
          'down',
        ]);
        return ok ? await File(out).readAsBytes() : null;
      });

  @override
  Future<List<Uint8List>?> tiles(File page, List<int> heights) => _inTemp((dir) async {
        final size = await _size(page);
        if (size == null) return null;
        final (pixels, _) = size;
        // Decodificata una volta nel formato di vips, che si legge a
        // ritagli senza ridecodificare: altrimenti ogni tessera rileggerebbe
        // il WebP dall'inizio, e l'ultima costerebbe quanto la tavola.
        final source = p.join(dir.path, 'page.v');
        if (!await _run(vips, ['copy', page.path, source])) return null;
        final parts = <Uint8List>[];
        var top = 0;
        for (final (index, height) in heights.indexed) {
          final out = p.join(dir.path, 'tile-$index.webp');
          if (!await _run(vips, ['crop', source, '$out[Q=$tileQuality]', '0', '$top', '$pixels', '$height'])) {
            return null;
          }
          parts.add(await File(out).readAsBytes());
          top += height;
        }
        return parts;
      });
}
