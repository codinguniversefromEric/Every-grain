import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rice_journey/models/field_state.dart';
import 'package:rice_journey/visuals/fireflies_layer.dart';
import 'package:rice_journey/visuals/mist_layer.dart';
import 'package:rice_journey/visuals/rain_layer.dart';
import 'package:rice_journey/visuals/scenery/biome_scenery_layer.dart';
import 'package:rice_journey/visuals/scenery/scenery_atmosphere.dart';
import 'package:rice_journey/widgets/scenery_preview_page.dart';

void main() {
  testWidgets('Each landscape paints a response to a foreground tap', (
    tester,
  ) async {
    final boundary = GlobalKey();

    Future<List<int>> render(
      LandscapeVariant variant, {
      required bool tap,
    }) async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: RepaintBoundary(
              key: boundary,
              child: SizedBox(
                width: 300,
                height: 450,
                child: BiomeSceneryLayer(
                  biome: SceneryBiome.plains,
                  variantOverride: variant,
                  dayPhase: DayPhase.afternoon,
                  interactive: true,
                ),
              ),
            ),
          ),
        ),
      );
      if (tap) {
        final bounds = tester.getRect(find.byKey(boundary));
        await tester.tapAt(
          Offset(
            bounds.left + bounds.width * 0.33,
            bounds.top + bounds.height * 0.68,
          ),
        );
      }
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 310));
      return (await tester.runAsync(() async {
        final render =
            boundary.currentContext!.findRenderObject()!
                as RenderRepaintBoundary;
        final image = await render.toImage();
        try {
          final bytes = (await image.toByteData(
            format: ui.ImageByteFormat.rawRgba,
          ))!;
          return bytes.buffer.asUint8List();
        } finally {
          image.dispose();
        }
      }))!;
    }

    for (final variant in LandscapeVariant.values) {
      final before = await render(variant, tap: false);
      final after = await render(variant, tap: true);
      expect(
        Iterable<int>.generate(before.length).any((i) => before[i] != after[i]),
        isTrue,
        reason: variant.name,
      );
    }
  });

  testWidgets('Rift Valley road puddles follow live weather changes', (
    tester,
  ) async {
    final key = GlobalKey();

    Future<Uint8List> render(WeatherCondition weather) async {
      await tester.pumpWidget(
        Center(
          child: RepaintBoundary(
            key: key,
            child: SizedBox(
              width: 300,
              height: 450,
              child: BiomeSceneryLayer(
                biome: SceneryBiome.valley,
                variantOverride: LandscapeVariant.eastRiftValley,
                dayPhase: DayPhase.afternoon,
                weather: weather,
              ),
            ),
          ),
        ),
      );
      return (await tester.runAsync(() async {
        final render =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await render.toImage();
        try {
          final bytes = (await image.toByteData(
            format: ui.ImageByteFormat.png,
          ))!;
          return bytes.buffer.asUint8List();
        } finally {
          image.dispose();
        }
      }))!;
    }

    final clear = await render(WeatherCondition.clear);
    final rainy = await render(WeatherCondition.rainy);
    final stormy = await render(WeatherCondition.stormy);
    final cloudy = await render(WeatherCondition.cloudy);
    expect(listEquals(clear, rainy), isFalse);
    expect(listEquals(rainy, stormy), isTrue);
    expect(listEquals(clear, cloudy), isTrue);
  });

  testWidgets('Rainy Field Lane shares fullscreen navigation and comparison', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: SceneryPreviewPage()));
    await tester.tap(find.text('雨後的田邊'));
    await tester.pump();
    expect(find.byTooltip('返回場景總覽'), findsOneWidget);
    await tester.tap(find.text('night'));
    await tester.pump();
    expect(tester.widget<ChoiceChip>(find.ancestor(
      of: find.text('night'),
      matching: find.byType(ChoiceChip),
    )).selected, isTrue);
    await tester.tap(find.byTooltip('畫面對照'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.byType(Slider), findsOneWidget);
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();
    expect(find.byTooltip('返回場景總覽'), findsOneWidget);
    final gesture = await tester.startGesture(const Offset(580, 260));
    await gesture.moveBy(const Offset(-40, 0));
    await tester.pump(const Duration(milliseconds: 30));
    await gesture.moveBy(const Offset(-220, 0));
    await gesture.up();
    await tester.pump();
    expect(find.text('Central Plains\n中部平原'), findsOneWidget);
  });

  testWidgets('Comparison slider keeps the rendered scene fixed', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: SceneryPreviewPage()));
    await tester.tap(find.text('Central Plains\n中部平原'));
    await tester.pump();
    await tester.tap(find.byTooltip('畫面對照'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    final slider = find.byType(Slider);
    final scene = find.byKey(const ValueKey('comparison_scene'));
    expect(slider, findsOneWidget);
    expect(scene, findsOneWidget);
    final sceneRect = tester.getRect(scene);
    final track = tester.getRect(slider);
    await tester.tapAt(
      Offset(track.left + track.width * 0.25, track.center.dy),
    );
    await tester.pump();
    expect(tester.widget<Slider>(slider).value, lessThan(0.5));
    expect(tester.getRect(scene), sceneRect);

    await tester.tap(find.byTooltip('並列對照'));
    await tester.pump();
    expect(slider, findsNothing);
    expect(find.text('構圖參考圖（生成）'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Every landscape paints across the four day phases', (
    tester,
  ) async {
    for (final variant in LandscapeVariant.values) {
      for (final phase in DayPhase.values) {
        final weather = WeatherCondition.values[phase.index];
        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: Center(
              child: SizedBox(
                width: 300,
                height: 450,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    BiomeSceneryLayer(
                      biome: SceneryBiome.plains,
                      variantOverride: variant,
                      dayPhase: phase,
                    ),
                    SceneryAtmosphere(dayPhase: phase, weather: weather),
                  ],
                ),
              ),
            ),
          ),
        );

        final mist = phase == DayPhase.morning || phase == DayPhase.evening;
        final rain =
            weather == WeatherCondition.rainy ||
            weather == WeatherCondition.stormy;
        expect(find.byType(MistLayer), mist ? findsOneWidget : findsNothing);
        expect(find.byType(RainLayer), rain ? findsOneWidget : findsNothing);
        final fireflies = find.byType(FirefliesLayer);
        expect(
          fireflies,
          phase == DayPhase.night ? findsOneWidget : findsNothing,
        );
        expect(find.byType(SceneryAtmosphere).hitTestable(), findsNothing);
        expect(
          tester.takeException(),
          isNull,
          reason: '${variant.name} ${phase.name}',
        );
      }
    }
  });
}
