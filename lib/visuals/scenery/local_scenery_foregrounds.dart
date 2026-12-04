part of 'biome_scenery_layer.dart';

extension _LocalSceneryForegrounds on _SceneryPainter {
  void _frameLandscape(Canvas canvas, Size size) {
    final (x, zoom) = switch (variant) {
      LandscapeVariant.centralPlains => (0.58, 1.32),
      LandscapeVariant.southPlains => (0.40, 1.36),
      LandscapeVariant.northHills => (0.62, 1.32),
      LandscapeVariant.northTerraces => (0.46, 1.28),
      LandscapeVariant.centralHills => (0.38, 1.30),
      LandscapeVariant.centralValley => (0.50, 1.00),
      LandscapeVariant.eastRiftValley => (0.65, 1.26),
      LandscapeVariant.eastFoothills => (0.52, 1.29),
      LandscapeVariant.northEstuary => (0.68, 1.26),
      LandscapeVariant.southCoast => (0.12, 1.30),
      LandscapeVariant.eastCoast => (0.36, 1.32),
    };
    final anchor = Offset(size.width * x, size.height * 0.60);
    canvas.translate(anchor.dx, anchor.dy);
    canvas.scale(zoom);
    canvas.translate(-anchor.dx, -anchor.dy);
    if (variant == LandscapeVariant.centralPlains) {
      canvas.translate(0, -size.height * 0.15);
    } else if (variant == LandscapeVariant.southPlains) {
      canvas.translate(0, -size.height * 0.075);
    }
  }

  void _drawLocalForeground(Canvas canvas, Size size, _SceneryPalette p) {
    final rng = Random(seed + 101);
    final w = size.width, h = size.height;
    final scale = min(w / 540, h / 410);
    switch (variant) {
      case LandscapeVariant.centralPlains:
        _ershuiCanal(canvas, size, p, rng);
        _canalCanopy(canvas, size, p, rng);
      case LandscapeVariant.southPlains:
        _nearPineapples(canvas, size, p, rng, scale);
      case LandscapeVariant.northHills:
        _maokongTeaWalk(canvas, size, p, rng);
      case LandscapeVariant.northTerraces:
        _terraceWall(canvas, size, p, rng, scale);
      case LandscapeVariant.centralHills:
        _songbolingTeaLane(canvas, size, p, rng, scale);
      case LandscapeVariant.centralValley:
        break; // The riverbed fills the foreground.
      case LandscapeVariant.eastRiftValley:
        canvas.save();
        canvas.translate(size.width, 0);
        canvas.scale(-1, 1);
        _nearRice(canvas, size, p, rng, scale);
        canvas.restore();
      case LandscapeVariant.eastFoothills:
        _nearDaylilies(canvas, size, p, rng, scale);
      case LandscapeVariant.northEstuary:
        _mangroveWalk(canvas, size, p, rng, scale);
      case LandscapeVariant.southCoast:
        _coralShelf(canvas, size, p, rng, scale);
      case LandscapeVariant.eastCoast:
        break; // The shoreline already includes the foreground shingle.
    }
  }

  void _ershuiCanal(Canvas canvas, Size size, _SceneryPalette p, Random rng) {
    final w = size.width, h = size.height;
    final view = _ErshuiPerspective(size);
    final ground = Rect.fromLTRB(0, h * 0.465, w, h);
    canvas.drawRect(
      ground,
      Paint()
        ..shader = ui.Gradient.linear(ground.topCenter, ground.bottomCenter, [
          Color.lerp(p.land, p.haze, 0.19)!,
          Color.lerp(p.land, p.water, 0.21)!,
        ]),
    );

    final stems = Path();
    const near = -0.27;
    const far = 3.6;
    for (double z = near; z < far; z += 0.165 + max(z, 0) * 0.07) {
      for (double x = 1.18; x < 10; x += 0.21) {
        final rowX = x + rng.nextDouble() * 0.13;
        final rowZ = z + rng.nextDouble() * 0.08;
        final foot = view.at(rowX, rowZ);
        if (foot.dx > w + 4 || foot.dy > h + 8) continue;
        final tip = view.at(
          rowX + 0.035,
          rowZ,
          0.018 + rng.nextDouble() * 0.012,
        );
        final leaf = view.at(rowX - 0.045, rowZ, 0.014);
        stems
          ..moveTo(leaf.dx, leaf.dy)
          ..lineTo(foot.dx, foot.dy)
          ..lineTo(tip.dx, tip.dy);
      }
    }
    canvas.drawPath(
      stems,
      Paint()
        ..color = Color.lerp(p.tree, p.accent, 0.18)!
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = min(w, h) * 0.0018,
    );

    canvas.drawPath(
      view.strip(-3.2, -1, near, far),
      Paint()
        ..shader = ui.Gradient.linear(Offset(0, h * 0.46), Offset(0, h), [
          _tone(const Color(0xFF9A9E91)),
          _tone(const Color(0xFF717A75)),
        ]),
    );
    const waterLevel = -0.046;
    const channelLeft = -0.92, channelRight = 0.92;
    final water = view.strip(channelLeft, channelRight, near, far, waterLevel);
    canvas.drawPath(
      water,
      Paint()
        ..shader = ui.Gradient.linear(Offset(0, h * 0.45), Offset(0, h), [
          Color.lerp(p.water, p.haze, 0.28)!,
          Color.lerp(p.water, p.darkLand, 0.42)!,
        ]),
    );
    _waterMarks(canvas, size, p, rng, water, xMax: 0.84);
    for (final (side, edge) in [(-1.0, channelLeft), (1.0, channelRight)]) {
      final wall = Path()
        ..addPolygon([
          view.at(edge, near),
          view.at(edge, far),
          view.at(edge, far, waterLevel),
          view.at(edge, near, waterLevel),
        ], true);
      final shade = _tone(Color(side > 0 ? 0xFF6B7261 : 0xFF828477));
      canvas.drawPath(wall, Paint()..color = shade);
      canvas.drawPath(
        view.strip(min(side, edge), max(side, edge), near, far),
        Paint()..color = _tone(const Color(0xFF9D9E8A)),
      );
      final joints = Paint()
        ..color = p.darkLand.withValues(alpha: 0.37)
        ..strokeWidth = min(w, h) * 0.0013;
      for (double z = -0.14; z <= 2.5; z += 0.24) {
        canvas.drawLine(view.at(edge, z), view.at(edge, z, waterLevel), joints);
      }
    }

    _irrigationGate(canvas, p, view);
  }

  void _irrigationGate(
    Canvas canvas,
    _SceneryPalette p,
    _ErshuiPerspective view,
  ) {
    final concrete = _tone(const Color(0xFF9E9E8D));
    final shade = _tone(const Color(0xFF646B5D));
    final lit = Color.lerp(concrete, p.haze, 0.30)!;
    final oxide = _tone(const Color(0xFF625F56));
    const front = -0.035, back = 0.075;
    const lintel = 0.31, rim = 0.365;

    void box(
      double left,
      double right,
      double low,
      double high, {
      required double zFront,
      required double zBack,
    }) {
      final frontLeft = view.at(left, zFront, low);
      final frontRight = view.at(right, zFront, low);
      final topLeft = view.at(left, zFront, high);
      final topRight = view.at(right, zFront, high);
      canvas.drawPath(
        Path()..addPolygon([
          frontRight,
          view.at(right, zBack, low),
          view.at(right, zBack, high),
          topRight,
        ], true),
        Paint()..color = shade,
      );
      canvas.drawPath(
        Path()..addPolygon([
          topLeft,
          topRight,
          view.at(right, zBack, high),
          view.at(left, zBack, high),
        ], true),
        Paint()..color = lit,
      );
      canvas.drawPath(
        Path()..addPolygon([frontLeft, frontRight, topRight, topLeft], true),
        Paint()..color = concrete,
      );
    }

    final panel = Path()
      ..addPolygon([
        view.at(-0.90, 0, -0.022),
        view.at(0.90, 0, -0.022),
        view.at(0.90, 0, 0.132),
        view.at(-0.90, 0, 0.132),
      ], true);
    final top = view.at(0, 0, 0.132);
    final bottom = view.at(0, 0, -0.022);
    canvas.drawPath(
      panel,
      Paint()
        ..shader = ui.Gradient.linear(top, bottom, [
          Color.lerp(oxide, concrete, 0.18)!,
          Color.lerp(oxide, p.darkLand, 0.4)!,
        ]),
    );
    final metal = Paint()
      ..color = oxide
      ..style = PaintingStyle.stroke
      ..strokeWidth = max(1.2, min(view.size.width, view.size.height) * 0.005);
    canvas.drawLine(top, view.at(0, 0, 0.498), metal);
    final wheel = Path();
    for (int i = 0; i <= 36; i++) {
      final angle = i * 2 * pi / 36;
      final point = view.at(cos(angle) * 0.43, sin(angle) * 0.105, 0.462);
      if (i == 0) {
        wheel.moveTo(point.dx, point.dy);
      } else {
        wheel.lineTo(point.dx, point.dy);
      }
    }
    canvas.drawPath(wheel..close(), metal);
    canvas.drawLine(view.at(-0.4, 0, 0.462), view.at(0.4, 0, 0.462), metal);

    box(0.84, 1.14, -0.04, lintel, zFront: front, zBack: back);
    box(-1.15, -0.83, -0.04, lintel, zFront: front, zBack: back);
    box(-1.18, 1.16, lintel, rim, zFront: front - 0.009, zBack: back + 0.01);
  }

  void _canalCanopy(Canvas canvas, Size size, _SceneryPalette p, Random rng) {
    final w = size.width, h = size.height;
    final branches = Path()
      ..moveTo(-w * 0.013, h * 0.28)
      ..quadraticBezierTo(w * 0.04, h * 0.13, w * 0.19, h * 0.065)
      ..moveTo(w * 0.02, h * 0.20)
      ..quadraticBezierTo(w * 0.12, h * 0.17, w * 0.23, h * 0.14);
    final pen = Paint()
      ..color = _tone(const Color(0xFF626B56))
      ..strokeWidth = min(w, h) * 0.012
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawPath(branches, pen);

    final shade = Path(), light = Path();
    final unit = min(w, h);
    for (int i = 0; i < 82; i++) {
      final x = w * (rng.nextDouble() * 0.28 - 0.035);
      final y = h * (0.018 + rng.nextDouble() * 0.137 + x / w * 0.19);
      final radius = unit * (0.009 + rng.nextDouble() * 0.018);
      final center = Offset(x, y);
      final tip = center.translate(radius * 1.2, radius * 0.42);
      final base = center.translate(-radius, -radius * 0.45);
      final layer = i.isEven ? shade : light;
      layer
        ..moveTo(base.dx, base.dy)
        ..quadraticBezierTo(x + radius * 0.35, y - radius, tip.dx, tip.dy)
        ..quadraticBezierTo(
          x - radius * 0.18,
          y + radius * 0.70,
          base.dx,
          base.dy,
        )
        ..close();
    }
    canvas.drawPath(shade, Paint()..color = p.tree);
    canvas.drawPath(
      light,
      Paint()..color = Color.lerp(p.tree, p.accent, 0.24)!,
    );
  }

