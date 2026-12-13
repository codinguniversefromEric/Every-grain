// ignore_for_file: avoid_print
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:rice_journey/main.dart' as app;
import 'package:rice_journey/models/field_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Capture 5 App Store Screenshots', (WidgetTester tester) async {
    // Force traditional Chinese locale for ASO screenshots
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('pref_locale', 'zh');

    // Capture the rendered field so a simulator permission prompt or its
    // launch window cannot appear in the store artwork.
    final captureKey = GlobalKey();
    final captures = <Map<String, Object?>>[];
    binding.reportData = {'screenshots': captures};

    Future<void> capture(String name) async {
      final context = captureKey.currentContext!;
      final boundary = context.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(
        pixelRatio: View.of(context).devicePixelRatio,
      );
      try {
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        captures.add({
          'screenshotName': name,
          'bytes': data!.buffer.asUint8List(),
        });
      } finally {
        image.dispose();
      }
    }

    app.isTakingScreenshot = true;
    await tester.pumpWidget(
      RepaintBoundary(key: captureKey, child: const app.RiceJourneyApp()),
    );
    // Use pump instead of pumpAndSettle because we have continuous animations (clouds, ripples)
    await tester.pump(const Duration(seconds: 3));

    // Get StateManager instance
    final stateManager = app.globalStateManager!;

    // Wait for initial state to load
    while (stateManager.isLoading) {
      await tester.pump(const Duration(milliseconds: 500));
    }

    // Keep the simulated solar elevation fixed for each exposure. The normal
    // crop timer recalculates it from the simulator clock every 30 seconds.
    stateManager.crop.stopTimers();

    if (const bool.fromEnvironment('ASO_SKY_STUDY')) {
      stateManager.state!.currentBiome = SceneryBiome.terraces;
      stateManager.updateGrowthStage(GrowthStage.ripening);

      for (final (name, elevation) in [
        ('aso_sky_daylight', 30.0),
        ('aso_sky_golden_hour', 0.8),
        ('aso_sky_purple_twilight', -12.0),
      ]) {
        // Updating DayPhase would replace the precise elevation with a preset.
        stateManager.state!.sunElevation = elevation;
        stateManager.updateWeather(WeatherCondition.clear);
        for (var frame = 0; frame < 12; frame++) {
          await tester.pump(const Duration(milliseconds: 125));
        }
        await capture(name);
        print('Captured $name at $elevation degrees');
      }
      return;
    }

    // -------------------------------------------------------------------------
    // 截圖一：核心理念（首圖）
    // 白天、晴天、秧苗期 (Seedling)
    // -------------------------------------------------------------------------
    stateManager.state!
      ..currentBiome = SceneryBiome.terraces
      ..sunElevation = 8;
    stateManager.updateGrowthStage(GrowthStage.seedling);
    stateManager.updateWeather(WeatherCondition.clear);

    // Pump multiple frames to ensure RicePlantLayer generation finishes
    for (int i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }

    // Take screenshot
    await capture('screenshot_1_seedling');
    print('✅ Screenshot 1 taken: seedling');

    // -------------------------------------------------------------------------
    // 截圖二：真實連動
    // 傍晚、雷雨 (Stormy)、抽穗期 (Heading)
    // -------------------------------------------------------------------------
    stateManager.state!
      ..currentBiome = SceneryBiome.coast
      ..sunElevation = 16;
    stateManager.updateGrowthStage(GrowthStage.heading);
    stateManager.updateWeather(WeatherCondition.stormy);

    for (int i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }

    await capture('screenshot_2_stormy');
    print('✅ Screenshot 2 taken: stormy heading');

    // -------------------------------------------------------------------------
    // 截圖三：在地文化
    // 白天、晴天、成熟期 (Ripening)，高雄 139 號
    // -------------------------------------------------------------------------
    // Use teleport to trigger variety change
    await stateManager.teleportTo(23.0, 121.0); // South/East (Kaohsiung 139)
    await tester.pump(const Duration(seconds: 1));

    stateManager.state!
      ..currentBiome = SceneryBiome.valley
      ..sunElevation = 33;
    stateManager.updateGrowthStage(GrowthStage.ripening);
    stateManager.updateWeather(WeatherCondition.clear);

    for (int i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }

    await capture('screenshot_3_local_variety');
    print('✅ Screenshot 3 taken: kaohsiung 139 ripening');

    // -------------------------------------------------------------------------
    // 截圖四：時間陪伴
    // 夜晚、晴天、分蘗期 (Tillering)
    // -------------------------------------------------------------------------
    stateManager.state!
      ..currentBiome = SceneryBiome.plains
      ..sunElevation = -35;
    stateManager.updateGrowthStage(GrowthStage.tillering);
    stateManager.updateWeather(WeatherCondition.clear);

    for (int i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }

    await capture('screenshot_4_night_time');
    print('✅ Screenshot 4 taken: night tillering');

    // -------------------------------------------------------------------------
    // 截圖五：極簡與禪意（收割）
    // 白天、晴天、收割後 (Harvested) 且無對話框
    // -------------------------------------------------------------------------
    stateManager.state!
      ..currentBiome = SceneryBiome.terraces
      ..sunElevation = 1;
    stateManager.updateGrowthStage(GrowthStage.harvested);
    stateManager.updateWeather(WeatherCondition.clear);

    for (int i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }

    await capture('screenshot_5_harvested_clean');
    print('✅ Screenshot 5 taken: harvested clean');
  });
}
