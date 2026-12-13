part of 'biome_scenery_layer.dart';

extension _ErshuiBackdrop on _SceneryPainter {
  void _drawErshuiBackdrop(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final ridgeBase = _ErshuiPerspective(size).fieldTop;
    final unit = min(w, h * 1.45);
    final rng = Random(237);
    final paint = Paint();

    void wash(Path path, double top, double bottom, int high, int low) {
      canvas.drawPath(
        path,
        Paint()
          ..shader = ui.Gradient.linear(Offset(0, top), Offset(0, bottom), [
            _tone(Color(high)),
            _tone(Color(low)),
          ]),
      );
    }

    if (showBackdropSky) {
      wash(
        Path()..addRect(Offset.zero & size),
        0,
        ridgeBase,
        0xFF9CB2CC,
        0xFFDCE3E7,
      );
    }
    final mist = Paint()
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, unit * 0.009);
    for (final (x, y, span, lift) in [
      (0.04, 0.085, 0.51, 0.037),
      (0.15, 0.142, 0.43, 0.024),
      (0.51, 0.035, 0.52, 0.043),
      (0.56, 0.112, 0.50, 0.031),
    ]) {
      final a = Offset(w * x, h * y);
      final b = a.translate(w * span, -unit * lift * 0.4);
      canvas.drawPath(
        Path()
          ..moveTo(a.dx, a.dy)
          ..cubicTo(
            a.dx + w * span * 0.26,
            a.dy - unit * lift,
            a.dx + w * span * 0.65,
            a.dy + unit * lift,
            b.dx,
            b.dy,
          )
          ..quadraticBezierTo(
            a.dx + w * span * 0.49,
            a.dy + unit * lift * 1.35,
            a.dx,
            a.dy,
          )
          ..close(),
        mist..color = _tone(const Color(0xFFF2F2EC)).withValues(alpha: 0.63),
      );
    }

    void mountain(
      List<(double, double)> profile,
      int crest,
      int base, {
      required int details,
    }) {
      final first = profile.first;
      final slope = Path()..moveTo(w * first.$1, ridgeBase - unit * first.$2);
      for (final (x, height) in profile.skip(1)) {
        slope.lineTo(w * x, ridgeBase - unit * height);
      }
      slope
        ..lineTo(w, ridgeBase + 1)
        ..lineTo(0, ridgeBase + 1)
        ..close();
      final bounds = slope.getBounds();
      wash(slope, bounds.top, ridgeBase, crest, base);
      canvas.save();
      canvas.clipPath(slope);
      for (var i = 0; i < details; i++) {
        final x = w * rng.nextDouble();
        final y = bounds.top + bounds.height * rng.nextDouble();
        final shade = sin(x / unit * 64 + y / unit * 39) + cos(y / unit * 58);
        final r = unit * (0.0009 + rng.nextDouble() * 0.005);
        canvas.drawOval(
          Rect.fromCenter(center: Offset(x, y), width: r * 2.5, height: r),
          paint
            ..color = _tone(
              Color(shade > 0.55 ? 0xFFB4C4BF : 0xFF3E615E),
            ).withValues(alpha: 0.23),
        );
      }
      canvas.restore();
    }

    mountain(
      [
        (0, 0.041),
        (0.16, 0.076),
        (0.22, 0.087),
        (0.30, 0.096),
        (0.38, 0.094),
        (0.45, 0.121),
        (0.50, 0.132),
        (0.58, 0.145),
        (0.64, 0.160),
        (0.71, 0.162),
        (0.77, 0.153),
        (0.83, 0.161),
        (0.91, 0.190),
        (1, 0.197),
      ],
      0xFF57768F,
      0xFF8AA7AE,
      details: 1340,
    );
    mountain(
      [
        (0, 0.036),
        (0.16, 0.025),
        (0.26, 0.037),
        (0.36, 0.052),
        (0.45, 0.058),
        (0.54, 0.077),
        (0.62, 0.086),
        (0.69, 0.095),
        (0.78, 0.104),
        (0.84, 0.121),
        (0.92, 0.133),
        (1, 0.151),
      ],
      0xFF5F8289,
      0xFF799D87,
      details: 1720,
    );