  void _nearPineapples(
    Canvas canvas,
    Size size,
    _SceneryPalette p,
    Random rng,
    double scale,
  ) {
    final w = size.width, h = size.height;
    const horizon = 0.55;
    double edge(double t) => w * (0.74 - 0.22 * t + 0.04 * sin(t * pi));
    double yAt(double t) => h * (horizon + (1 - horizon) * t);
    final road = Path();
    const samples = 22;
    for (int i = 0; i <= samples; i++) {
      final t = i / samples;
      if (i == 0) {
        road.moveTo(edge(t), yAt(t));
      } else {
        road.lineTo(edge(t), yAt(t));
      }
    }
    for (int i = samples; i >= 0; i--) {
      final t = i / samples;
      road.lineTo(edge(t) + w * (0.05 + 0.43 * t), yAt(t));
    }
    road.close();

    final ground = Rect.fromLTRB(0, h * horizon, w, h);
    canvas.drawRect(
      ground,
      Paint()
        ..shader = ui.Gradient.linear(ground.topCenter, ground.bottomCenter, [
          _tone(const Color(0xFF98806A)),
          _tone(const Color(0xFF815841)),
        ]),
    );
    canvas.drawPath(
      road,
      Paint()
        ..shader = ui.Gradient.linear(ground.topCenter, ground.bottomCenter, [
          _tone(const Color(0xFF9E9B8B)),
          _tone(const Color(0xFF777B74)),
        ]),
    );
    canvas.save();
    canvas.clipPath(road);
    for (final (depth, across, width) in [
      (0.29, 0.075, 0.026),
      (0.53, 0.19, 0.066),
      (0.80, 0.16, 0.118),
      (0.93, 0.32, 0.077),
    ]) {
      final center = Offset(edge(depth) + w * across, yAt(depth));
      canvas.drawOval(
        Rect.fromCenter(
          center: center,
          width: w * width,
          height: h * (0.006 + depth * 0.014),
        ),
        Paint()..color = _tone(const Color(0xFF97AAA9)).withValues(alpha: 0.52),
      );
    }
    canvas.restore();

    final verge = Path()..moveTo(edge(0), yAt(0));
    for (int i = 1; i <= samples; i++) {
      final depth = i / samples;
      verge.lineTo(edge(depth), yAt(depth));
    }
    canvas.drawPath(
      verge,
      Paint()
        ..color = p.tree.withValues(alpha: 0.64)
        ..style = PaintingStyle.stroke
        ..strokeWidth = max(1.5, scale * 2.3),
    );

    _farmShed(canvas, p, Offset(w * 0.94, h * 0.64), scale * 1.5);

    const rows = 10;
    for (int row = 0; row < rows; row++) {
      final d = pow((row + 0.4) / (rows - 0.55), 1.62).toDouble();
      final s = scale * (1.05 + 7.8 * d);
      final offset = (row.isEven ? 0.4 : 0.8) * 12 * s;
      final plants = _PineapplePlants();
      final furrow = Path()
        ..moveTo(-0.03 * w, yAt(d))
        ..quadraticBezierTo(
          edge(d) * 0.51,
          yAt(d) - h * 0.025 * d,
          edge(d) - s * 4,
          yAt(d) - h * 0.018,
        );
      canvas.drawPath(
        furrow,
        Paint()
          ..color = _tone(const Color(0xFF634B3B)).withValues(alpha: 0.56)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8 * s,
      );
      for (double x = offset - 12 * s; x < edge(d) - s * 5; x += 12 * s) {
        final jitter = rng.nextDouble() * s * 1.2;
        plants.add(
          x + jitter,
          yAt(d) - h * 0.018 * (x / edge(d)) + jitter * 0.4,
          s,
          rng,
          canFruit: row >= 4,
          fruitChance: row >= 7 ? 0.62 : 0.34,
        );
      }
      plants.paint(canvas, _tone);
    }
  }

  void _farmShed(Canvas canvas, _SceneryPalette p, Offset base, double scale) {
    canvas.save();
    canvas.translate(base.dx, base.dy);
    canvas.scale(scale);
    final shadow = _tone(const Color(0xFF68675A));
    final siding = _tone(const Color(0xFFA3A08C));
    canvas.drawOval(
      const Rect.fromLTWH(-38, -4, 82, 10),
      Paint()..color = p.darkLand.withValues(alpha: 0.48),
    );
    canvas.drawRect(
      const Rect.fromLTWH(-33, -35, 72, 35),
      Paint()..color = siding,
    );
    final seam = Paint()
      ..color = shadow.withValues(alpha: 0.42)
      ..strokeWidth = 0.8;
    for (double x = -29; x < 38; x += 4) {
      canvas.drawLine(Offset(x, -34), Offset(x, 0), seam);
    }
    canvas.drawRect(
      const Rect.fromLTWH(-22, -25, 21, 25),
      Paint()..color = shadow,
    );
    canvas.drawRect(
      const Rect.fromLTWH(8, -23, 15, 11),
      Paint()..color = _tone(const Color(0xFF686F63)),
    );
    final roof = Path()
      ..addPolygon(const [
        Offset(-39, -34),
        Offset(-32, -46),
        Offset(30, -50),
        Offset(44, -38),
      ], true);
    canvas.drawPath(roof, Paint()..color = _tone(const Color(0xFF6C786F)));
    canvas.drawLine(
      const Offset(-39, -34),
      const Offset(44, -38),
      seam..strokeWidth = 2,
    );
    canvas.restore();
  }

  void _footpath(
    Canvas canvas,
    Size size,
    _SceneryPalette p,
    Offset far,
    Rect near, {
    bool timber = false,
    bool railing = false,
    bool rightRailingOnly = false,
    double bend = -0.043,
  }) {
    final nearLeft = near.bottomLeft, nearRight = near.bottomRight;
    final mouth = near.width * 0.12;
    final farLeft = far.translate(-mouth, 0),
        farRight = far.translate(mouth, 0);
    Offset edge(Offset distant, Offset close, double t) {
      final pos = Offset.lerp(distant, close, t)!;
      return pos.translate(sin(pi * t) * size.width * bend, 0);
    }

    final path = Path();
    const steps = 20;
    for (int i = 0; i <= steps; i++) {
      final v = edge(farLeft, nearLeft, i / steps);
      if (i == 0) {
        path.moveTo(v.dx, v.dy);
      } else {
        path.lineTo(v.dx, v.dy);
      }
    }
    for (int i = steps; i >= 0; i--) {
      final v = edge(farRight, nearRight, i / steps);
      path.lineTo(v.dx, v.dy);
    }
    path.close();
    final surface = _tone(Color(timber ? 0xFF9B8670 : 0xFFA8A393));
    canvas.drawPath(
      path,
      Paint()..color = Color.lerp(surface, p.darkLand, 0.16)!,
    );
    final seam = Paint()
      ..color = Color.lerp(surface, p.darkLand, 0.54)!
      ..strokeWidth = 1.0;
    for (int i = 1; i < (timber ? 16 : 8); i++) {
      final t = pow(i / (timber ? 16 : 8), 1.5).toDouble();
      canvas.drawLine(
        edge(farLeft, nearLeft, t),
        edge(farRight, nearRight, t),
        seam,
      );
    }
    if (railing) {
      final wood = Color.lerp(surface, p.darkLand, 0.46)!;
      final rail = Paint()
        ..color = wood
        ..strokeCap = StrokeCap.round;
      final face = Paint()..color = Color.lerp(wood, p.darkLand, 0.28)!;
      final unit = min(size.width, size.height);
      for (final (farEdge, nearEdge) in [
        if (!rightRailingOnly) (farLeft, nearLeft),
        (farRight, nearRight),
      ]) {
        Offset topAt(double t) => edge(
          farEdge,
          nearEdge,
          t,
        ).translate(0, -unit * (0.023 + t * 0.092));
        for (int i = 0; i < 20; i++) {
          final t = i / 20;
          rail.strokeWidth = max(1.0, unit * (0.003 + 0.011 * t));
          canvas.drawLine(topAt(t), topAt((i + 1) / 20), rail);
        }
        for (int i = 0; i <= 9; i++) {
          final t = pow(i / 9, 1.47).toDouble();
          final base = edge(farEdge, nearEdge, t);
          final top = topAt(t);
          final halfWidth = max(0.65, unit * (0.0015 + 0.0095 * t));
          canvas.drawRect(
            Rect.fromLTRB(
              top.dx - halfWidth,
              top.dy - halfWidth,
              top.dx + halfWidth,
              base.dy,
            ),
            Paint()..color = wood,
          );
          canvas.drawRect(
            Rect.fromLTRB(
              top.dx + halfWidth * 0.35,
              top.dy - halfWidth,
              top.dx + halfWidth,
              base.dy,
            ),
            face,
          );
        }
      }
    }
  }

  void _maokongTeaWalk(
    Canvas canvas,
    Size size,
    _SceneryPalette p,
    Random rng,
  ) {
    final w = size.width, h = size.height;
    final ground = Path()
      ..moveTo(0, h * 0.62)
      ..quadraticBezierTo(w * 0.31, h * 0.56, w * 0.73, h * 0.61)
      ..quadraticBezierTo(w * 0.91, h * 0.60, w, h * 0.57)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      ground,
      Paint()
        ..shader = ui.Gradient.linear(Offset(0, h * 0.61), Offset(0, h), [
          Color.lerp(p.land, p.darkLand, 0.24)!,
          p.darkLand,
        ]),
    );

