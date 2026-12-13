import 'dart:io';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rice_journey/main_aso_generator.dart';

void main() {
  const export = bool.fromEnvironment('EXPORT_ASO');

  testWidgets('Store artboards render at their intended dimensions', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(600, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final locales = export ? asoHeadlines.keys : const ['zh'];
    for (final locale in locales) {
      final indices = export
          ? List.generate(asoCaptureNames.length, (index) => index)
          : [0, asoCaptureNames.length];
      for (final index in indices) {
        final banner = index == asoCaptureNames.length;
        final sourceIndex = banner ? 2 : index;
        final capture = MemoryImage(
          File('screenshots/${asoCaptureNames[sourceIndex]}').readAsBytesSync(),
        );
        final boundaryKey = GlobalKey();
        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: Center(
              child: RepaintBoundary(
                key: boundaryKey,
                child: AsoArtboard(
                  capture: capture,
                  locale: locale,
                  index: index,
                  ios: false,
                ),
              ),
            ),
          ),
        );

        final context = boundaryKey.currentContext!;
        await tester.runAsync(() => precacheImage(capture, context));
        await tester.pumpAndSettle();
        final boundary = context.findRenderObject()! as RenderRepaintBoundary;
        final size = asoArtboardSize(ios: false, banner: banner);
        final ratio = banner ? 2.0 : 3.0;
        await tester.runAsync(() async {
          final image = await boundary.toImage(pixelRatio: ratio);
          try {
            expect(image.width, (size.width * ratio).round());
            expect(image.height, (size.height * ratio).round());

            if (export) {
              final data = await image.toByteData(
                format: ui.ImageByteFormat.png,
              );
              final name = asoFilename(locale, index, ios: false);
              final output = File('build/aso/$name');
              await output.parent.create(recursive: true);
              await output.writeAsBytes(data!.buffer.asUint8List());
            }
          } finally {
            image.dispose();
          }
        });
      }
    }
  });
}