    for (final (left, rise, width) in [
      (0.19, 0.065, 0.33),
      (0.46, 0.103, 0.29),
      (0.72, 0.122, 0.32),
    ]) {
      final a = Offset(w * left, ridgeBase - unit * rise);
      final b = a.translate(w * width, -unit * 0.039);
      canvas.drawPath(
        Path()
          ..moveTo(a.dx, a.dy)
          ..cubicTo(
            a.dx + w * width * 0.35,
            a.dy + unit * 0.025,
            a.dx + w * width * 0.58,
            a.dy - unit * 0.045,
            b.dx,
            b.dy,
          )
          ..cubicTo(
            a.dx + w * width * 0.72,
            a.dy - unit * 0.011,
            a.dx + w * width * 0.31,
            a.dy + unit * 0.034,
            a.dx,
            a.dy,
          )
          ..close(),
        mist..color = _tone(const Color(0xFFE1E9E8)).withValues(alpha: 0.62),
      );
    }

    // Irrigated plots begin under a low line of trees and tiled village roofs.
    for (var i = 0; i < 120; i++) {
      final x = w * (0.16 + rng.nextDouble() * 0.86);
      final y = ridgeBase - unit * (0.003 + rng.nextDouble() * 0.014);
      final crown = unit * (0.002 + rng.nextDouble() * 0.008);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(x, y),
          width: crown * 2.8,
          height: crown * 1.5,
        ),
        paint..color = _tone(Color(i.isEven ? 0xFF4F6D57 : 0xFF728971)),
      );
    }
    _drawErshuiVillage(canvas, size, ridgeBase, unit);
  }

  void _drawErshuiVillage(
    Canvas canvas,
    Size size,
    double ridgeBase,
    double unit,
  ) {
    final paint = Paint();
    Offset at(double x, double up) =>
        Offset(size.width * x, ridgeBase - unit * up);

    void face(List<Offset> points, int color) {
      canvas.drawPath(
        Path()..addPolygon(points, true),
        paint..color = _tone(Color(color)),
      );
    }

    void house({
      required double x,
      required double width,
      required double height,
      required double base,
      required int wall,
      required _ErshuiRoof roof,
      required int bays,
      bool twoStoreys = false,
    }) {
      final right = x + width;
      final eaves = base + height;
      final depth = width * 0.13;
      final sideRise = height * 0.13;
      final roofLift = height * (roof == _ErshuiRoof.flat ? 0.13 : 0.23);
      final opening = _tone(const Color(0xFF677A7B));
      final recess = _tone(const Color(0xFF869693));

      face([
        at(right, base),
        at(right + depth, base + sideRise),
        at(right + depth, eaves + sideRise),
        at(right, eaves),
      ], 0xFFA0ABA7);
      canvas.drawRect(
        Rect.fromPoints(at(x, eaves), at(right, base)),
        paint..color = _tone(Color(wall)),
      );
      if (roof == _ErshuiRoof.gable) {
        final ridge = eaves + roofLift + sideRise;
        face([
          at(right, eaves),
          at(right + depth * 0.58, ridge),
          at(right + depth, eaves + sideRise),
        ], 0xFFAAB6B2);
        face([
          at(x - depth * 0.4, eaves),
          at(x + depth * 0.46, ridge),
          at(right + depth * 0.58, ridge),
          at(right + depth * 0.06, eaves),
        ], 0xFFA9B6B7);
      } else {
        final inset = roof == _ErshuiRoof.hipped ? width * 0.17 : 0.0;
        face([
          at(x - depth * 0.45, eaves),
          at(x + inset, eaves + roofLift),
          at(right + depth - inset, eaves + roofLift + sideRise),
          at(right + depth * 0.25, eaves),
        ], roof == _ErshuiRoof.hipped ? 0xFFB0BBBD : 0xFFBEC6C1);
        if (roof == _ErshuiRoof.flat) {
          face([
            at(x - depth * 0.42, eaves),
            at(right + depth * 0.25, eaves),
            at(right + depth * 0.25, eaves - height * 0.12),
            at(x - depth * 0.42, eaves - height * 0.12),
          ], 0xFF8C9C9A);
        }
      }

      for (var floor = 0; floor < (twoStoreys ? 2 : 1); floor++) {
        for (var bay = 0; bay < bays; bay++) {
          final center = x + width * (bay + 0.62) / (bays + 0.25);
          final bottom = base + height * (floor == 0 ? 0.10 : 0.60);
          final span = width / (bays + 1) * (bay.isEven ? 0.37 : 0.28);
          final head = bottom + height * (floor == 0 && bay == 0 ? 0.32 : 0.22);
          canvas.drawRect(
            Rect.fromPoints(
              at(center - span / 2, head),
              at(center + span / 2, bottom),
            ),
            paint..color = bay.isEven || floor == 1 ? opening : recess,
          );
        }
      }
    }

    // Trace the roof groups from left to right, with the taller blocks on the right side of the reference.
    house(
      x: 0.174,
      width: 0.042,
      height: 0.021,
      base: 0.007,
      wall: 0xFFB8C2BF,
      roof: _ErshuiRoof.flat,
      bays: 2,
      twoStoreys: true,
    );
    house(
      x: 0.252,
      width: 0.032,
      height: 0.018,
      base: 0.008,
      wall: 0xFFBAC2B9,
      roof: _ErshuiRoof.hipped,
      bays: 2,
    );
    house(
      x: 0.289,
      width: 0.028,
      height: 0.012,
      base: 0.005,
      wall: 0xFFA7B5AB,
      roof: _ErshuiRoof.flat,
      bays: 2,
    );
    house(
      x: 0.352,
      width: 0.069,
      height: 0.022,
      base: 0.006,
      wall: 0xFFADB9B5,
      roof: _ErshuiRoof.flat,
      bays: 5,
      twoStoreys: true,
    );
    house(
      x: 0.424,
      width: 0.026,
      height: 0.014,
      base: 0.005,
      wall: 0xFFBEC8BF,
      roof: _ErshuiRoof.flat,
      bays: 2,
    );
    house(
      x: 0.458,
      width: 0.051,
      height: 0.025,
      base: 0.006,
      wall: 0xFFC4CDC9,
      roof: _ErshuiRoof.hipped,
      bays: 3,
      twoStoreys: true,
    );
    house(
      x: 0.547,
      width: 0.034,
      height: 0.016,
      base: 0.009,
      wall: 0xFFBBC8C3,
      roof: _ErshuiRoof.flat,
      bays: 3,
    );
    house(
      x: 0.587,
      width: 0.041,
      height: 0.023,
      base: 0.009,
      wall: 0xFFB8C4BF,
      roof: _ErshuiRoof.hipped,
      bays: 3,
      twoStoreys: true,
    );
    house(
      x: 0.637,
      width: 0.055,
      height: 0.032,
      base: 0.005,
      wall: 0xFFC7CFCB,
      roof: _ErshuiRoof.flat,
      bays: 4,
      twoStoreys: true,
    );
    house(
      x: 0.657,
      width: 0.037,
      height: 0.011,
      base: 0.037,
      wall: 0xFFC7CFCB,
      roof: _ErshuiRoof.flat,
      bays: 2,
    );
    house(
      x: 0.685,
      width: 0.035,
      height: 0.014,
      base: 0.004,
      wall: 0xFFA8B6AE,
      roof: _ErshuiRoof.flat,
      bays: 2,
    );
    house(
      x: 0.750,
      width: 0.034,
      height: 0.014,
      base: 0.004,
      wall: 0xFFA2B0AC,
      roof: _ErshuiRoof.flat,
      bays: 3,
    );
    house(
      x: 0.779,
      width: 0.080,
      height: 0.033,
      base: 0.004,
      wall: 0xFFCED5D0,
      roof: _ErshuiRoof.hipped,
      bays: 5,
      twoStoreys: true,
    );
    house(
      x: 0.859,
      width: 0.078,
      height: 0.036,
      base: 0.003,
      wall: 0xFFC1CBC9,
      roof: _ErshuiRoof.gable,
      bays: 5,
      twoStoreys: true,
    );
    house(
      x: 0.838,
      width: 0.068,
      height: 0.014,
      base: 0.003,
      wall: 0xFF9AAEAA,
      roof: _ErshuiRoof.flat,
      bays: 4,
    );
    house(
      x: 0.951,
      width: 0.033,
      height: 0.016,
      base: 0.006,
      wall: 0xFFACBDB7,
      roof: _ErshuiRoof.flat,
      bays: 3,
    );
    house(
      x: 0.988,
      width: 0.032,
      height: 0.012,
      base: 0.004,
      wall: 0xFFC6D0CA,
      roof: _ErshuiRoof.hipped,
      bays: 2,
    );
  }
}

enum _ErshuiRoof { flat, hipped, gable }