    for (int row = 0; row < 6; row++) {
      final depth = row / 5;
      final height = h * (0.047 + depth * 0.119);
      final top = h * (0.62 + 0.29 * depth * depth);
      final right = w * (0.79 - 0.20 * depth);
      if (row >= 4) {
        // A brown lip and exposed stems break up the clipped hedge face.
        final edge = Path()
          ..moveTo(0, top + height * 0.89)
          ..quadraticBezierTo(
            right * 0.47,
            top + height * 0.56,
            right - height * 0.16,
            top - height * 0.08,
          );
        canvas.drawPath(
          edge,
          Paint()
            ..color = _tone(const Color(0xFF776D55))
            ..style = PaintingStyle.stroke
            ..strokeWidth = height * 0.17,
        );
        final stems = Path();
        final step = min(w, h) * 0.027;
        for (double x = step * 0.2; x < right - height * 0.13; x += step) {
          final t = x / right;
          final foot = top + height * (0.89 - 0.63 * t - 0.34 * t * t);
          final crown = foot - height * (0.28 + rng.nextDouble() * 0.14);
          stems
            ..moveTo(x, foot)
            ..quadraticBezierTo(
              x - step * 0.13,
              foot - height * 0.17,
              x - step * 0.37,
              crown,
            )
            ..moveTo(x - step * 0.07, foot - height * 0.09)
            ..lineTo(x + step * 0.22, crown + height * 0.06);
        }
        canvas.drawPath(
          stems,
          Paint()
            ..color = _tone(const Color(0xFF5B5743))
            ..style = PaintingStyle.stroke
            ..strokeCap = StrokeCap.round
            ..strokeWidth = max(1.0, step * 0.1),
        );
      }
      final hedge = Path()
        ..moveTo(0, top)
        ..quadraticBezierTo(
          right * 0.44,
          top - height * 0.7,
          right,
          top - height * 0.65,
        )
        ..quadraticBezierTo(
          right + height * 0.12,
          top - height * 0.46,
          right - height * 0.18,
          top - height * 0.26,
        )
        ..quadraticBezierTo(
          right * 0.47,
          top + height * 0.36,
          0,
          top + height * 0.75,
        )
        ..close();
      canvas.drawPath(
        hedge,
        Paint()
          ..shader = ui.Gradient.linear(
            Offset(0, top - height * 0.5),
            Offset(0, top + height * 0.66),
            [
              Color.lerp(p.tree, p.accent, 0.32)!,
              p.tree,
              Color.lerp(p.tree, p.darkLand, 0.58)!,
            ],
            [0, 0.48, 1],
          ),
      );
      final leaves = Path();
      for (int i = 0; i < 105; i++) {
        final x = rng.nextDouble() * right;
        final y = top + height * (rng.nextDouble() * 1.33 - 0.64);
        final center = Offset(x, y);
        if (!hedge.contains(center)) continue;
        final radius = min(w, h) * (0.0016 + depth * 0.0037);
        leaves.addOval(
          Rect.fromCenter(
            center: center,
            width: radius * (1.4 + rng.nextDouble()),
            height: radius,
          ),
        );
      }
      canvas.drawPath(
        leaves,
        Paint()
          ..color = Color.lerp(p.tree, p.accent, 0.47)!.withValues(alpha: 0.60),
      );
    }

    _footpath(
      canvas,
      size,
      p,
      Offset(w * 1.075, h * 0.58),
      Rect.fromLTRB(w * 0.54, h, w * 1.01, h),
      timber: true,
      railing: true,
      rightRailingOnly: true,
      bend: -0.13,
    );

