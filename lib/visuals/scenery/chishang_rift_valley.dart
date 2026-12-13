part of 'biome_scenery_layer.dart';

extension _ChishangRiftValley on _SceneryPainter {
  void _drawChishangRiftValley(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final horizon = h * 0.435;
    final distanceScale = min(w, h * 1.45);
    final random = Random(928);
    final paint = Paint();

    void fill(Path path, int color) =>
        canvas.drawPath(path, paint..color = _tone(Color(color)));

    void wash(Path path, double top, double bottom, int light, int dark) {
      canvas.drawPath(
        path,
        Paint()
          ..shader = ui.Gradient.linear(Offset(0, top), Offset(0, bottom), [
            _tone(Color(light)),
            _tone(Color(dark)),
          ]),
      );
    }

    if (showBackdropSky) {
      wash(
        Path()..addRect(Offset.zero & size),
        0,
        horizon,
        0xFF91A9C3,
        0xFFDEE3E5,
      );
    }

    final cloud = Paint()
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, distanceScale * 0.012);
    for (final (x, y, width, depth) in [
      (-0.10, 0.09, 0.37, 0.060),
      (0.16, 0.15, 0.42, 0.049),
      (0.52, 0.08, 0.55, 0.056),
      (0.68, 0.19, 0.35, 0.038),
      (0.07, 0.25, 0.68, 0.038),
      (0.37, 0.30, 0.51, 0.024),
    ]) {
      final left = x * w, top = y * h;
      final span = width * w, billow = depth * h;
      canvas.drawPath(
        Path()
          ..moveTo(left, top)
          ..cubicTo(
            left + span * 0.26,
            top - billow,
            left + span * 0.42,
            top + billow * 0.39,
            left + span,
            top - billow * 0.15,
          )
          ..cubicTo(
            left + span * 0.75,
            top + billow,
            left + span * 0.31,
            top + billow * 0.28,
            left,
            top + billow * 0.55,
          )
          ..close(),
        cloud..color = _tone(const Color(0xFFF0F1ED)).withValues(alpha: 0.73),
      );
    }

    Offset ridge(double x, double rise) =>
        Offset(x * w, horizon - rise * distanceScale);
    void range(
      List<(double, double)> profile,
      int crest,
      int foot, {
      bool wooded = false,
    }) {
      final [first, ...rest] = profile;
      final start = ridge(first.$1, first.$2);
      final mountain = Path()..moveTo(start.dx, start.dy);
      for (final (x, rise) in rest) {
        final point = ridge(x, rise);
        mountain.lineTo(point.dx, point.dy);
      }
      mountain
        ..lineTo(w, horizon)
        ..lineTo(0, horizon)
        ..close();
      wash(mountain, mountain.getBounds().top, horizon, crest, foot);
      if (!wooded) return;
      canvas.save();
      canvas.clipPath(mountain);
      final bounds = mountain.getBounds();
      final texture = Paint();
      for (var i = 0; i < 1750; i++) {
        final x = random.nextDouble() * w;
        final y = bounds.top + random.nextDouble() * bounds.height;
        final r = distanceScale * (0.001 + random.nextDouble() * 0.004);
        final glade = cos(x / distanceScale * 45 - y / distanceScale * 52);
        canvas.drawOval(
          Rect.fromCenter(center: Offset(x, y), width: r * 2.8, height: r),
          texture
            ..color = _tone(
              Color(glade > 0 ? 0xFF527266 : 0xFF253F43),
            ).withValues(alpha: 0.24),
        );
      }
      canvas.restore();
    }

    range(
      [
        (0, 0.056),
        (0.26, 0.079),
        (0.36, 0.057),
        (0.43, 0.078),
        (0.52, 0.058),
        (0.60, 0.070),
        (0.67, 0.050),
        (0.78, 0.076),
        (1, 0.033),
      ],
      0xFF8499AE,
      0xFFB4C0C5,
    );
    range(
      [
        (0, 0.063),
        (0.31, 0.083),
        (0.39, 0.055),
        (0.44, 0.061),
        (0.52, 0.046),
        (0.59, 0.031),
        (0.66, 0.049),
        (0.74, 0.056),
        (1, 0.022),
      ],
      0xFF6E879E,
      0xFFA0B1B9,
    );
    range(
      [
        (0, 0.176),
        (0.074, 0.181),
        (0.13, 0.163),
        (0.17, 0.140),
        (0.22, 0.123),
        (0.28, 0.094),
        (0.33, 0.082),
        (0.39, 0.053),
        (0.45, 0.025),
        (0.515, 0.009),
        (0.55, 0),
        (1, 0),
      ],
      0xFF526D82,
      0xFF3D594E,
      wooded: true,
    );
    range(
      [
        (0, 0),
        (0.56, 0),
        (0.60, 0.011),
        (0.67, 0.035),
        (0.74, 0.066),
        (0.80, 0.094),
        (0.85, 0.129),
        (0.91, 0.148),
        (0.95, 0.167),
        (1, 0.180),
      ],
      0xFF4B677C,
      0xFF365649,
      wooded: true,
    );

