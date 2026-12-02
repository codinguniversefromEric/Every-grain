import 'package:flutter/widgets.dart';

import '../../models/field_state.dart';
import '../fireflies_layer.dart';
import '../mist_layer.dart';
import '../rain_layer.dart';

class SceneryAtmosphere extends StatelessWidget {
  const SceneryAtmosphere({
    super.key,
    required this.dayPhase,
    required this.weather,
  });

  final DayPhase dayPhase;
  final WeatherCondition weather;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (dayPhase == DayPhase.morning || dayPhase == DayPhase.evening)
            const RepaintBoundary(child: MistLayer()),
          if (dayPhase == DayPhase.night)
            const RepaintBoundary(child: FirefliesLayer()),
          if (weather == WeatherCondition.rainy ||
              weather == WeatherCondition.stormy)
            RepaintBoundary(child: RainLayer(weather: weather)),
        ],
      ),
    );
  }
}
