part of 'biome_scenery_layer.dart';

extension _TamsuiEstuary on _SceneryPainter {
  void _drawTamsuiEstuary(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final unit = min(w, h * 1.33);
    final random = Random(251);
    final paint = Paint();

    Path shape(List<Offset> points) => Path()..addPolygon(points, true);

    void fill(Path path, int color) {
      canvas.drawPath(path, paint..color = _tone(Color(color)));
    }

    void wash(Path path, double a, double b, int light, int dark) {
      canvas.drawPath(
        path,
        Paint()
          ..shader = ui.Gradient.linear(Offset(0, a), Offset(0, b), [
            _tone(Color(light)),
            _tone(Color(dark)),
          ]),
      );
    }

    final shore = h * 0.285;
    wash(Path()..addRect(Offset.zero & size), 0, shore, 0xFF9FAFC5, 0xFFD6DDE3);
    final cloud = Paint()
      ..color = _tone(const Color(0xFFE3E6E8)).withValues(alpha: 0.68)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, unit * 0.013);
    for (final (x, y, span) in [
      (0.25, 0.025, 0.46),
      (0.63, 0.068, 0.49),
      (0.47, 0.121, 0.40),
      (0.18, 0.17, 0.47),
    ]) {
      final a = Offset(x * w, y * h);
      final b = a.translate(span * w, -unit * 0.024);
      canvas.drawPath(
        Path()
          ..moveTo(a.dx, a.dy)
          ..cubicTo(
            a.dx + span * w * 0.31,
            a.dy - unit * 0.04,
            a.dx + span * w * 0.50,
            a.dy + unit * 0.033,
            b.dx,
            b.dy,
          )
          ..quadraticBezierTo(
            a.dx + span * w * 0.60,
            a.dy + unit * 0.066,
            a.dx,
            a.dy,
          )
          ..close(),
        cloud,
      );
    }

    final hills = Path()
      ..moveTo(w * 0.30, shore)
      ..cubicTo(
        w * 0.44,
        shore - unit * 0.009,
        w * 0.54,
        shore - unit * 0.054,
        w * 0.65,
        shore - unit * 0.051,
      )
      ..cubicTo(
        w * 0.69,
        shore - unit * 0.06,
        w * 0.73,
        shore - unit * 0.075,
        w * 0.79,
        shore - unit * 0.069,
      )
      ..cubicTo(
        w * 0.85,
        shore - unit * 0.103,
        w * 0.88,
        shore - unit * 0.063,
        w * 0.94,
        shore - unit * 0.087,
      )
      ..quadraticBezierTo(
        w * 0.98,
        shore - unit * 0.098,
        w,
        shore - unit * 0.081,
      )
      ..lineTo(w, shore + unit * 0.011)
      ..lineTo(w * 0.30, shore + unit * 0.011)
      ..close();
    wash(hills, shore - unit * 0.11, shore, 0xFF647E96, 0xFF74918F);

    for (var i = 0; i < 77; i++) {
      final fraction = 0.39 + random.nextDouble() * 0.61;
      final width = unit * (0.002 + random.nextDouble() * 0.007);
      final height = unit * (0.003 + random.nextDouble() * 0.015);
      final bottom =
          shore - (fraction * 0.019 + random.nextDouble() * 0.010) * unit;
      canvas.drawRect(
        Rect.fromLTWH(fraction * w, bottom - height, width, height),
        paint..color = _tone(Color(i.isEven ? 0xFF9CA9AC : 0xFFB6ABAB)),
      );
    }

    wash(
      Path()..addRect(Rect.fromLTRB(0, shore, w, h * 0.53)),
      shore,
      h * 0.53,
      0xFF9EAFBE,
      0xFF718F9A,
    );
    for (var i = 0; i < 115; i++) {
      final x = random.nextDouble() * w;
      final y = shore + random.nextDouble() * h * 0.12;
      final length = unit * (0.009 + random.nextDouble() * 0.085);
      canvas.drawLine(
        Offset(x, y),
        Offset(x + length, y),
        Paint()
          ..strokeWidth = max(0.45, unit * 0.002)
          ..color = _tone(const Color(0xFFDCE6E9)).withValues(alpha: 0.34),
      );
    }