    cloud.maskFilter = MaskFilter.blur(BlurStyle.normal, distanceScale * 0.005);
    for (final (x, rise, span) in [
      (0.09, 0.117, 0.25),
      (0.28, 0.075, 0.19),
      (0.51, 0.067, 0.18),
      (0.80, 0.105, 0.17),
    ]) {
      final start = ridge(x, rise), end = ridge(x + span, rise - 0.025);
      canvas.drawPath(
        Path()
          ..moveTo(start.dx, start.dy)
          ..quadraticBezierTo(
            start.dx + span * w * 0.54,
            start.dy - distanceScale * 0.01,
            end.dx,
            end.dy,
          )
          ..quadraticBezierTo(
            start.dx + span * w * 0.63,
            start.dy + distanceScale * 0.02,
            start.dx,
            start.dy,
          )
          ..close(),
        cloud..color = _tone(const Color(0xFFCEDCE5)).withValues(alpha: 0.56),
      );
    }

    wash(
      Path()..addRect(Rect.fromLTRB(0, horizon, w, h)),
      horizon,
      h,
      0xFF8DA259,
      0xFF627D53,
    );
    for (var i = 0; i < 145; i++) {
      final x = w * i / 144;
      final y = horizon - distanceScale * (0.001 + random.nextDouble() * 0.005);
      final radius = distanceScale * (0.001 + random.nextDouble() * 0.0029);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(x, y),
          width: radius * 2.2,
          height: radius,
        ),
        paint..color = _tone(Color(i.isEven ? 0xFF557254 : 0xFF78906B)),
      );
    }
    for (final (y, thickness, color) in [
      (0.440, 0.008, 0xFF658148),
      (0.454, 0.007, 0xFFA6AB66),
      (0.469, 0.011, 0xFF728749),
      (0.489, 0.008, 0xFF5A733E),
    ]) {
      fill(
        Path()
          ..moveTo(0, y * h)
          ..quadraticBezierTo(w * 0.56, (y - 0.006) * h, w, (y + 0.001) * h)
          ..lineTo(w, (y + thickness) * h)
          ..quadraticBezierTo(
            w * 0.56,
            (y + thickness - 0.005) * h,
            0,
            (y + thickness) * h,
          )
          ..close(),
        color,
      );
    }

    final farmTop = h * 0.497;
    wash(
      Path()..addRect(Rect.fromLTRB(0, farmTop, w, h)),
      farmTop,
      h,
      0xFF839E4F,
      0xFF9BAFAC,
    );
    for (var i = 0; i < 480; i++) {
      final depth = pow(random.nextDouble(), 0.55).toDouble();
      final x = random.nextDouble() * w;
      final y = farmTop + (h - farmTop) * depth;
      final length =
          distanceScale * (0.002 + 0.026 * depth * random.nextDouble());
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(x, y),
          width: length,
          height: 0.25 + depth,
        ),
        paint..color = _tone(const Color(0xFFD3DBD9)).withValues(alpha: 0.23),
      );
    }

    // Rows share a vanishing point and widen toward the camera.
    const columns = 39;
    const rows = 76;
    for (var row = 0; row < rows; row++) {
      final depth = pow((row + 0.5) / rows, 2.25).toDouble() * 1.035;
      final spread = 0.21 + depth * 0.98;
      final y = farmTop + depth * (h - farmTop);
      final stem = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = max(0.32, distanceScale * (0.0009 + depth * 0.0025));
      final firstColumn = (-0.17 * columns / spread).floor();
      final lastColumn = (0.87 * columns / spread).ceil();
      for (var column = firstColumn; column <= lastColumn; column++) {
        final x =
            w *
            (0.15 +
                (column + (random.nextDouble() - 0.5) * 0.55) *
                    spread /
                    columns);
        if (x < -8 || x > w + 8) continue;
        final foot = Offset(
          x,
          y + (random.nextDouble() - 0.5) * depth * h * 0.012,
        );
        final length =
            distanceScale *
            (0.004 + depth * 0.051) *
            (0.58 + random.nextDouble() * 0.62);
        final rice = Path()
          ..moveTo(foot.dx - length * 0.22, foot.dy - length * 0.83)
          ..quadraticBezierTo(
            foot.dx - length * 0.08,
            foot.dy - length * 0.54,
            foot.dx,
            foot.dy,
          )
          ..quadraticBezierTo(
            foot.dx + length * 0.11,
            foot.dy - length * 0.71,
            foot.dx + length * 0.21,
            foot.dy - length,
          )
          ..moveTo(foot.dx, foot.dy)
          ..quadraticBezierTo(
            foot.dx - length * 0.22,
            foot.dy - length * 0.53,
            foot.dx - length * 0.37,
            foot.dy - length * 0.61,
          );
        canvas.drawPath(
          rice,
          stem
            ..color = _tone(
              Color((column + row).isEven ? 0xFF547337 : 0xFF78974A),
            ),
        );
      }
    }

    // The far end sweeps left across the distant field boundary.
    double roadCenter(double t) =>
        -0.046 + 0.186 * (1 - exp(-13 * t)) + 0.084 * t * t;
    double roadHalfWidth(double t) => 0.006 + 0.183 * t;
    double roadY(double t) => 0.493 + 0.507 * t * (0.71 + 0.29 * t);

    Path lane(double edge) {
      final strip = Path();
      const samples = 56;
      for (var i = 0; i <= samples; i++) {
        final t = i / samples;
        final half = roadHalfWidth(t) + edge * (0.002 + t * 0.019);
        final x = w * (roadCenter(t) - half);
        final y = h * roadY(t);
        if (i == 0) {
          strip.moveTo(x, y);
        } else {
          strip.lineTo(x, y);
        }
      }
      for (var i = samples; i >= 0; i--) {
        final t = i / samples;
        final half = roadHalfWidth(t) + edge * (0.002 + t * 0.019);
        strip.lineTo(w * (roadCenter(t) + half), h * roadY(t));
      }
      return strip..close();
    }

    fill(lane(1), 0xFF6B7948);
    final road = lane(0);
    wash(road, farmTop, h, 0xFF969D9A, 0xFF555D61);
    canvas.save();
    canvas.clipPath(road);
    for (var i = 0; i < 390; i++) {
      final t = sqrt(random.nextDouble());
      final x =
          w *
          (roadCenter(t) + roadHalfWidth(t) * (random.nextDouble() * 2 - 1));
      final y = h * roadY(t);
      final r = distanceScale * (0.001 + 0.003 * t * random.nextDouble());
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, y), width: r * 2, height: r),
        paint..color = _tone(Color(i.isEven ? 0xFF767B75 : 0xFF4E565B)),
      );
    }
    if (wetGround) {
      for (final (t, side, width) in [
        (0.078, 0.10, 0.011),
        (0.20, -0.28, 0.018),
        (0.38, 0.36, 0.028),
        (0.55, 0.22, 0.050),
        (0.59, -0.35, 0.019),
        (0.76, 0.31, 0.065),
        (0.92, -0.42, 0.048),
      ]) {
        final x = w * (roadCenter(t) + roadHalfWidth(t) * side),
            y = h * roadY(t);
        final span = w * width, rise = distanceScale * t * 0.038;
        fill(
          Path()
            ..moveTo(x - span * 0.54, y + rise * 0.1)
            ..cubicTo(
              x - span * 0.25,
              y - rise,
              x + span * 0.15,
              y - rise * 0.3,
              x + span * 0.37,
              y - rise,
            )
            ..quadraticBezierTo(
              x + span * 0.74,
              y + rise * 0.16,
              x + span * 0.20,
              y + rise * 0.65,
            )
            ..quadraticBezierTo(
              x - span * 0.2,
              y + rise * 0.78,
              x - span * 0.54,
              y + rise * 0.1,
            )
            ..close(),
          0xFF929FA4,
        );
      }
    }
    canvas.restore();

    // Irregular grass on both verges anchors the road to the paddy.
    for (var i = 0; i < 152; i++) {
      final t = sqrt(random.nextDouble());
      final side = i.isEven ? -1.0 : 1.0;
      final x =
          w *
          (roadCenter(t) +
              side *
                  (roadHalfWidth(t) +
                      (0.003 + 0.017 * t) * random.nextDouble()));
      final y = h * roadY(t);
      final reach = distanceScale * t * (random.nextDouble() - 0.24) * 0.034;
      final length = distanceScale * (0.002 + 0.024 * t * random.nextDouble());
      fill(
        Path()
          ..moveTo(x, y)
          ..quadraticBezierTo(
            x + reach * 0.30,
            y - length * 0.8,
            x + reach,
            y - length,
          )
          ..quadraticBezierTo(
            x + reach * 0.46 + 1.4,
            y - length * 0.64,
            x + 1.4,
            y,
          )
          ..close(),
        i % 3 == 0 ? 0xFF95A15A : 0xFF536B3D,
      );
    }
  }
}
