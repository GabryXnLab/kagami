// S1: nella griglia solo la miniatura si decodifica alla sua misura; una serie
// senza miniatura mostra la copertina intera, e quella va ridotta alla cella,
// altrimenti 300 copertine 800×1200 restano in memoria a risoluzione piena.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kagami/src/data/library.dart';
import 'package:kagami/src/data/library_repository.dart';
import 'package:kagami/src/format/malf.dart';
import 'package:kagami/src/providers.dart';
import 'package:kagami/src/ui/widgets/series_cover.dart';

SeriesEntry _entry({String? thumbnail}) => SeriesEntry(
      key: 'prova:s1',
      path: 'Prova',
      title: 'Prova',
      provider: 'prova',
      releaseStatus: ReleaseStatus.ongoing,
      chapterCount: 1,
      archivedChapterCount: 1,
      pageCount: 1,
      bytes: 1,
      signature: 'x',
      cover: 'cover.jpg',
      coverThumbnail: thumbnail,
    );

Future<ImageProvider> _decoded(WidgetTester tester, SeriesEntry entry) async {
  final shelf = LibraryRepository(Directory.systemTemp.path);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      libraryProvider.overrideWithValue(Library([shelf])),
      seriesHoldersProvider(entry.key).overrideWithValue([shelf]),
    ],
    child: MaterialApp(
      home: SizedBox(width: 100, height: 150, child: CoverImage(entry: entry, width: 100)),
    ),
  ));
  return tester.widget<Image>(find.byType(Image)).image;
}

void main() {
  testWidgets('la copertina intera nella griglia si decodifica alla cella', (tester) async {
    final image = await _decoded(tester, _entry());
    expect(image, isA<ResizeImage>());
    expect((image as ResizeImage).width, 100 * tester.view.devicePixelRatio);
  });

  testWidgets('la miniatura resta alla sua misura', (tester) async {
    final image = await _decoded(tester, _entry(thumbnail: 'cover.thumb.webp'));
    expect(image, isA<FileImage>());
  });
}