    final mud = Path()
      ..moveTo(0, h * 0.378)
      ..cubicTo(w * 0.34, h * 0.37, w * 0.71, h * 0.43, w, h * 0.408)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    wash(mud, h * 0.385, h, 0xFF6D7563, 0xFF55554C);
    canvas.save();
    canvas.clipPath(mud);
    for (var i = 0; i < 460; i++) {
      final depth = random.nextDouble();
      final x = w * random.nextDouble();
      final y = h * (0.38 + depth * 0.62);
      final width = unit * (0.001 + depth * random.nextDouble() * 0.026);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(x, y),
          width: width,
          height: width * 0.22,
        ),
        paint..color = _tone(Color(i.isEven ? 0xFF858C82 : 0xFF484F45)),
      );
    }
    canvas.restore();

    final distantMangroves = Path()
      ..moveTo(0, h * 0.344)
      ..cubicTo(w * 0.17, h * 0.347, w * 0.20, h * 0.363, w * 0.32, h * 0.365)
      ..cubicTo(w * 0.44, h * 0.364, w * 0.48, h * 0.385, w * 0.58, h * 0.377)
      ..cubicTo(w * 0.73, h * 0.379, w * 0.83, h * 0.399, w, h * 0.381)
      ..lineTo(w, h * 0.451)
      ..cubicTo(w * 0.65, h * 0.467, w * 0.28, h * 0.419, 0, h * 0.417)
      ..close();
    wash(distantMangroves, h * 0.344, h * 0.462, 0xFF829457, 0xFF3C5434);
    canvas.save();
    canvas.clipPath(distantMangroves);
    for (var i = 0; i < 710; i++) {
      final x = random.nextDouble() * w;
      final y = h * (0.34 + random.nextDouble() * 0.13);
      final r = unit * (0.002 + random.nextDouble() * 0.006);
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, y), width: r * 2, height: r),
        paint..color = _tone(Color(i.isEven ? 0xFF63783F : 0xFF8EA052)),
      );
    }
    canvas.restore();

    final twig = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    const leaves = [0xFF253D27, 0xFF384E2F, 0xFF536535, 0xFF687C43, 0xFF899654];
    final treeCount = min(325, (193 * max(1, h / w)).round());
    for (var i = 0; i < treeCount; i++) {
      final depth = pow(i / (treeCount - 1), 1.35).toDouble();
      final x = w * random.nextDouble();
      final y = h * (0.375 + depth * 0.65 + random.nextDouble() * 0.025);
      final trunk =
          unit * (0.029 + depth * 0.175) * (0.61 + random.nextDouble() * 0.52);
      final foot = Offset(x, y);
      final crown = foot.translate((random.nextDouble() - 0.5) * trunk, -trunk);
      final fork = Offset.lerp(foot, crown, 0.51)!;
      final roots = Path();
      for (var root = -2; root <= 2; root++) {
        roots
          ..moveTo(fork.dx, fork.dy)
          ..quadraticBezierTo(
            foot.dx + root * trunk * 0.17,
            foot.dy - trunk * 0.13,
            foot.dx + root * trunk * 0.25,
            foot.dy + trunk * (root.abs() * 0.037),
          );
      }
      final foliage = Path()
        ..moveTo(foot.dx, foot.dy)
        ..quadraticBezierTo(fork.dx, fork.dy, crown.dx, crown.dy)
        ..moveTo(fork.dx, fork.dy)
        ..lineTo(crown.dx - trunk * 0.55, crown.dy + trunk * 0.15)
        ..moveTo(fork.dx, fork.dy)
        ..lineTo(crown.dx + trunk * 0.51, crown.dy + trunk * 0.08);
      canvas.drawPath(
        roots,
        twig
          ..strokeWidth = max(0.37, trunk * 0.041)
          ..color = _tone(const Color(0xFF373A30)),
      );
      canvas.drawPath(
        foliage,
        twig
          ..strokeWidth = max(0.5, trunk * 0.052)
          ..color = _tone(const Color(0xFF49493B)),
      );
      for (var leaf = 0; leaf < 29; leaf++) {
        final angle = random.nextDouble() * 2 * pi;
        final radial = sqrt(random.nextDouble());
        final center = crown.translate(
          cos(angle) * trunk * radial * 0.83,
          sin(angle) * trunk * radial * 0.38,
        );
        final length = trunk * (0.13 + random.nextDouble() * 0.20);
        canvas.save();
        canvas.translate(center.dx, center.dy);
        canvas.rotate(angle);
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset.zero,
            width: length,
            height: length * 0.47,
          ),
          paint..color = _tone(Color(leaves[random.nextInt(leaves.length)])),
        );
        canvas.restore();
      }
    }

    // Plank seams, posts, and rail ends share the same perspective.
    Offset deck(double across, double depth) => Offset(
      w *
          (0.027 -
              0.17 * depth -
              0.10 * exp(-8 * depth) +
              across * (0.025 + 0.66 * depth)),
      h * (0.376 + 0.624 * depth) - across * unit * 0.035 * depth,
    );
    Path projectedStrip(
      double end,
      Offset Function(double) firstEdge,
      Offset Function(double) secondEdge,
    ) {
      const segments = 48;
      return shape([
        for (var i = 0; i <= segments; i++) firstEdge(end * i / segments),
        for (var i = segments; i >= 0; i--) secondEdge(end * i / segments),
      ]);
    }

    final boards = projectedStrip(1.12, (t) => deck(0, t), (t) => deck(1, t));
    fill(boards, wetGround ? 0xFF565550 : 0xFF71685A);
    canvas.save();
    canvas.clipPath(boards);
    const planks = 43;
    for (var i = 0; i < planks; i++) {
      final a = pow(i / planks, 1.75).toDouble();
      final b = pow((i + 0.91) / planks, 1.75).toDouble();
      final left = deck(0, a), right = deck(1, a);
      final tone = i % 3;
      final shade = wetGround
          ? [0xFF656764, 0xFF535552, 0xFF6C6960]
          : [0xFF7C7466, 0xFF6A6253, 0xFF817766];
      fill(shape([left, right, deck(1, b), deck(0, b)]), shade[tone]);
      for (var grain = 0; grain < 4; grain++) {
        final depth = a + (b - a) * random.nextDouble();
        final across = random.nextDouble();
        final start = deck(across, depth);
        final end = deck(min(1, across + random.nextDouble() * 0.44), depth);
        canvas.drawLine(
          start,
          end,
          twig
            ..strokeWidth = max(0.35, unit * depth * 0.0018)
            ..color = _tone(const Color(0xFFAF9F89)).withValues(alpha: 0.29),
        );
      }
      if (wetGround && i.isEven) {
        final across = 0.35 + 0.22 * sin(i * 0.19);
        canvas.drawLine(
          deck(across - 0.14, (a + b) / 2),
          deck(across + 0.17, (a + b) / 2),
          twig
            ..strokeWidth = max(0.55, unit * b * 0.010)
            ..color = _tone(const Color(0xFFD1DDE1)).withValues(alpha: 0.33),
        );
      }
    }
    canvas.restore();

    Offset railing(double depth, double level) => deck(1, depth).translate(
      0,
      -(unit * 0.021 + depth * min(unit * 0.40, h * 0.40)) * level,
    );

    for (final level in [0.44, 0.83]) {
      const railEnd = 1.75;
      Offset edge(double depth) => railing(depth, level);
      double thickness(double depth) =>
          unit * (0.003 + 0.044 * depth / railEnd);
      fill(
        projectedStrip(
          railEnd,
          edge,
          (t) => edge(t).translate(0, thickness(t)),
        ),
        0xFF58574A,
      );
      fill(
        projectedStrip(
          railEnd,
          edge,
          (t) => edge(t).translate(
            unit * (0.002 + 0.016 * t / railEnd),
            -thickness(t) * 0.42,
          ),
        ),
        0xFF888779,
      );
      for (var i = 0; i < 39; i++) {
        final t = 0.05 + random.nextDouble() * 0.95;
        final depth = railEnd * t;
        final point = edge(
          depth,
        ).translate(0, thickness(depth) * random.nextDouble() * 0.72);
        canvas.drawLine(
          point,
          point.translate(unit * 0.014 * t, unit * 0.006 * t),
          twig
            ..strokeWidth = 0.65
            ..color = _tone(const Color(0xFF9C9985)),
        );
      }
    }
    for (final depth in [0.035, 0.078, 0.134, 0.219, 0.352, 0.56, 0.91, 1.44]) {
      final base = deck(1, depth), top = railing(depth, 1);
      final breadth = unit * (0.007 + 0.043 * depth);
      final left = top.translate(-breadth * 0.54, 0);
      final right = top.translate(breadth * 0.45, -breadth * 0.15);
      fill(
        shape([
          left,
          right,
          base.translate(breadth * 0.45, 0),
          base.translate(-breadth * 0.54, breadth * 0.10),
        ]),
        0xFF696658,
      );
      fill(
        shape([
          right,
          right.translate(breadth * 0.30, breadth * 0.11),
          base.translate(breadth * 0.75, breadth * 0.10),
          base.translate(breadth * 0.45, 0),
        ]),
        0xFF484A3C,
      );
      fill(
        shape([
          left,
          right,
          right.translate(breadth * 0.30, breadth * 0.11),
          left.translate(breadth * 0.28, breadth * 0.23),
        ]),
        0xFF9C998B,
      );
      canvas.drawLine(
        left.translate(breadth * 0.30, breadth * 0.28),
        base.translate(-breadth * 0.24, 0),
        twig
          ..strokeWidth = max(0.45, breadth * 0.12)
          ..color = _tone(const Color(0xFF928D76)),
      );
    }

    final canopy = Path()
      ..moveTo(-w * 0.03, h * 0.235)
      ..quadraticBezierTo(w * 0.13, h * 0.115, w * 0.47, h * 0.002)
      ..moveTo(w * 0.076, h * 0.162)
      ..quadraticBezierTo(w * 0.13, h * 0.093, w * 0.075, -h * 0.014)
      ..moveTo(w * 0.20, h * 0.096)
      ..quadraticBezierTo(w * 0.33, h * 0.107, w * 0.49, h * 0.145);
    canvas.drawPath(
      canopy,
      twig
        ..strokeWidth = unit * 0.014
        ..color = _tone(const Color(0xFF414536)),
    );
    for (final (x, y, spreadX, spreadY) in [
      (0.05, 0.075, 0.18, 0.105),
      (0.23, 0.034, 0.20, 0.075),
      (0.37, 0.016, 0.16, 0.058),
      (0.41, 0.132, 0.10, 0.058),
      (0.016, 0.189, 0.11, 0.087),
    ]) {
      for (var i = 0; i < 59; i++) {
        final angle = random.nextDouble() * 2 * pi;
        final radius = sqrt(random.nextDouble());
        final length = unit * (0.013 + random.nextDouble() * 0.026);
        canvas.save();
        canvas.translate(
          w * (x + cos(angle) * radius * spreadX),
          h * (y + sin(angle) * radius * spreadY),
        );
        canvas.rotate(angle);
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset.zero,
            width: length,
            height: length * 0.47,
          ),
          paint..color = _tone(Color(leaves[random.nextInt(leaves.length)])),
        );
        canvas.restore();
      }
    }
  }
}