    final trunk = Path()
      ..moveTo(w * 0.986, h * 0.81)
      ..cubicTo(w * 0.993, h * 0.51, w * 0.973, h * 0.26, w * 0.947, h * 0.12)
      ..lineTo(w * 0.978, h * 0.094)
      ..cubicTo(w * 1.005, h * 0.29, w * 1.025, h * 0.53, w * 1.018, h * 0.82)
      ..close();
    canvas.drawPath(trunk, Paint()..color = _tone(const Color(0xFF626455)));
    canvas.save();
    canvas.translate(w, 0);
    canvas.scale(-1, 1);
    _canalCanopy(canvas, size, p, rng);
    canvas.restore();
  }

  void _songbolingTeaLane(
    Canvas canvas,
    Size size,
    _SceneryPalette p,
    Random rng,
    double scale,
  ) {
    final w = size.width, h = size.height;
    const start = 0.60;
    double yAt(double depth) => h * (start + 0.40 * depth);
    double center(double depth) =>
        w * (0.56 + 0.15 * depth - 0.072 * sin(pi * depth));
    double half(double depth) => w * (0.017 + 0.207 * depth);
    Offset edge(double depth, double side) =>
        Offset(center(depth) + half(depth) * side, yAt(depth));
    Path laneBand(double from, double to) {
      final boundary = <Offset>[
        for (int i = 0; i <= 24; i++) edge(i / 24, from),
        for (int i = 24; i >= 0; i--) edge(i / 24, to),
      ];
      return Path()..addPolygon(boundary, true);
    }

    final earth = Path()
      ..moveTo(0, h * 0.68)
      ..quadraticBezierTo(w * 0.26, h * 0.64, w * 0.55, h * start)
      ..quadraticBezierTo(w * 0.82, h * 0.59, w, h * 0.67)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      earth,
      Paint()..color = Color.lerp(p.land, p.darkLand, 0.37)!,
    );
    canvas.drawPath(
      laneBand(-1.13, 1.19),
      Paint()..color = _tone(const Color(0xFF6C6F60)),
    );
    final lane = laneBand(-1, 1);
    canvas.drawPath(
      lane,
      Paint()
        ..shader = ui.Gradient.linear(Offset(0, h * start), Offset(0, h), [
          _tone(const Color(0xFFACA99B)),
          _tone(const Color(0xFF8C9087)),
        ]),
    );
    canvas.save();
    canvas.clipPath(lane);
    final joints = Paint()
      ..color = _tone(const Color(0xFF757B70)).withValues(alpha: 0.68)
      ..strokeWidth = max(0.8, scale);
    for (final depth in [0.18, 0.34, 0.56, 0.79]) {
      canvas.drawLine(edge(depth, -1), edge(depth + 0.024, 1), joints);
      final pos = edge(depth + 0.08, -0.15);
      canvas.drawOval(
        Rect.fromCenter(
          center: pos,
          width: w * (0.016 + 0.11 * depth),
          height: h * (0.004 + 0.011 * depth),
        ),
        Paint()..color = p.haze.withValues(alpha: 0.22),
      );
    }
    canvas.restore();

    for (int row = 0; row < 8; row++) {
      final depth = 0.09 + 0.93 * pow(row / 7, 1.34).toDouble();
      final rowHeight = h * (0.022 + 0.081 * depth);
      for (final side in [-1.0, 1.0]) {
        if (side > 0 && depth > 0.30 && depth < 0.59) continue;
        final tip = edge(depth, side * 1.18);
        final outside = side < 0 ? -w * 0.06 : w * 1.05;
        final hedge = Path()
          ..moveTo(outside, tip.dy + rowHeight * 0.66)
          ..quadraticBezierTo(
            (outside + tip.dx) / 2,
            tip.dy - rowHeight * 0.34,
            tip.dx,
            tip.dy - rowHeight * 0.45,
          )
          ..quadraticBezierTo(
            tip.dx - side * rowHeight * 0.08,
            tip.dy - rowHeight * 0.06,
            tip.dx + side * rowHeight * 0.18,
            tip.dy + rowHeight * 0.23,
          )
          ..quadraticBezierTo(
            (outside + tip.dx) / 2,
            tip.dy + rowHeight * 0.54,
            outside,
            tip.dy + rowHeight * 1.23,
          )
          ..close();
        canvas.drawPath(
          hedge,
          Paint()
            ..shader = ui.Gradient.linear(
              Offset(0, tip.dy - rowHeight * 0.42),
              Offset(0, tip.dy + rowHeight),
              [Color.lerp(p.tree, p.accent, 0.44)!, p.tree, p.darkLand],
              [0, 0.53, 1],
            ),
        );
        final leaves = Path();
        for (int i = 0; i < 86; i++) {
          final x = tip.dx + (outside - tip.dx) * rng.nextDouble();
          final y = tip.dy + rowHeight * (rng.nextDouble() * 1.45 - 0.45);
          if (!hedge.contains(Offset(x, y))) continue;
          final r = scale * (0.62 + 1.8 * depth * rng.nextDouble());
          leaves.addOval(
            Rect.fromCenter(center: Offset(x, y), width: r * 2.1, height: r),
          );
        }
        canvas.drawPath(
          leaves,
          Paint()..color = p.accent.withValues(alpha: isNight ? 0.2 : 0.49),
        );
      }
    }
    final bendHedge = Path()
      ..moveTo(w * 0.41, h * 0.609)
      ..quadraticBezierTo(w * 0.44, h * 0.581, w * 0.52, h * 0.585)
      ..quadraticBezierTo(w * 0.58, h * 0.577, w * 0.58, h * 0.603)
      ..quadraticBezierTo(w * 0.55, h * 0.616, w * 0.47, h * 0.625)
      ..close();
    canvas.drawPath(
      bendHedge,
      Paint()..color = Color.lerp(p.tree, p.land, 0.17)!,
    );
    _songbolingShed(canvas, p, Offset(w * 0.83, h * 0.72), scale * 1.29);
  }

  void _songbolingShed(
    Canvas canvas,
    _SceneryPalette p,
    Offset base,
    double scale,
  ) {
    canvas.save();
    canvas.translate(base.dx, base.dy);
    canvas.scale(scale);
    final stone = Paint()..color = _tone(const Color(0xFF727467));
    canvas.drawPath(
      Path()..addPolygon(const [
        Offset(-35, -3),
        Offset(35, -3),
        Offset(52, -13),
        Offset(52, -4),
        Offset(34, 7),
        Offset(-35, 7),
      ], true),
      stone,
    );
    const front = Rect.fromLTRB(-31, -41, 33, -3);
    canvas.drawRect(front, Paint()..color = p.brick);
    canvas.drawPath(
      Path()..addPolygon(const [
        Offset(33, -41),
        Offset(49, -48),
        Offset(49, -12),
        Offset(33, -3),
      ], true),
      Paint()..color = Color.lerp(p.brick, p.darkLand, 0.37)!,
    );
    final mortar = Paint()
      ..color = Color.lerp(p.brick, p.haze, 0.32)!.withValues(alpha: 0.77)
      ..strokeWidth = 0.65;
    for (double y = -37; y < -3; y += 4) {
      canvas.drawLine(Offset(-31, y), Offset(33, y), mortar);
      for (double x = -28 + (y.round().abs() % 8); x < 33; x += 9) {
        canvas.drawLine(Offset(x, y), Offset(x, y + 4), mortar);
      }
    }
    canvas.drawRect(
      const Rect.fromLTRB(2, -31, 18, -3),
      Paint()..color = _tone(const Color(0xFF757769)),
    );
    canvas.drawRect(
      const Rect.fromLTRB(-23, -30, -10, -21),
      Paint()..color = _tone(const Color(0xFF59645D)),
    );
    canvas.drawPath(
      Path()..addPolygon(const [
        Offset(-37, -41),
        Offset(-14, -57),
        Offset(39, -53),
        Offset(56, -47),
        Offset(36, -40),
      ], true),
      Paint()..color = p.roof,
    );
    canvas.drawLine(
      const Offset(-37, -41),
      const Offset(36, -40),
      Paint()
        ..color = p.infrastructure
        ..strokeWidth = 1.7,
    );
    canvas.restore();
  }

  void _drawSceneryTouch(
    Canvas canvas,
    Size size,
    _SceneryPalette p,
    Offset point,
    double progress,
  ) {
    final u = min(size.width, size.height);
    if (point.dy < size.height * 0.47) return;

    final fade = (1 - progress) * min(1.0, progress * 14);
    final paint = Paint()..strokeCap = StrokeCap.round;
    final ink = Path();
    final fill = Path();

    switch (variant) {
      case LandscapeVariant.centralPlains:
        // Eight Bao Canal: water runs down the channel in parallel wakes.
        canvas.save();
        canvas.clipPath(
          _ErshuiPerspective(size).strip(-0.92, 0.92, -0.27, 3.6, -0.046),
        );
        for (int i = 0; i < 4; i++) {
          final start = point.translate(
            u * (-0.13 * progress + i * 0.011),
            u * (0.17 * progress - i * 0.014),
          );
          ink
            ..moveTo(start.dx, start.dy)
            ..relativeQuadraticBezierTo(u * 0.008, u * 0.022, -u * 0.016, u * 0.052);
        }
        canvas.drawPath(
          ink,
          paint
            ..color = p.light.withValues(alpha: fade)
            ..style = PaintingStyle.stroke
            ..strokeWidth = u * 0.005,
        );
        canvas.restore();
        return;
      case LandscapeVariant.southPlains:
        // Dashu: spiky pineapple leaves flex and spring back.
        final bend = sin(progress * pi * 3) * (1 - progress);
        for (int i = -3; i <= 3; i++) {
          final tip = point.translate(u * (i * 0.021 + 0.048 * bend), -u * 0.10);
          fill
            ..moveTo(point.dx - u * 0.008, point.dy)
            ..quadraticBezierTo(point.dx + u * 0.016, point.dy - u * 0.065, tip.dx, tip.dy)
            ..quadraticBezierTo(point.dx + u * 0.041, point.dy - u * 0.032, point.dx, point.dy)
            ..close();
        }
      case LandscapeVariant.northHills:
        // Maokong: alternating wet footprints appear along the boardwalk.
        for (int i = 0; i < 3; i++) {
          final step = (progress * 3.8 - i).clamp(0.0, 1.0);
          if (step == 0) continue;
          final foot = point.translate(u * (0.015 * (i.isEven ? 1 : -1) - 0.019 * i), -u * 0.032 * i);
          final alpha = fade * step * 0.64;
          paint.color = p.darkLand.withValues(alpha: alpha);
          canvas.drawOval(Rect.fromCenter(center: foot, width: u * 0.018, height: u * 0.032), paint);
          canvas.drawOval(Rect.fromCenter(center: foot.translate(0, u * 0.017), width: u * 0.012, height: u * 0.011), paint);
        }
        return;
      case LandscapeVariant.northTerraces:
        // Shimen: three short falls spill between stone steps.
        for (int i = 0; i < 3; i++) {
          final fall = (progress * 2.8 - i * 0.53).clamp(0.0, 1.0);
          if (fall == 0) continue;
          final start = point.translate(u * 0.031 * i, u * 0.028 * i);
          ink
            ..moveTo(start.dx, start.dy)
            ..relativeQuadraticBezierTo(u * 0.015, 0, u * 0.024, u * 0.038 * fall);
        }
      case LandscapeVariant.centralHills:
        // Songboling: a few loose tea leaves tumble across the lane.
        for (int i = 0; i < 5; i++) {
          final center = point.translate(
            u * (progress * 0.23 - i * 0.027),
            u * (-progress * 0.11 + 0.023 * sin(progress * pi * 4 + i)),
          );
          final r = u * 0.008;
          fill
            ..moveTo(center.dx - r, center.dy + r * 0.4)
            ..relativeQuadraticBezierTo(r * 0.6, -r * 1.6, r * 2, -r * 0.7)
            ..relativeQuadraticBezierTo(-r * 0.8, r * 1.4, -r * 2, r * 0.7)
            ..close();
        }
      case LandscapeVariant.centralValley:
        // Dajia River: a single stone skips downstream and sinks.
        final hop = (progress * 3) % 1;
        final center = point.translate(u * progress * 0.29, u * (0.05 * progress - 0.04 * sin(hop * pi)));
        paint.color = p.darkLand.withValues(alpha: fade);
        canvas.drawOval(Rect.fromCenter(center: center, width: u * 0.025, height: u * 0.013), paint);
        for (int i = 0; i < 3; i++) {
          final impact = progress - i / 3;
          if (impact < 0 || impact > 0.34) continue;
          final p = point.translate(u * i * 0.097, u * i * 0.017);
          ink
            ..moveTo(p.dx - u * impact * 0.09, p.dy)
            ..relativeQuadraticBezierTo(u * impact * 0.09, u * 0.011, u * impact * 0.18, 0);
        }
      case LandscapeVariant.eastRiftValley:
        // Chishang: a dragonfly hovers in a figure eight above the paddies.
        final angle = progress * pi * 3;
        final insect = point.translate(
          u * 0.095 * sin(angle),
          -u * (0.056 + 0.031 * sin(angle * 2)),
        );
        final span = u * (0.025 + 0.008 * cos(progress * pi * 26));
        for (final side in [-1, 1]) {
          ink
            ..moveTo(insect.dx, insect.dy)
            ..relativeQuadraticBezierTo(side * span, -u * 0.022, side * span, -u * 0.010)
            ..quadraticBezierTo(insect.dx + side * span * 0.6, insect.dy + u * 0.006, insect.dx, insect.dy)
            ..relativeQuadraticBezierTo(side * span, u * 0.014, side * span * 0.82, u * 0.005)
            ..quadraticBezierTo(insect.dx + side * span * 0.55, insect.dy - u * 0.006, insect.dx, insect.dy);
        }
        fill.addOval(Rect.fromCenter(center: insect, width: u * 0.008, height: u * 0.038));
      case LandscapeVariant.eastFoothills:
        // Sixty Stone Mountain: golden daylily petals lift and scatter.
        for (int i = 0; i < 6; i++) {
          final angle = i * pi / 3 + progress * 2.1;
          final radius = u * (0.015 + progress * 0.10);
          final petal = point.translate(cos(angle) * radius, sin(angle) * radius - u * progress * 0.08);
          canvas.save();
          canvas.translate(petal.dx, petal.dy);
          canvas.rotate(angle);
          canvas.drawOval(
            Rect.fromCenter(center: Offset.zero, width: u * 0.031, height: u * 0.011),
            paint..color = _tone(const Color(0xFFF5A044)).withValues(alpha: fade),
          );
          canvas.restore();
        }
        return;
      case LandscapeVariant.northEstuary:
        // Tamsui mangroves: a small crab scuttles across the exposed mud.
        final crab = point.translate(u * (0.18 * progress + 0.012 * sin(progress * pi * 12)), 0);
        fill.addOval(Rect.fromCenter(center: crab, width: u * 0.039, height: u * 0.023));
        for (final side in [-1, 1]) {
          for (int i = 0; i < 3; i++) {
            final y = crab.dy + u * (i - 1) * 0.007;
            ink
              ..moveTo(crab.dx + side * u * 0.012, y)
              ..relativeLineTo(side * u * 0.014, -u * 0.006)
              ..relativeLineTo(side * u * 0.009, u * (0.01 + 0.005 * sin(progress * pi * 18 + i)));
          }
        }
        paint.color = _tone(const Color(0xFFA96A49)).withValues(alpha: fade);
        canvas.drawPath(fill, paint);
        canvas.drawPath(ink, paint..style = PaintingStyle.stroke..strokeWidth = u * 0.003);
        return;
      case LandscapeVariant.southCoast:
        // Hengchun reef: a cluster of air bubbles escapes a tide pool.
        for (int i = 0; i < 6; i++) {
          final rise = (progress * 1.7 - i * 0.10).clamp(0.0, 1.0);
          if (rise == 0 || rise == 1) continue;
          final bubble = point.translate(u * 0.03 * sin(i * 2.4 + rise), -u * 0.12 * rise);
          final radius = u * (0.004 + 0.008 * rise);
          ink.addOval(Rect.fromCircle(center: bubble, radius: radius));
        }
      case LandscapeVariant.eastCoast:
        // Qingshui shingle: swash streams around pebbles, then drains seaward.
        final runup = sin(progress * pi);
        for (int i = 0; i < 9; i++) {
          final x = point.dx + u * (i - 4) * 0.022;
          final y = point.dy + u * ((i - 4) * 0.012 - 0.034 * runup);
          final length = u * (0.012 + 0.031 * runup) * (i.isEven ? 1 : 0.66);
          ink
            ..moveTo(x, y)
            ..relativeQuadraticBezierTo(length * 0.28, -u * 0.021 * runup, length, -u * 0.007);
          fill.addOval(Rect.fromCenter(
            center: Offset(x + u * 0.007, y + u * 0.003),
            width: u * 0.021 * runup,
            height: u * 0.010 * runup,
          ));
        }
    }

    final fillColor = switch (variant) {
      LandscapeVariant.southPlains => p.accent,
      LandscapeVariant.centralHills => p.tree,
      LandscapeVariant.eastCoast => p.water,
      _ => p.light,
    };
    canvas.drawPath(fill, paint..color = fillColor.withValues(alpha: fade));
    canvas.drawPath(
      ink,
      paint
        ..color = p.light.withValues(alpha: fade)
        ..style = PaintingStyle.stroke
        ..strokeWidth = max(1.25, u * 0.0035),
    );
  }

  void _terraceWall(
    Canvas canvas,
    Size size,
    _SceneryPalette p,
    Random rng,
    double scale,
  ) {
    final w = size.width, h = size.height;
    final paint = Paint();
    // Normalized points measured against the 4:3 composition reference.
    Offset trace(Offset start, Offset middle, Offset end, double t) {
      final control = middle * 2 - (start + end) / 2;
      final v = 1 - t;
      final point = start * (v * v) + control * (2 * t * v) + end * (t * t);
      return Offset(w * point.dx, h * point.dy);
    }

    // Trace the annotated right edge in image coordinates, then derive the lane width.
    const laneStart = Offset(0.402, 0.555);
    const laneBend = Offset(0.452, 0.617);
    const laneEnd = Offset(0.665, 1.015);
    double bendX(double start, double controlA, double controlB, double end, double t) {
      final v = 1 - t;
      return start * v * v * v +
          3 * controlA * t * v * v +
          3 * controlB * t * t * v +
          end * t * t * t;
    }

    double pathEdge(double y) {
      if (y <= laneBend.dy) {
        final t = ((y - laneStart.dy) / (laneBend.dy - laneStart.dy)).clamp(0.0, 1.0);
        return bendX(laneStart.dx, 0.419, 0.435, laneBend.dx, t);
      }
      final t = ((y - laneBend.dy) / (laneEnd.dy - laneBend.dy)).clamp(0.0, 1.0);
      return bendX(laneBend.dx, 0.544, 0.629, laneEnd.dx, t);
    }

    final grade = Path()
      ..moveTo(0, h * 0.46)
      ..quadraticBezierTo(w * 0.40, h * 0.41, w, h * 0.55)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    final vegetation = Random(seed + 561);
    final wetTurf = Color.lerp(p.darkLand, p.land, 0.47)!;
    canvas.drawPath(
      grade,
      paint..shader = ui.Gradient.linear(
        Offset(0, h * 0.44), Offset(0, h),
        [Color.lerp(wetTurf, p.haze, 0.17)!, wetTurf],
      ),
    );
    paint.shader = null;
    canvas.save();
    canvas.clipPath(grade);
    for (int i = 0; i < 460; i++) {
      final y = 0.45 + vegetation.nextDouble() * 0.55;
      final x = vegetation.nextDouble() * pathEdge(y);
      final depth = ((y - 0.45) / 0.55);
      final size = scale * (1.1 + 5.8 * depth * depth) *
          (0.52 + vegetation.nextDouble() * 0.75);
      final root = Offset(w * x, h * y);
      final leaf = Path()
        ..moveTo(root.dx - size * 0.55, root.dy - size * 0.50)
        ..quadraticBezierTo(root.dx, root.dy - size * 0.27, root.dx, root.dy)
        ..relativeQuadraticBezierTo(size * 0.22, -size * 0.60, size * 0.49, -size * 0.88);
      canvas.drawPath(
        leaf,
        paint
          ..style = PaintingStyle.stroke
          ..strokeWidth = max(0.45, scale * (0.52 + depth * 0.35))
          ..color = Color.lerp(
            wetTurf, i.isEven ? p.accent : p.darkLand, 0.15 + depth * 0.40,
          )!,
      );
    }
    canvas.restore();
    paint.style = PaintingStyle.fill;

    final upperSlope = Path()
      ..moveTo(0, h * 0.31)
      ..quadraticBezierTo(w * 0.14, h * 0.278, w * 0.30, h * 0.315)
      ..cubicTo(w * 0.42, h * 0.357, w * 0.64, h * 0.427, w * 0.79, h * 0.527)
      ..quadraticBezierTo(w * 0.30, h * 0.544, 0, h * 0.506)
      ..close();
    canvas.drawPath(
      upperSlope,
      paint..shader = ui.Gradient.linear(
        Offset(0, h * 0.32), Offset(w * 0.36, h * 0.52),
        [Color.lerp(wetTurf, p.nearMountain, 0.45)!, wetTurf],
      ),
    );
    paint.shader = null;

    Offset laneEdge(double t, {required bool left}) {
      final y = laneStart.dy + (laneEnd.dy - laneStart.dy) * t;
      final width = left ? 0.382 * pow(t, 1.28) : 0.0;
      return Offset(w * (pathEdge(y) - width), h * y);
    }

    final lane = Path()
      ..addPolygon([
        for (int i = 0; i <= 60; i++) laneEdge(i / 60, left: false),
        for (int i = 60; i > 0; i--) laneEdge(i / 60, left: true),
      ], true);
    // Upper plots continue around the hillside behind the lane's vanishing point.
    const upperEdges = [
      (Offset(0.23, 0.307), Offset(0.34, 0.336), Offset(0.47, 0.375)),
      (Offset(0.25, 0.333), Offset(0.38, 0.367), Offset(0.53, 0.401)),
      (Offset(0.31, 0.378), Offset(0.45, 0.397), Offset(0.61, 0.436)),
      (Offset(0.35, 0.437), Offset(0.50, 0.450), Offset(0.71, 0.479)),
      (Offset(0.42, 0.473), Offset(0.58, 0.495), Offset(0.77, 0.496)),
    ];
    for (int tier = 0; tier < upperEdges.length; tier++) {
      final depth = tier / (upperEdges.length - 1);
      final (left, middle, right) = upperEdges[tier];
      Offset upperEdge(double t) => trace(left, middle, right, t);
      final lip = [
        for (int i = 0; i <= 30; i++) upperEdge(i / 30),
      ];
      final faceHeight = h * (0.008 + 0.008 * depth);
      final deck = Path()
        ..addPolygon([
          for (int i = 0; i < lip.length; i++)
            lip[i].translate(w * 0.012, -h * (0.010 + depth * 0.009)),
          ...lip.reversed,
        ], true);
      final wall = Path()
        ..addPolygon([
          ...lip,
          for (final point in lip.reversed) point.translate(0, faceHeight),
        ], true);
      canvas.drawPath(
        wall,
        paint..color = Color.lerp(wetTurf, p.darkLand, 0.37 + depth * 0.25)!,
      );
      canvas.drawPath(
        deck,
        paint..color = Color.lerp(p.land, p.accent, 0.25 + 0.22 * depth)!,
      );
      for (int i = 1; i < lip.length - 1; i++) {
        final point = lip[i].translate(0, faceHeight * 0.52);
        canvas.drawPath(
          _stone(point, w * (0.003 + depth * 0.005), faceHeight * 0.36, rng,
              angular: true),
          paint..color = Color.lerp(p.darkLand, p.haze, 0.29 + rng.nextDouble() * 0.17)!,
        );
      }
    }

    // The visible toe and wet apron have separate contours from the wall crown.
    Offset curvedToe(double t) => trace(
      const Offset(0.652, 0.652),
      const Offset(0.756, 0.728),
      const Offset(1.020, 0.814),
      t,
    );
    Offset curvedWaterline(double t) => trace(
      const Offset(0.645, 0.669),
      const Offset(0.751, 0.749),
      const Offset(1.024, 0.824),
      t,
    );

    // One continuous lower paddy wraps around the curved retaining wall.
    final lowerPaddy = Path()
      ..moveTo(w * pathEdge(0.563), h * 0.563)
      ..quadraticBezierTo(w * 0.557, h * 0.545, w * 0.667, h * 0.581)
      ..quadraticBezierTo(w * 0.763, h * 0.57, w, h * 0.619)
      ..lineTo(w, h)
      ..lineTo(pathEdge(1) * w, h);
    for (int i = 40; i >= 0; i--) {
      final y = 0.563 + 0.437 * i / 40;
      lowerPaddy.lineTo(w * pathEdge(y), h * y);
    }
    lowerPaddy.close();
    final flooded = Color.lerp(_tone(const Color(0xFF99ABAD)), p.haze, 0.19)!;
    canvas.drawPath(
      lowerPaddy,
      paint..shader = ui.Gradient.linear(
        Offset(0, h * 0.56),
        Offset(0, h),
        [Color.lerp(p.water, p.land, 0.34)!, flooded, Color.lerp(flooded, p.land, 0.20)!],
        [0, 0.59, 1],
      ),
    );
    paint.shader = null;
    canvas.save();
    canvas.clipPath(lowerPaddy);
    final lowerRice = Path(), lowerReflection = Path();
    for (int row = 0; row < 12; row++) {
      final depth = row / 11;
      final base = 0.58 + 0.44 * pow(depth, 1.62);
      final spacing = w * (0.014 + 0.038 * depth);
      for (double x = w * 0.42; x < w * 1.02; x += spacing) {
        final root = Offset(
          x + spacing * rng.nextDouble() * 0.35,
          h * (base + (x / w - 0.68) * (0.034 + depth * 0.029)),
        );
        final length = scale * (3 + depth * 12) * (0.65 + rng.nextDouble() * 0.56);
        lowerRice
          ..moveTo(root.dx - length * 0.28, root.dy - length * 0.65)
          ..quadraticBezierTo(root.dx, root.dy - length * 0.21, root.dx, root.dy)
          ..relativeQuadraticBezierTo(length * 0.08, -length * 0.66, length * 0.36, -length);
        lowerReflection
          ..moveTo(root.dx, root.dy)
          ..relativeLineTo(-length * 0.14, length * 0.48);
      }
    }
    canvas.drawPath(
      lowerReflection,
      paint..style = PaintingStyle.stroke..strokeWidth = scale * 0.8
        ..color = p.tree.withValues(alpha: 0.22),
    );
    canvas.drawPath(
      lowerRice,
      paint..strokeWidth = scale * 1.2
        ..color = Color.lerp(p.tree, flooded, 0.19)!,
    );
    canvas.restore();
    paint.style = PaintingStyle.fill;

    // The two middle steps share the same run between the path and the hillside.
    double exposed(double t) =>
        1 - Curves.easeIn.transform(((t - 0.78) / 0.22).clamp(0.0, 1.0));
    Offset middleContour(int level, double t, double drop) {
      final base = switch (level) {
        0 => 0.482 + 0.012 * t + 0.005 * sin(t * pi),
        _ => 0.575 - 0.034 * sin(t * pi * 0.70) + 0.005 * t,
      };
      final y = base + drop * exposed(t);
      final left = pathEdge(y) - 0.008;
      return Offset(w * (left + (0.934 - left) * t), h * y);
    }

    const curvedStart = Offset(0.664, 0.628);
    for (int tier = 0; tier < 3; tier++) {
      final depth = tier / 2;
      final curved = tier == 2;
      final rise = switch (tier) { 0 => 0.031, 1 => 0.041, _ => 0.035 };
      const spread = 1.0;
      Offset crown(double t) => curved
          ? trace(curvedStart, const Offset(0.764, 0.704), const Offset(1.020, 0.791), t)
          : middleContour(tier, t, 0);
      Offset toe(double t) => curved ? curvedToe(t) : middleContour(tier, t, rise);
      Offset waterBack(double t) => switch (tier) {
        0 => middleContour(0, t, -0.038),
        1 => middleContour(0, t, 0.031),
        _ => crown(t).translate(0, -h * 0.115 * (0.15 + 0.85 * Curves.easeOut.transform(t))),
      };
      Offset edge(double t, double shift) =>
          Offset.lerp(waterBack(t), crown(t), shift)!;

      Path strip(double start, double end) => Path()
        ..addPolygon([
          for (int i = 0; i <= 40; i++) edge(i / 40, start),
          for (int i = 40; i >= 0; i--) edge(i / 40, end),
        ], true);

      final water = strip(0, spread);
      canvas.drawPath(
        water,
        paint
          ..shader = ui.Gradient.linear(
            edge(0.4, 0),
            edge(0.4, spread),
            [Color.lerp(p.water, p.tree, 0.34)!, Color.lerp(p.water, p.haze, 0.53)!],
          ),
      );
      paint.shader = null;
      final top = [
        for (int i = 0; i <= 40; i++) edge(i / 40, spread),
      ];
      final wall = Path()
        ..addPolygon([
          ...top,
          for (int i = 40; i >= 0; i--) toe(i / 40),
        ], true);
      if (curved) {
        // The rear leg of the curved wall returns uphill and joins the next tier.
        Offset returnCrown(double t) => trace(
          curvedStart, const Offset(0.730, 0.563), const Offset(0.875, 0.544), t,
        );
        Offset returnToe(double t) => trace(
          const Offset(0.652, 0.652),
          const Offset(0.722, 0.609),
          const Offset(0.875, 0.550),
          t,
        );
        final returnFace = Path()
          ..addPolygon([
            for (int i = 0; i <= 30; i++) returnCrown(i / 30),
            for (int i = 30; i >= 0; i--) returnToe(i / 30),
          ], true);
        canvas.drawPath(returnFace, paint..color = p.darkLand);
        canvas.save();
        canvas.clipPath(returnFace);
        for (int i = 0; i < 25; i++) {
          final t = (i + 0.4) / 25;
          final cap = returnCrown(t), base = returnToe(t);
          final center = Offset.lerp(cap, base, 0.49)!;
          canvas.drawPath(
            _stone(center, w * 0.0056, (base - cap).distance * 0.46, rng, angular: true),
            paint..color = Color.lerp(p.darkLand, p.haze, 0.14 + rng.nextDouble() * 0.37)!,
          );
        }
        canvas.restore();
        final grassCap = Path()..moveTo(returnCrown(0).dx, returnCrown(0).dy);
        for (int i = 1; i <= 30; i++) {
          final point = returnCrown(i / 30);
          grassCap.lineTo(point.dx, point.dy);
        }
        canvas.drawPath(
          grassCap,
          paint..color = p.land..style = PaintingStyle.stroke..strokeWidth = h * 0.004,
        );
        paint.style = PaintingStyle.fill;

        final apron = Path()
          ..addPolygon([
            for (int i = 0; i <= 40; i++) toe(i / 40),
            for (int i = 40; i >= 0; i--) curvedWaterline(i / 40),
          ], true);
        canvas.drawPath(apron, paint..color = Color.lerp(flooded, p.darkLand, 0.26)!);
      }
      canvas.drawPath(
        wall,
        paint..shader = ui.Gradient.linear(
          Offset(0, top.first.dy),
          Offset(0, top.first.dy + h * rise),
          [Color.lerp(p.darkLand, p.haze, 0.17)!, p.darkLand],
        ),
      );
      paint.shader = null;
      canvas.save();
      canvas.clipPath(wall);
      final count = 51 - (depth * 24).round();
      final courses = 2 + (depth * 2).round();
      for (int course = 0; course < courses; course++) {
        for (int i = 0; i < count; i++) {
          final t = (i + (course.isEven ? 0.18 : 0.69) + rng.nextDouble() * 0.2) / count;
          final lip = crown(t), foot = toe(t);
          final center = Offset.lerp(lip, foot, (course + 0.54) / courses)!;
          final stoneHeight = (foot - lip).distance / courses;
          final radius = w * (0.006 + depth * 0.010) * (0.65 + rng.nextDouble() * 0.55);
          final stone = _stone(
            center, radius, stoneHeight * (0.49 + rng.nextDouble() * 0.14),
            rng, angular: true,
          );
          final color = Color.lerp(
            p.darkLand, p.haze,
            (0.27 + rng.nextDouble() * 0.31) * (1 - 0.19 * course / courses),
          )!;
          canvas.drawPath(stone, paint..color = color);
        }
      }
      canvas.restore();
      canvas.drawPath(strip(0.91, spread), paint..color = p.land);
      if (curved) {
        final tuft = Path();
        for (int i = 0; i < 68; i++) {
          final t = rng.nextDouble();
          final root = crown(t).translate(w * ((rng.nextDouble() - 0.5) * 0.010), 0);
          final blade = scale * (2.2 + 7 * rng.nextDouble());
          tuft
            ..moveTo(root.dx, root.dy)
            ..relativeQuadraticBezierTo(-blade * 0.18, -blade * 0.72, -blade * 0.31, -blade);
        }
        canvas.drawPath(
          tuft,
          paint
            ..color = Color.lerp(p.land, p.accent, 0.55)!
            ..style = PaintingStyle.stroke
            ..strokeWidth = max(0.65, scale * 0.83),
        );
        paint.style = PaintingStyle.fill;
      }

      final shoots = Path(), reflections = Path();
      final rows = 2 + (depth * 4).round();
      for (int row = 0; row < rows; row++) {
        for (int i = 0; i < count; i++) {
          final t = (i + rng.nextDouble() * 0.7) / count;
          final root = edge(t, spread * (row + 0.5) / rows);
          final height = scale * (2 + 11 * depth) * (0.64 + rng.nextDouble() * 0.45);
          shoots
            ..moveTo(root.dx - height * 0.30, root.dy - height * 0.66)
            ..lineTo(root.dx, root.dy)
            ..quadraticBezierTo(root.dx + height * 0.13, root.dy - height * 0.64, root.dx + height * 0.32, root.dy - height);
          reflections
            ..moveTo(root.dx, root.dy)
            ..relativeLineTo(-height * 0.15, height * 0.36);
        }
      }
      canvas.save();
      canvas.clipPath(water);
      canvas.drawPath(reflections, paint..style = PaintingStyle.stroke..strokeWidth = max(0.35, scale * (0.39 + depth * 0.31))..color = p.tree.withValues(alpha: 0.13 + depth * 0.19));
      canvas.drawPath(shoots, paint..strokeWidth = max(0.43, scale * (0.52 + depth * 0.48))..color = Color.lerp(Color.lerp(p.water, p.haze, 0.25), p.tree, 0.54 + depth * 0.32)!);
      canvas.restore();
      paint.style = PaintingStyle.fill;
    }

    // Continuous ground at the right closes both middle plots against the hillside.
    final farBank = Path()
      ..moveTo(w * 0.940, h * 0.491)
      ..quadraticBezierTo(w * 0.936, h * 0.489, w * 0.932, h * 0.495)
      ..quadraticBezierTo(w * 0.932, h * 0.525, w * 0.925, h * 0.552)
      ..quadraticBezierTo(w * 0.977, h * 0.567, w * 1.03, h * 0.609)
      ..lineTo(w * 1.05, h * 0.522)
      ..quadraticBezierTo(w * 0.977, h * 0.500, w * 0.940, h * 0.491)
      ..close();
    canvas.drawPath(farBank, paint..color = Color.lerp(wetTurf, p.land, 0.34)!);

    final concrete = _tone(const Color(0xFF727971));
    canvas.drawPath(
      lane,
      paint
        ..shader = ui.Gradient.linear(
          Offset(0, h * laneStart.dy),
          Offset(0, h * laneEnd.dy),
          [
            concrete.withValues(alpha: 0),
            concrete.withValues(alpha: 0.64),
            concrete,
            Color.lerp(concrete, p.darkLand, 0.24)!,
          ],
          [0, 0.08, 0.29, 1],
        ),
    );
    paint.shader = null;
    canvas.save();
    canvas.clipPath(lane);
    for (int i = 0; i < 130; i++) {
      final t = 0.12 + rng.nextDouble() * 0.88;
      final center = Offset.lerp(
        laneEdge(t, left: true),
        laneEdge(t, left: false),
        rng.nextDouble(),
      )!;
      final r = scale * (0.5 + 7.5 * t * rng.nextDouble());
      final wet = _stone(center, r * 1.45, r * 0.43, rng);
      final sheen = Color.lerp(
        concrete,
        i.isEven ? p.water : p.haze,
        0.15 + t * 0.23 * rng.nextDouble(),
      )!;
      canvas.drawPath(wet, paint..color = sheen.withValues(alpha: min(1.0, t * 2)));
    }
    canvas.restore();

    final verge = Path()
      ..addPolygon([
        for (int i = 17; i <= 60; i++) laneEdge(i / 60, left: false),
        for (int i = 60; i >= 17; i--)
          laneEdge(i / 60, left: false).translate(w * (0.005 + 0.029 * pow(i / 60, 2)), 0),
      ], true);
    canvas.drawPath(verge, paint..color = Color.lerp(wetTurf, p.land, 0.36)!);
    final grass = Path();
    for (int i = 0; i < 135; i++) {
      final t = 0.29 + rng.nextDouble() * 0.71;
      final root = laneEdge(t, left: false).translate(w * t * rng.nextDouble() * 0.031, 0);
      final height = scale * (1.5 + 9 * t * t) * (0.5 + rng.nextDouble());
      final sway = (rng.nextDouble() - 0.5) * height;
      grass
        ..moveTo(root.dx, root.dy)
        ..relativeQuadraticBezierTo(sway * 0.2, -height * 0.55, sway, -height);
    }
    canvas.drawPath(
      grass,
      paint
        ..color = Color.lerp(p.tree, p.accent, 0.28)!
        ..style = PaintingStyle.stroke
        ..strokeWidth = max(0.6, scale * 1.05),
    );
    paint.style = PaintingStyle.fill;

    // Distant grass obscures the place where the narrow path turns behind the wall.
    final bendGrass = Path();
    final bendRandom = Random(seed + 603);
    for (int i = 0; i < 96; i++) {
      final t = bendRandom.nextDouble();
      final x = 0.388 + 0.070 * t;
      final y = 0.546 + 0.024 * sin(t * pi) + bendRandom.nextDouble() * 0.029;
      final root = Offset(w * x, h * y);
      final blade = scale * (3 + bendRandom.nextDouble() * 10) * (0.62 + 0.38 * sin(t * pi));
      final lean = (bendRandom.nextDouble() - 0.5) * blade;
      bendGrass
        ..moveTo(root.dx, root.dy)
        ..relativeQuadraticBezierTo(lean * 0.16, -blade * 0.53, lean, -blade);
    }
    canvas.drawPath(
      bendGrass,
      paint
        ..color = Color.lerp(p.tree, p.accent, 0.25)!
        ..style = PaintingStyle.stroke
        ..strokeWidth = max(0.65, scale),
    );
    paint.style = PaintingStyle.fill;

    // The grassy shoulder is behind the wall crown, with a steep drop to the lane.
    final crown = Path()
      ..moveTo(0, h * 0.352)
      ..cubicTo(w * 0.11, h * 0.359, w * 0.25, h * 0.363, w * 0.344, h * 0.385);
    final shoulder = Path.from(crown)
      ..cubicTo(w * 0.252, h * 0.268, w * 0.099, h * 0.187, 0, h * 0.176)
      ..close();
    canvas.drawPath(
      shoulder,
      paint
        ..color = const Color(0xFFFFFFFF)
        ..shader = ui.Gradient.linear(
          Offset(w * 0.15, h * 0.20), Offset(w * 0.15, h * 0.38),
          [Color.lerp(p.nearMountain, p.tree, 0.36)!, wetTurf],
        ),
    );
    paint.shader = null;
    final wall = Path.from(crown)
      ..cubicTo(w * 0.378, h * 0.46, w * 0.39, h * 0.64, w * 0.392, h * 0.725)
      ..cubicTo(w * 0.375, h * 0.81, w * 0.309, h * 0.947, w * 0.271, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(wall, paint..color = _tone(const Color(0xFF535950)));
    canvas.save();
    canvas.clipPath(wall);
    final stoneRandom = Random(seed + 8189);
    Offset wallPoint(double x, double course) {
      final recession = (x / 0.42).clamp(0.0, 1.0);
      final height = 0.090 - 0.038 * recession;
      final line = 0.342 + recession * 0.047 + course * height;
      final warp = 0.012 * sin(x * 47 + course * 1.37);
      return Offset(w * x, h * (line + warp));
    }

    for (int row = 0; row < 16; row++) {
      var left = row.isEven ? -0.07 : -0.032;
      while (left < 0.43) {
        final depth = (left / 0.43).clamp(0.0, 1.0);
        final width = (0.038 + stoneRandom.nextDouble() * 0.066) * (1 - 0.52 * depth);
        final right = left + width;
        final shoulder = (stoneRandom.nextDouble() - 0.5) * width * 0.43;
        final c = [
          wallPoint(left + width * 0.055, row + 0.13),
          wallPoint(left + width * 0.20, row + 0.029),
          wallPoint(right - width * 0.18, row + 0.043),
          wallPoint(right - width * 0.035, row + 0.29),
          wallPoint(right + shoulder - width * 0.09, row + 0.91),
          wallPoint(left + shoulder + width * 0.18, row + 0.972),
          wallPoint(left + shoulder + width * 0.044, row + 0.72),
        ];
        left = right;
        final rock = Path()..addPolygon(c, true);
        final bounds = rock.getBounds();
        if (bounds.top >= h || bounds.bottom <= h * 0.35) continue;
        final base = Color.lerp(
          _tone(const Color(0xFF393C36)),
          _tone(const Color(0xFF777B6F)),
          0.10 + stoneRandom.nextDouble() * 0.76,
        )!;
        canvas.drawPath(
          rock,
          paint
            ..color = const Color(0xFFFFFFFF)
            ..shader = ui.Gradient.linear(
              bounds.topLeft,
              bounds.bottomRight,
              [Color.lerp(base, p.haze, 0.19)!, base, Color.lerp(base, p.darkLand, 0.52)!],
              [0, 0.55, 1],
            ),
        );
        paint.shader = null;
        canvas.save();
        canvas.clipPath(rock);
        final lichen = Path();
        for (int i = 0; i < 8; i++) {
          final fleck = Offset(
            bounds.left + bounds.width * stoneRandom.nextDouble(),
            bounds.top + bounds.height * stoneRandom.nextDouble(),
          );
          final radius = w * (0.0009 + stoneRandom.nextDouble() * 0.0036);
          lichen.addOval(Rect.fromCenter(center: fleck, width: radius, height: radius * 0.51));
        }
        canvas.drawPath(lichen, paint..color = p.haze.withValues(alpha: 0.25));
        canvas.restore();
      }
    }

    canvas.restore();
    canvas.drawPath(
      crown,
      Paint()
        ..color = p.land
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6 * scale,
    );

    // The near tree frames the slope and places the terraces behind it.
    final treeRandom = Random(seed + 1297);
    final branch = Path()
      ..moveTo(w * 0.012, h * 0.315)
      ..cubicTo(w * 0.037, h * 0.206, w * 0.090, h * 0.100, w * 0.185, h * -0.026)
      ..moveTo(w * 0.039, h * 0.237)
      ..quadraticBezierTo(w * 0.065, h * 0.127, 0, h * 0.061)
      ..moveTo(w * 0.092, h * 0.135)
      ..quadraticBezierTo(w * 0.169, h * 0.109, w * 0.277, h * 0.014);
    canvas.drawPath(
      branch,
      paint
        ..color = Color.lerp(p.darkLand, p.tree, 0.15)!
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = scale * 9,
    );
    paint.style = PaintingStyle.fill;
    for (final (cx, cy, reach) in [
      (0.022, 0.066, 0.11),
      (0.106, 0.022, 0.14),
      (0.224, 0.046, 0.17),
      (0.340, 0.014, 0.15),
      (0.061, 0.174, 0.072),
    ]) {
      for (int i = 0; i < 95; i++) {
        final angle = treeRandom.nextDouble() * pi * 2;
        final radius = sqrt(treeRandom.nextDouble()) * reach;
        final center = Offset(w * (cx + radius * cos(angle)), h * (cy + radius * sin(angle) * 0.65));
        final length = scale * (5 + treeRandom.nextDouble() * 13);
        final tip = center.translate(cos(angle) * length, sin(angle) * length);
        final leaf = Path()
          ..moveTo(center.dx, center.dy)
          ..quadraticBezierTo(center.dx - length * 0.24, center.dy - length * 0.75, tip.dx, tip.dy)
          ..quadraticBezierTo(center.dx + length * 0.49, center.dy + length * 0.35, center.dx, center.dy)
          ..close();
        canvas.drawPath(
          leaf,
          paint..color = Color.lerp(
            p.darkLand, p.accent, 0.13 + treeRandom.nextDouble() * 0.55,
          )!,
        );
      }
    }
  }

  Path _nearRiceWater(Size size) {
    final w = size.width, h = size.height;
    return Path()
      ..moveTo(0, h * 0.76)
      ..quadraticBezierTo(w * 0.30, h * 0.77, w * 0.63, h * 0.88)
      ..lineTo(w * 0.70, h)
      ..lineTo(0, h)
      ..close();
  }

  void _nearRice(
    Canvas canvas,
    Size size,
    _SceneryPalette p,
    Random rng,
    double scale,
  ) {
    final w = size.width, h = size.height;
    final paddy = _nearRiceWater(size);
    canvas.drawPath(paddy, Paint()..color = Color.lerp(p.water, p.land, 0.42)!);
    canvas.save();
    canvas.clipPath(paddy);
    final stems = Path(), light = Path();
    for (int row = 0; row < 5; row++) {
      final length = (7 + row * 3) * scale;
      final spacing = length * 0.86;
      for (double x = rng.nextDouble() * spacing; x < w * 0.7; x += spacing) {
        final y = h * (0.785 + row * 0.056 + 0.115 * x / w);
        final lean = (rng.nextDouble() - 0.3) * length * 0.5;
        stems
          ..moveTo(x - length * 0.3, y - length * 0.53)
          ..quadraticBezierTo(x - 1, y - length * 0.4, x, y)
          ..quadraticBezierTo(
            x + lean * 0.4,
            y - length * 0.6,
            x + lean,
            y - length,
          );
        light
          ..moveTo(x + lean, y - length)
          ..relativeLineTo(length * 0.10, -length * 0.14);
      }
    }
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(
      stems,
      pen
        ..color = p.tree
        ..strokeWidth = 1.45 * scale,
    );
    canvas.drawPath(
      light,
      pen
        ..color = p.accent
        ..strokeWidth = 2 * scale,
    );
    canvas.restore();
  }

  void _nearDaylilies(
    Canvas canvas,
    Size size,
    _SceneryPalette p,
    Random rng,
    double scale,
  ) {
    final w = size.width, h = size.height;
    final verge = Path()
      ..moveTo(w * 0.40, h)
      ..quadraticBezierTo(w * 0.63, h * 0.82, w, h * 0.74)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(verge, Paint()..color = p.land);
    final stems = Path(), petals = Path(), hearts = Path();
    for (int i = 0; i < 92; i++) {
      final x = w * (0.41 + rng.nextDouble() * 0.61);
      final y = h * (0.765 + rng.nextDouble() * 0.25);
      if (!verge.contains(Offset(x, y))) continue;
      final len = (12 + rng.nextDouble() * 21) * scale;
      final bloom = Offset(x + len * 0.13, y - len);
      stems
        ..moveTo(x, y)
        ..quadraticBezierTo(x - len * 0.13, y - len * 0.62, bloom.dx, bloom.dy)
        ..moveTo(x, y)
        ..quadraticBezierTo(
          x + len * 0.22,
          y - len * 0.38,
          x + len * 0.54,
          y - len * 0.52,
        );
      final r = len * 0.16;
      for (int petal = 0; petal < 5; petal++) {
        final angle = pi * (1 + petal / 4);
        final tip = bloom.translate(cos(angle) * r * 1.6, sin(angle) * r);
        petals.addOval(
          Rect.fromCenter(center: tip, width: r * 1.28, height: r * 0.9),
        );
      }
      hearts.addOval(Rect.fromCircle(center: bloom, radius: r * 0.47));
    }
    canvas.drawPath(
      stems,
      Paint()
        ..color = p.tree
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.35 * scale,
    );
    canvas.drawPath(petals, Paint()..color = _tone(const Color(0xFFDE9C48)));
    canvas.drawPath(hearts, Paint()..color = _tone(const Color(0xFFE7BC61)));
  }

  void _mangroveWalk(
    Canvas canvas,
    Size size,
    _SceneryPalette p,
    Random rng,
    double scale,
  ) {
    final w = size.width, h = size.height;
    final mud = Path()
      ..moveTo(w, h * 0.72)
      ..quadraticBezierTo(w * 0.53, h * 0.82, w * 0.49, h)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(mud, Paint()..color = _tone(const Color(0xFF747666)));
    for (int i = 0; i < 11; i++) {
      final x = w * (0.67 + rng.nextDouble() * 0.34);
      final y = h * (0.80 + rng.nextDouble() * 0.18);
      final s = scale * (0.6 + 2.2 * (y / h - 0.72));
      final roots = Path();
      for (int j = -3; j <= 3; j++) {
        roots
          ..moveTo(x, y - s * 16)
          ..lineTo(x + j * s * 3.4, y + s * 3);
      }
      canvas.drawPath(
        roots,
        Paint()
          ..color = p.darkLand
          ..style = PaintingStyle.stroke
          ..strokeWidth = s * 1.5,
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(x, y - s * 24),
          width: s * 37,
          height: s * 25,
        ),
        Paint()..color = p.tree,
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(x - s * 5, y - s * 28),
          width: s * 26,
          height: s * 14,
        ),
        Paint()..color = Color.lerp(p.tree, p.accent, 0.25)!,
      );
    }
    _footpath(
      canvas,
      size,
      p,
      Offset(-w * 0.018, h * 0.765),
      Rect.fromLTRB(w * 0.02, h, w * 0.44, h),
      timber: true,
      railing: true,
    );
  }

  void _coralShelf(
    Canvas canvas,
    Size size,
    _SceneryPalette p,
    Random rng,
    double scale,
  ) {
    final w = size.width, h = size.height;
    final headland = Path()
      ..moveTo(0, h * 0.43)
      ..cubicTo(w * 0.14, h * 0.43, w * 0.23, h * 0.51, w * 0.31, h * 0.54)
      ..quadraticBezierTo(w * 0.44, h * 0.60, w * 0.54, h * 0.61)
      ..quadraticBezierTo(w * 0.25, h * 0.63, 0, h * 0.71)
      ..close();
    canvas.drawPath(
      headland,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(0, h * 0.46), Offset(w * 0.3, h * 0.66),
          [p.tree, p.land, _tone(const Color(0xFF969080))],
          [0, 0.55, 1],
        ),
    );
    final rock = _tone(const Color(0xFF7A7566));
    final darkRock = Color.lerp(rock, p.darkLand, 0.52)!;
    final tide = Path()
      ..moveTo(0, h * 0.69)
      ..quadraticBezierTo(w * 0.43, h * 0.67, w, h * 0.78)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    final paint = Paint();
    canvas.save();
    canvas.clipPath(tide);
    canvas.drawRect(
      Offset.zero & size,
      paint
        ..shader = ui.Gradient.linear(
          Offset(0, h * 0.67),
          Offset(0, h),
          [p.water, Color.lerp(p.water, _tone(const Color(0xFF71A89A)), 0.55)!],
        ),
    );
    paint.shader = null;

    // The same irregular shelf profile supplies the lit top and submerged edge.
    for (int row = 0; row < 8; row++) {
      final depth = row / 7;
      final y = h * (0.70 + 0.30 * depth * depth);
      final extent = w * (0.33 + 0.50 * depth + rng.nextDouble() * 0.14);
      final outline = <Offset>[];
      for (int i = 0; i <= 36; i++) {
        final x = i / 36;
        final ridge = sin(x * pi * 3 + row) * 0.012 + sin(x * pi * 14) * 0.004;
        outline.add(Offset(extent * x, y + h * (ridge + 0.024 * x)));
      }
      final ledge = Path()..moveTo(outline.first.dx, outline.first.dy);
      for (final point in outline.skip(1)) {
        ledge.lineTo(point.dx, point.dy);
      }
      for (final point in outline.reversed) {
        ledge.lineTo(point.dx, point.dy + h * (0.012 + depth * 0.065));
      }
      ledge.close();
      canvas.drawPath(ledge.shift(Offset(0, h * 0.012)), paint..color = darkRock);
      canvas.drawPath(
        ledge,
        paint..color = Color.lerp(rock, p.haze, 0.11 + (1 - depth) * 0.28)!,
      );

      canvas.save();
      canvas.clipPath(ledge);
      for (int i = 0; i < 75; i++) {
        final point = Offset(extent * rng.nextDouble(), y + h * (-0.015 + rng.nextDouble() * 0.10));
        final radius = scale * (0.5 + 7 * depth * rng.nextDouble());
        canvas.drawPath(
          _stone(point, radius, radius * 0.61, rng, angular: true),
          paint..color = i.isEven ? darkRock : Color.lerp(rock, p.light, 0.24)!,
        );
      }
      canvas.restore();

      final foam = Path();
      for (int i = 1; i < outline.length; i++) {
        if (rng.nextDouble() < 0.56) continue;
        foam
          ..moveTo(outline[i - 1].dx, outline[i - 1].dy - h * 0.008)
          ..lineTo(outline[i].dx, outline[i].dy - h * 0.008);
      }
      canvas.drawPath(
        foam,
        Paint()
          ..color = p.light.withValues(alpha: isNight ? 0.14 : 0.5)
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = scale * (0.6 + depth * 1.3),
      );
    }
    canvas.restore();
  }

  void _drawEastCoastShore(Canvas canvas, Size size, _SceneryPalette p) {
    final w = size.width, h = size.height;
    final rng = Random(seed + 67);
    final scale = min(w / 420, h / 320);
    double shoreY(double x) {
      return h *
          (0.635 +
              0.15 * x +
              0.27 * x * x +
              0.009 * sin(x * 23) +
              0.004 * sin(x * 53));
    }

    final sand = _tone(const Color(0xFF8A8B80));
    final wetSand = Color.lerp(sand, p.water, 0.56)!;
    final paint = Paint();
    for (int strip = 0; strip < 18; strip++) {
      final y = (strip - 8) * h * 0.0045;
      final band = Path();
      for (int i = -6; i <= 106; i++) {
        final x = i / 100;
        final edge = shoreY(x) + y;
        if (i == -6) {
          band.moveTo(w * x, edge);
        } else {
          band.lineTo(w * x, edge);
        }
      }
      for (int i = 106; i >= -6; i--) {
        final x = i / 100;
        band.lineTo(w * x, strip == 17 ? h * 1.12 : shoreY(x) + y + h * 0.005);
      }
      final color = strip < 9
          ? Color.lerp(p.water.withValues(alpha: 0), wetSand, strip / 9)!
          : Color.lerp(wetSand, sand, (strip - 9) / 8)!;
      canvas.drawPath(band..close(), paint..color = color);
    }

    for (int i = 0; i < 490; i++) {
      final x = -0.04 + rng.nextDouble() * 1.08;
      final distance = (rng.nextDouble() - 0.14) * h * 0.42;
      final y = shoreY(x) + distance;
      if (y > h * 1.08) continue;
      final r = scale * (0.6 + pow(rng.nextDouble(), 2) * (3 + 15 * (y / h)));
      final center = Offset(w * x, y);
      final tint = Color.lerp(
        _tone(const Color(0xFF4C514E)),
        p.haze,
        0.12 + rng.nextDouble() * 0.55,
      )!;
      final submerged = ((distance + h * 0.06) / (h * 0.08)).clamp(0.0, 1.0);
      canvas.drawOval(
        Rect.fromCenter(
          center: center.translate(0, r * 0.31),
          width: r * 2,
          height: r,
        ),
        paint..color = p.darkLand.withValues(alpha: 0.34 * submerged),
      );
      canvas.drawPath(
        _stone(center, r, r * 0.58, rng),
        paint..color = tint.withValues(alpha: submerged),
      );
    }

    final foam = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < 150; i++) {
      final x = rng.nextDouble();
      final offshore = rng.nextDouble() * h * 0.075;
      final end = x + 0.002 + rng.nextDouble() * 0.028;
      final startY = shoreY(x) - offshore;
      final endY = shoreY(end) - offshore;
      final froth = Path()
        ..moveTo(w * x, startY)
        ..quadraticBezierTo(
          w * (x + end) / 2,
          (startY + endY) / 2 - scale * rng.nextDouble() * 4,
          w * end,
          endY,
        );
      foam
        ..strokeWidth = scale * (0.4 + rng.nextDouble() * 1.65)
        ..color = p.haze.withValues(
          alpha: (isNight ? 0.23 : 0.66) * (1 - offshore / (h * 0.085)),
        );
      canvas.drawPath(froth, foam);
    }
  }

  Path _stone(
    Offset center,
    double width,
    double height,
    Random rng, {
    bool angular = false,
  }) {
    final outline = <Offset>[
      for (int i = 0; i < 7; i++)
        center.translate(
          cos(i * 2 * pi / 7) * width * (0.78 + rng.nextDouble() * 0.22),
          sin(i * 2 * pi / 7) * height * (0.8 + rng.nextDouble() * 0.2),
        ),
    ];
    if (angular) return Path()..addPolygon(outline, true);
    final start = Offset.lerp(outline.last, outline.first, 0.5)!;
    final path = Path()..moveTo(start.dx, start.dy);
    for (int i = 0; i < outline.length; i++) {
      final current = outline[i];
      final mid = Offset.lerp(current, outline[(i + 1) % outline.length], 0.5)!;
      path.quadraticBezierTo(current.dx, current.dy, mid.dx, mid.dy);
    }
    return path..close();
  }

  void _waterMarks(
    Canvas canvas,
    Size size,
    _SceneryPalette p,
    Random rng,
    Path water, {
    required double xMax,
  }) {
    canvas.save();
    canvas.clipPath(water);
    final marks = Path();
    for (int i = 0; i < 75; i++) {
      final x = size.width * xMax * rng.nextDouble();
      final y = size.height * (0.71 + 0.29 * rng.nextDouble());
      marks
        ..moveTo(x, y)
        ..relativeLineTo(size.width * (0.005 + 0.025 * rng.nextDouble()), 0);
    }
    canvas.drawPath(
      marks,
      Paint()
        ..color = p.haze.withValues(alpha: isNight ? 0.12 : 0.28)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9
        ..strokeCap = StrokeCap.round,
    );
    canvas.restore();
  }
}

/// Level ground and water share the horizon; only their elevations differ.
class _ErshuiPerspective {
  const _ErshuiPerspective(this.size);

  final Size size;

  Offset at(double across, double forward, [double elevation = 0]) {
    const horizon = 0.345;
    final crossDepth = across * 0.026;
    final depth = 1 + forward + crossDepth;
    return Offset(
      size.width * (0.542 + crossDepth * 6.9 + forward * 0.088) / depth,
      size.height * (horizon + (0.548 - elevation) / depth),
    );
  }

  Path strip(
    double left,
    double right,
    double near,
    double far, [
    double elevation = 0,
  ]) => Path()
    ..addPolygon([
      at(left, near, elevation),
      at(right, near, elevation),
      at(right, far, elevation),
      at(left, far, elevation),
    ], true);
}
