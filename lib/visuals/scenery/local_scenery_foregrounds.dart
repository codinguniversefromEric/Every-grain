part of 'biome_scenery_layer.dart';

extension _LocalSceneryForegrounds on _SceneryPainter {
  void _frameLandscape(Canvas canvas, Size size) {
    final (x, zoom) = switch (variant) {
      LandscapeVariant.centralPlains => (0.50, 1.00),
      LandscapeVariant.southPlains => (0.40, 1.36),
      LandscapeVariant.northTerraces => (0.46, 1.28),
      LandscapeVariant.centralValley => (0.50, 1.00),
      LandscapeVariant.eastRiftValley => (0.50, 1.00),
      LandscapeVariant.eastFoothills => (0.50, 1.00),
      LandscapeVariant.northEstuary => (0.50, 1.00),
      LandscapeVariant.southCoast => (0.12, 1.30),
      LandscapeVariant.eastCoast => (0.36, 1.32),
    };
    final anchor = Offset(size.width * x, size.height * 0.60);
    canvas.translate(anchor.dx, anchor.dy);
    canvas.scale(zoom);
    canvas.translate(-anchor.dx, -anchor.dy);
    if (variant == LandscapeVariant.southPlains) {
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
      case LandscapeVariant.northTerraces:
        _terraceWall(canvas, size, p, rng, scale);
      case LandscapeVariant.centralValley:
        break; // The riverbed fills the foreground.
      case LandscapeVariant.eastRiftValley:
      case LandscapeVariant.eastFoothills:
        break;
      case LandscapeVariant.northEstuary:
        break;
      case LandscapeVariant.southCoast:
        _coralShelf(canvas, size, p, rng, scale);
      case LandscapeVariant.eastCoast:
        break; // The shoreline already includes the foreground shingle.
    }
  }

  void _ershuiCanal(Canvas canvas, Size size, _SceneryPalette p, Random rng) {
    final w = size.width, h = size.height;
    final view = _ErshuiPerspective(size);
    final ground = Rect.fromLTRB(0, view.fieldTop, w, h);
    canvas.drawRect(
      ground,
      Paint()
        ..shader = ui.Gradient.linear(ground.topCenter, ground.bottomCenter, [
          _tone(const Color(0xFF8EAB61)),
          _tone(const Color(0xFF91A69A)),
        ]),
    );

    final stems = Path();
    final near = view.near, far = view.far;
    final distantFurrow = Paint()
      ..strokeWidth = max(0.5, min(w, h) * 0.0024)
      ..color = _tone(const Color(0xFF648747));
    for (final z in [3.25, 4.02, 5.08, 5.80, 6.36]) {
      canvas.drawLine(view.at(1.02, z), Offset(w, view.at(18, z).dy), distantFurrow);
    }
    for (double z = near; z < far; z += 0.078 + max(z, 0) * 0.07) {
      for (double x = 1.09; x < 20; x += 0.18) {
        final rowX = x + rng.nextDouble() * 0.13;
        final rowZ = z + rng.nextDouble() * 0.08;
        final foot = view.at(rowX, rowZ);
        if (foot.dx > w + 4 || foot.dy > h + 8) continue;
        final tip = view.at(
          rowX + 0.035,
          rowZ,
          0.022 + rng.nextDouble() * 0.025,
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
        ..color = _tone(const Color(0xFF587D3F))
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = min(w, h) * 0.0018,
    );

    const pathEdge = -1.15;
    final path = view.strip(-5.1, pathEdge, near, far);
    canvas.drawPath(
      path,
      Paint()
        ..shader = ui.Gradient.linear(ground.topCenter, ground.bottomCenter, [
          _tone(const Color(0xFFA6A092)),
          _tone(const Color(0xFF6F7167)),
        ]),
    );
    canvas.save();
    canvas.clipPath(path);
    final gravel = Random(seed + 279);
    final grit = Paint();
    for (var i = 0; i < 950; i++) {
      final z = near + pow(gravel.nextDouble(), 2.7) * (far - near);
      final x = -5.1 + gravel.nextDouble() * 4.1;
      final point = view.at(x, z);
      final r = min(w, h) * (0.001 + gravel.nextDouble() * 0.004) / (1 + z);
      canvas.drawOval(
        Rect.fromCenter(center: point, width: r * 1.7, height: r * 0.7),
        grit..color = _tone(Color(i.isEven ? 0xFF5C5A51 : 0xFF9E9687))
            .withValues(alpha: 0.59),
      );
    }
    canvas.restore();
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
    // Surface highlights compress toward the bend and weaken in the shade.
    canvas.save();
    canvas.clipPath(water);
    final currents = Random(seed + 705);
    final ripple = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = max(0.55, min(w, h) * 0.00135)
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 138; i++) {
      final z = near + pow(currents.nextDouble(), 1.55) * (far - near);
      final x = -0.78 + currents.nextDouble() * 1.55;
      final span = 0.045 + currents.nextDouble() * 0.46;
      final start = view.at(x, z, waterLevel);
      final center = view.at(x + span * 0.47, z + 0.009, waterLevel);
      final end = view.at(x + span, z, waterLevel);
      canvas.drawPath(
        Path()
          ..moveTo(start.dx, start.dy)
          ..quadraticBezierTo(center.dx, center.dy, end.dx, end.dy),
        ripple..color = _tone(Color(i.isEven ? 0xFFBFCED0 : 0xFF526E69))
            .withValues(alpha: 0.33 + currents.nextDouble() * 0.16),
      );
    }
    canvas.restore();
    const bankHeight = 0.080;
    final masonry = Random(seed + 421);
    for (final (edge, outside, height) in [
      (channelLeft, pathEdge, 0.0),
      (channelRight, 1.23, bankHeight),
    ]) {
      final wall = view.lining(edge, waterLevel, height);
      final cap = view.strip(min(outside, edge), max(outside, edge), near, far, height);
      final mortar = Paint();
      canvas.drawPath(wall, mortar..color = _tone(const Color(0xFF52594F)));
      canvas.drawPath(cap, mortar..color = _tone(const Color(0xFF999586)));

      // The joints and moss follow the projected wall and coping.
      for (double z = near; z < far; z += 0.12 + max(0, z) * 0.065) {
        canvas.drawLine(
          view.at(edge, z, height),
          view.at(outside, z, height),
          mortar
            ..strokeWidth = max(0.55, min(w, h) * 0.0019 / (1 + z))
            ..color = _tone(const Color(0xFF595D50)),
        );
        canvas.drawLine(view.at(edge, z, height), view.at(edge, z, waterLevel), mortar);
      }

      for (final surface in [wall, cap]) {
        canvas.save();
        canvas.clipPath(surface);
        final bounds = surface.getBounds().intersect(Offset.zero & size);
        for (var i = 0; i < 440; i++) {
          final y = masonry.nextDouble();
          final point = Offset(
            bounds.left + bounds.width * masonry.nextDouble(),
            bounds.top + bounds.height * y,
          );
          final radius = min(w, h) * (0.0015 + 0.009 * y) * (0.4 + masonry.nextDouble());
          final patch = _stone(point, radius, radius * 0.61, masonry, angular: true);
          canvas.drawPath(
            patch,
            mortar..color = _tone(Color(i.isEven ? 0xFF576541 : 0xFFB8B4A6))
                .withValues(alpha: 0.52),
          );
        }
        canvas.restore();
      }
    }

    final bankGrass = Random(seed + 881);
    final bankBlades = Path();
    for (final (distance, count) in [
      (5.58, 31), (4.49, 30), (3.13, 28), (1.84, 37),
      (1.05, 27), (0.41, 39), (-0.21, 53),
    ]) {
      for (var i = 0; i < count; i++) {
        final across = 1.04 + bankGrass.nextDouble() * 0.25;
        final z = distance + bankGrass.nextDouble() * 0.23;
        final root = view.at(across, z, bankHeight);
        final tip = view.at(
          across + (bankGrass.nextDouble() - 0.48) * 0.32,
          z,
          bankHeight + 0.018 + bankGrass.nextDouble() * 0.082,
        );
        bankBlades
          ..moveTo(root.dx, root.dy)
          ..quadraticBezierTo(root.dx + (tip.dx - root.dx) * 0.19,
              tip.dy + (root.dy - tip.dy) * 0.43, tip.dx, tip.dy);
      }
    }
    canvas.drawPath(
      bankBlades,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = max(0.65, min(w, h) * 0.003)
        ..strokeCap = StrokeCap.round
        ..color = _tone(const Color(0xFF4D6F3E)),
    );

    final foliage = Random(seed + 662);
    final brush = Paint();
    for (final (z, across, reach) in [
      (4.9, -4.1, 0.13),
      (3.9, -4.0, 0.17),
      (2.7, -4.2, 0.21),
      (1.65, -4.1, 0.30),
      (0.73, -4.06, 0.68),
    ]) {
      final root = view.at(across, z);
      final height = min(w, h) * reach;
      final tip = root.translate(-height * 0.075, -height);
      final fork = root.translate(-height * 0.09, -height * 0.64);
      final right = tip.translate(height * 0.42, -height * 0.11);
      canvas.drawPath(
        Path()
          ..moveTo(root.dx, root.dy)
          ..quadraticBezierTo(fork.dx, fork.dy, tip.dx, tip.dy)
          ..moveTo(fork.dx, fork.dy)
          ..quadraticBezierTo(fork.dx + height * 0.12, fork.dy - height * 0.22,
              right.dx, right.dy),
        brush
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = max(0.9, height * 0.037)
          ..color = _tone(const Color(0xFF5A5E49)),
      );
      brush.style = PaintingStyle.fill;
      for (var i = 0; i < 83; i++) {
        final angle = foliage.nextDouble() * 2 * pi;
        final spread = sqrt(foliage.nextDouble()) * height;
        final r = height * (0.012 + foliage.nextDouble() * 0.029);
        final bough = i.isEven ? tip : right;
        canvas.drawOval(
          Rect.fromCenter(
            center: bough.translate(cos(angle) * spread * 0.34, sin(angle) * spread * 0.21),
            width: r * 2.1,
            height: r,
          ),
          brush..color = _tone(Color(i.isEven ? 0xFF425936 : 0xFF6C804A)),
        );
      }
    }
    _irrigationGate(canvas, p, view);
  }

  void _irrigationGate(
    Canvas canvas,
    _SceneryPalette p,
    _ErshuiPerspective view,
  ) {
    final dirt = Random(1839);
    final oxide = _tone(const Color(0xFF474038));
    final unit = min(view.size.width, view.size.height);
    const front = -0.045, back = 0.038;
    Offset project(double across, double depth, double height) =>
        view.at(across, depth - 0.012 * across, height);
    const lintel = 0.325, rim = 0.370;
    const concreteStains = [0xFF343B37, 0xFF747663, 0xFF555F3D, 0xFFB9B5A4];
    const rustStains = [0xFF252A29, 0xFF625249, 0xFF764E3F, 0xFF906656];

    void weatheredFace(
      List<Offset> corners,
      int light,
      int dark,
      List<int> stains,
    ) {
      final surface = Path()..addPolygon(corners, true);
      final bounds = surface.getBounds();
      final paint = Paint();
      canvas.drawPath(
        surface,
        paint
          ..shader = ui.Gradient.linear(bounds.topLeft, bounds.bottomRight, [
            _tone(Color(light)),
            _tone(Color(dark)),
          ]),
      );
      paint.shader = null;
      canvas.save();
      canvas.clipPath(surface);

      Offset onFace(double x, double y) => Offset.lerp(
        Offset.lerp(corners[0], corners[1], x)!,
        Offset.lerp(corners[3], corners[2], x)!,
        y,
      )!;

      for (var i = 0; i < 15; i++) {
        final x = dirt.nextDouble();
        final y = dirt.nextDouble();
        final span = 0.04 + dirt.nextDouble() * 0.10;
        final run = 0.10 + dirt.nextDouble() * 0.35;
        final patch = Path()
          ..addPolygon([
            onFace(x - span * 0.44, y),
            onFace(x + span * 0.30, y - run * 0.08),
            onFace(x + span * 0.61, y + run * 0.31),
            onFace(x + span * 0.32, y + run * 0.66),
            onFace(x + span * 0.08, y + run),
            onFace(x - span * 0.30, y + run * 0.62),
            onFace(x - span * 0.61, y + run * 0.27),
          ], true);
        canvas.drawPath(
          patch,
          paint..color = _tone(Color(stains[i % 3])).withValues(alpha: 0.31),
        );
      }

      final flecks = [for (final _ in stains) Path()];
      final area = bounds.width * bounds.height / (unit * unit);
      final count = (area * 3500).round().clamp(32, 520);
      for (var i = 0; i < count; i++) {
        final x = dirt.nextDouble(), y = dirt.nextDouble();
        final point = onFace(x, y);
        final r = unit * (0.0008 + 0.0045 * pow(dirt.nextDouble(), 2));
        final band = sin(x * 24 + y * 3) + cos(y * 17 - x * 8);
        final group = i % 5 == 0 ? 3 : (band > 0.65 ? 0 : (y > 0.72 ? 2 : 1));
        flecks[group].addPath(
          _stone(
            point,
            r,
            r * (0.74 + dirt.nextDouble() * 1.65),
            dirt,
            angular: true,
          ),
          Offset.zero,
        );
      }
      for (var i = 0; i < stains.length; i++) {
        canvas.drawPath(
          flecks[i],
          paint
            ..color = _tone(
              Color(stains[i]),
            ).withValues(alpha: i == 3 ? 0.58 : 0.72),
        );
      }
      canvas.restore();
    }

    void box(
      double left,
      double right,
      double low,
      double high, {
      required double zFront,
      required double zBack,
    }) {
      final frontLeft = project(left, zFront, low);
      final frontRight = project(right, zFront, low);
      final topLeft = project(left, zFront, high);
      final topRight = project(right, zFront, high);
      final backTopLeft = project(left, zBack, high);
      final backTopRight = project(right, zBack, high);
      final backBottomLeft = project(left, zBack, low);
      // The canal perspective exposes the left flank of every concrete block.
      weatheredFace(
        [backTopLeft, topLeft, frontLeft, backBottomLeft],
        0xFF65695F,
        0xFF3D433C,
        concreteStains,
      );
      weatheredFace(
        [backTopLeft, backTopRight, topRight, topLeft],
        0xFF929187,
        0xFF686D60,
        concreteStains,
      );
      weatheredFace(
        [topLeft, topRight, frontRight, frontLeft],
        0xFF777B71,
        0xFF50554B,
        concreteStains,
      );
    }

    const plateTop = 0.159, plateBottom = -0.011;
    const spindleDepth = (front + back) * 0.5;
    const plateZ = spindleDepth - 0.010, plateBack = spindleDepth + 0.010;
    const left = -0.94, right = 0.94;
    weatheredFace(
      [
        project(left, plateBack, plateTop),
        project(right, plateBack, plateTop),
        project(right, plateZ, plateTop),
        project(left, plateZ, plateTop),
      ],
      0xFF706051,
      0xFF493D36,
      rustStains,
    );
    weatheredFace(
      [
        project(left, plateZ, plateTop),
        project(right, plateZ, plateTop),
        project(right, plateZ, plateBottom),
        project(left, plateZ, plateBottom),
      ],
      0xFF514D46,
      0xFF302E29,
      rustStains,
    );
    final metal = Paint()
      ..color = oxide
      ..style = PaintingStyle.stroke
      ..strokeWidth = max(1.35, unit * 0.007);
    canvas.drawLine(
      project(left, plateZ, plateTop),
      project(right, plateZ, plateTop),
      metal,
    );
    canvas.drawLine(
      project(0, spindleDepth, plateTop - 0.014),
      project(0, spindleDepth, 0.498),
      metal,
    );
    canvas.drawPath(
      Path()..addPolygon([
        project(-0.042, plateZ, plateTop + 0.008),
        project(0.042, plateZ, plateTop + 0.008),
        project(0.036, plateZ, plateTop - 0.022),
        project(-0.036, plateZ, plateTop - 0.022),
      ], true),
      Paint()..color = _tone(const Color(0xFF685648)),
    );
    final thread = Paint()
      ..color = _tone(const Color(0xFF8A7762))
      ..strokeWidth = max(0.45, unit * 0.0015);
    for (var i = 0; i < 32; i++) {
      final y = plateTop + i * 0.0104;
      canvas.drawLine(
        project(-0.023, spindleDepth, y),
        project(0.023, spindleDepth, y + 0.003),
        thread,
      );
    }
    final wheel = Path();
    for (int i = 0; i <= 36; i++) {
      final angle = i * 2 * pi / 36;
      final point = project(
        cos(angle) * 0.43,
        spindleDepth + sin(angle) * 0.105,
        0.462,
      );
      if (i == 0) {
        wheel.moveTo(point.dx, point.dy);
      } else {
        wheel.lineTo(point.dx, point.dy);
      }
    }
    canvas.drawPath(wheel..close(), metal);
    canvas.drawLine(
      project(-0.4, spindleDepth, 0.462),
      project(0.4, spindleDepth, 0.462),
      metal,
    );

    // The left footing is visible. The right jamb bears on the canal lining
    // without a projecting block crossing the face of the gate.
    box(
      -1.31,
      -0.94,
      -0.046,
      0.008,
      zFront: front - 0.036,
      zBack: back + 0.042,
    );
    box(0.89, 1.24, -0.030, lintel, zFront: front, zBack: back);
    box(-1.24, -0.89, 0.005, lintel, zFront: front, zBack: back);
    // The narrow iron guides overlap the plate edges inside the concrete jambs.
    for (final side in [-1.0, 1.0]) {
      final inner = side * 0.853;
      final outer = side * 0.916;
      const guideTop = plateTop + 0.057;
      const faceDepth = plateZ - 0.008;
      final upper = project(inner, faceDepth, guideTop);
      final lower = project(inner, faceDepth, plateBottom);
      canvas.drawPath(
        Path()..addPolygon([
          upper,
          project(outer, faceDepth, guideTop),
          project(outer, faceDepth, plateBottom),
          lower,
        ], true),
        Paint()..color = _tone(const Color(0xFF4D4B40)),
      );
      canvas.drawLine(
        upper,
        lower,
        Paint()
          ..strokeWidth = max(0.65, unit * 0.0024)
          ..color = _tone(const Color(0xFF938B76)),
      );
    }
    box(-1.26, 1.25, lintel, rim, zFront: front - 0.012, zBack: back + 0.014);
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
    const horizon = 0.33;
    final sky = Rect.fromLTWH(0, 0, w, h * horizon);
    canvas.drawRect(sky, Paint()..shader = ui.Gradient.linear(
      sky.topCenter, sky.bottomCenter,
      [_tone(const Color(0xFF9EB5CC)), _tone(const Color(0xFFE0E6E3))],
    ));
    final haze = Paint()
      ..color = _tone(const Color(0xFFF1F1EB)).withValues(alpha: 0.56)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, min(w, h) * 0.016);
    for (final (x, y, width) in [
      (0.14, 0.087, 0.44), (0.58, 0.061, 0.43),
      (0.36, 0.15, 0.36), (0.81, 0.129, 0.32),
    ]) {
      canvas.drawOval(Rect.fromCenter(
        center: Offset(w * x, h * y), width: w * width, height: h * 0.026,
      ), haze);
    }
    final forest = Random(seed + 844);
    for (var layer = 0; layer < 3; layer++) {
      final ridge = Path()..moveTo(0, h * horizon);
      for (var i = 0; i <= 70; i++) {
        final x = i / 70;
        final height = 0.24 + layer * 0.024 - (0.14 - layer * 0.024) *
            exp(-pow((x - (0.49 + layer * 0.11)) / 0.24, 2)) +
            0.023 * sin(x * 19 + layer * 2) + 0.012 * forest.nextDouble();
        ridge.lineTo(w * x, h * horizon + min(h, w * 0.94) * (height - horizon));
      }
      ridge..lineTo(w, h * horizon)..close();
      final shade = [0xFF537485, 0xFF456959, 0xFF385B43][layer];
      canvas.drawPath(ridge, Paint()..color = _tone(Color(shade)));
      canvas.save();
      canvas.clipPath(ridge);
      final bounds = ridge.getBounds();
      final foliage = Paint();
      for (var i = 0; i < 1500; i++) {
        final point = Offset(forest.nextDouble() * w,
            bounds.top + bounds.height * forest.nextDouble());
        final r = min(w, h) * (0.001 + 0.008 * forest.nextDouble());
        canvas.drawOval(Rect.fromCenter(center: point, width: r * 2.2, height: r),
            foliage..color = _tone(Color(i.isEven ? 0xFF7B9466 : 0xFF284A3E))
                .withValues(alpha: 0.28));
      }
      canvas.restore();
    }
    double edge(double t) =>
        w * (0.769 + 0.088 * sin(pi * t) - 0.162 * t * t -
            0.032 * exp(-t / 0.038) +
            0.024 * exp(-pow((t - 0.085) / 0.040, 2)));
    double roadWidth(double t) => w * (0.008 + 0.46 * pow(t, 1.15));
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
      road.lineTo(edge(t) + roadWidth(t), yAt(t));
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
    final soilRandom = Random(seed + 907);
    final grit = Paint();
    for (var i = 0; i < 2300; i++) {
      final t = soilRandom.nextDouble();
      final x = soilRandom.nextDouble() * edge(t);
      final r = min(w, h) * (0.0008 + 0.007 * t * soilRandom.nextDouble());
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, yAt(t)), width: r * 2.5, height: r),
        grit..color = _tone(Color(i.isEven ? 0xFFB49174 : 0xFF544737))
            .withValues(alpha: 0.42),
      );
    }
    final foothills = Path()..moveTo(0, h * 0.321);
    for (var i = 1; i <= 52; i++) {
      final x = i / 52;
      foothills.lineTo(w * x, h * (0.320 + 0.010 * sin(x * 20) +
          0.009 * forest.nextDouble()));
    }
    foothills..lineTo(w, h * 0.351)..lineTo(0, h * 0.347)..close();
    canvas.drawPath(foothills, Paint()..color = _tone(const Color(0xFF536644)));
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
    final gravel = Paint();
    for (var i = 0; i < 1200; i++) {
      final t = rng.nextDouble();
      final x = edge(t) + roadWidth(t) * rng.nextDouble();
      final radius = min(w, h) * (0.0006 + t * rng.nextDouble() * 0.0033);
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, yAt(t)), width: radius * 2, height: radius),
        gravel..color = _tone(Color(i.isEven ? 0xFFB8B5AD : 0xFF575951))
            .withValues(alpha: 0.44),
      );
    }

    if (wetGround) {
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

    final shoulderRandom = Random(seed + 538);
    final shoulderPaint = Paint();
    for (var i = 0; i < 290; i++) {
      final depth = shoulderRandom.nextDouble();
      final x = edge(depth) -
          w * (0.002 + depth * 0.027) * shoulderRandom.nextDouble();
      final root = Offset(x, yAt(depth));
      final unit = min(w, h);
      final length = unit * (0.0015 + 0.024 * depth) *
          (0.30 + shoulderRandom.nextDouble());
      final color = [0xFF4E633F, 0xFF7B8951, 0xFF9B9865][i % 3];
      canvas.drawOval(
        Rect.fromCenter(center: root, width: length * 0.85, height: length * 0.27),
        shoulderPaint..color = _tone(const Color(0xFF554C3F)),
      );
      if (i % 4 == 0) continue;
      for (var blade = -1; blade <= 1; blade++) {
        final tip = root.translate(length * blade * 0.66, -length);
        canvas.drawPath(
          Path()..moveTo(root.dx, root.dy)
            ..quadraticBezierTo(root.dx + length * blade * 0.11,
                root.dy - length * 0.72, tip.dx, tip.dy),
          shoulderPaint
            ..style = PaintingStyle.stroke
            ..strokeWidth = max(0.43, length * 0.12)
            ..color = _tone(Color(color)),
        );
      }
      shoulderPaint.style = PaintingStyle.fill;
    }

    // Low leaves frame the road where it bends away into the fields.
    final bananaLeaves = Paint();
    for (final (fraction, height) in [
      (0.63, 0.051), (0.669, 0.063), (0.707, 0.048), (0.738, 0.037),
      (0.858, 0.043), (0.90, 0.054),
    ]) {
      final root = Offset(w * fraction, yAt(0.031));
      final length = min(w, h) * height;
      final crown = root.translate(length * 0.07, -length);
      canvas.drawLine(root, crown, bananaLeaves
        ..strokeWidth = max(0.7, length * 0.07)
        ..color = _tone(const Color(0xFF667752)));
      for (var leaf = -3; leaf <= 3; leaf++) {
        final tip = crown.translate(leaf * length * 0.31,
            -length * (0.63 - leaf.abs() * 0.28));
        final bend = Offset.lerp(crown, tip, 0.53)!;
        canvas.drawPath(
          Path()..moveTo(crown.dx, crown.dy)
            ..quadraticBezierTo(bend.dx, bend.dy - length * 0.29, tip.dx, tip.dy)
            ..quadraticBezierTo(bend.dx, bend.dy + length * 0.07, crown.dx, crown.dy)
            ..close(),
          bananaLeaves..color = _tone(Color(leaf.isEven ? 0xFF7D8C54 : 0xFF506C42)),
        );
      }
    }

    const shedDepth = 0.15;
    final shedScale = min(scale * 1.52, w * 0.00265);
    final shoulder = max(
      edge(shedDepth - 0.037) + roadWidth(shedDepth - 0.037),
      edge(shedDepth + 0.037) + roadWidth(shedDepth + 0.037),
    );
    _farmShed(canvas, p, Offset(shoulder + w * 0.024 + 49 * shedScale, yAt(shedDepth)), shedScale);

    const rows = 17;
    final roots = <(double, double, double, bool)>[];
    for (var row = 0; row < rows; row++) {
      final depth = 0.02 + 1.01 * pow((row + 0.4) / rows, 1.75);
      final spacing = scale * (13 + 77 * depth);
      for (double x = -spacing * 0.55; x < edge(depth) - spacing * 0.27; x += spacing) {
        final t = (depth + (rng.nextDouble() - 0.55) * (0.020 + depth * 0.066))
            .clamp(0.012, 1.06);
        final rootX = x + spacing * (0.11 + rng.nextDouble() * 0.59);
        if (rootX > edge(t) - spacing * 0.29) continue;
        final plantScale = min(w, h) * (0.00155 + 0.0158 * t) *
            (0.77 + rng.nextDouble() * 0.40);
        final bearsFruit = t > 0.33 && rng.nextDouble() < (t > 0.68 ? 0.27 : 0.135);
        roots.add((rootX, yAt(t), plantScale, bearsFruit));
      }
    }
    roots.add((w * 0.15, yAt(0.89), min(w, h) * 0.018, true));
    roots.sort((a, b) => a.$2.compareTo(b.$2));
    for (final (x, y, plantScale, bearsFruit) in roots) {
      final plant = _PineapplePlants()
        ..add(x, y, plantScale, rng, canFruit: bearsFruit, fruitChance: 1);
      plant.paint(canvas, _tone);
    }
  }

  void _farmShed(Canvas canvas, _SceneryPalette p, Offset base, double scale) {
    canvas.save();
    canvas.translate(base.dx, base.dy);
    canvas.scale(scale);
    // The road-facing side recedes toward the bend on the left.
    Offset at(double depth, double height) => Offset(
      -49 + depth * 105,
      -14 + depth * 25 - height * (0.49 + depth * 0.72),
    );
    final paint = Paint();
    void face(List<Offset> points, int color) {
      canvas.drawPath(Path()..addPolygon(points, true),
          paint..color = _tone(Color(color)));
    }

    const far = 0.03, near = 1.0, wallOffset = 13.0;
    Offset wall(double depth, double height) =>
        at(depth, height).translate(wallOffset, -2);

    face([at(far, 0), at(near, 0), wall(near, 0), wall(far, 0)], 0xFF626154);
    face([wall(far, 0), wall(near, 0), wall(near, 45), wall(far, 45)], 0xFFA39F8F);
    for (var i = 1; i < 25; i++) {
      final depth = i / 25;
      canvas.drawLine(wall(depth, 0), wall(depth, 44),
          paint..color = _tone(const Color(0xFF6E7165))..strokeWidth = 0.7);
    }
    face([wall(0.33, 0), wall(0.52, 0), wall(0.52, 26), wall(0.33, 26)], 0xFF454C46);
    face([wall(0.58, 12), wall(0.71, 12), wall(0.71, 24), wall(0.58, 24)], 0xFF59635F);

    face([
      wall(far, 43), wall(near, 43),
      wall(near, 58).translate(16, 0), wall(far, 58).translate(7, 0),
    ], 0xFF9B9C91);
    face([at(far, 30), at(near, 30), wall(near, 43), wall(far, 43)], 0xFF777C73);
    canvas.drawLine(at(far, 30), at(near, 30),
        paint..color = _tone(const Color(0xFF514F46))..strokeWidth = 1.5);
    for (final depth in [0.08, 0.27, 0.52, 0.80]) {
      canvas.drawLine(at(depth, 0), at(depth, 30),
          paint..color = _tone(const Color(0xFF62554A))..strokeWidth = 1 + depth);
    }
    final crates = at(0.66, 0);
    for (var i = 0; i < 3; i++) {
      final crate = Rect.fromLTWH(crates.dx + 2, crates.dy - 4.5 * (i + 1), 10, 4.1);
      canvas.drawRect(crate, paint..color = _tone(const Color(0xFFC39642)));
      canvas.drawLine(crate.topLeft, crate.topRight,
          paint..color = _tone(const Color(0xFF8B6B35))..strokeWidth = 0.6);
    }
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
        final canal = _ErshuiPerspective(size);
        if (point.dy <= canal.fieldTop) return;
        canvas.save();
        canvas.clipPath(canal.strip(-0.92, 0.92, canal.near, canal.far, -0.046));
        final left = canal.waterX(-0.82, point.dy);
        final right = canal.waterX(0.82, point.dy);
        final source = Offset(point.dx.clamp(left, right), point.dy);
        for (int i = 0; i < 4; i++) {
          final start = source.translate(
            u * (0.09 * progress + (i - 1.5) * 0.011),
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
    // Trace the annotated right edge in image coordinates, then derive the lane width.
    const laneStart = Offset(0.562, 0.455);
    const laneBend = Offset(0.449, 0.527);
    const laneReturn = Offset(0.534, 0.691);
    const laneEnd = Offset(0.706, 1.015);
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
        return bendX(laneStart.dx, 0.53, 0.443, laneBend.dx, t);
      }
      if (y <= laneReturn.dy) {
        final t = (y - laneBend.dy) / (laneReturn.dy - laneBend.dy);
        return bendX(laneBend.dx, 0.442, 0.512, laneReturn.dx, t);
      }
      final t = ((y - laneReturn.dy) / (laneEnd.dy - laneReturn.dy)).clamp(0.0, 1.0);
      return bendX(laneReturn.dx, 0.574, 0.566, laneEnd.dx, t);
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
      final width = left ? 0.463 * pow(t, 1.47) : 0.0;
      return Offset(w * (pathEdge(y) - width), h * y);
    }

    final lane = Path()
      ..addPolygon([
        for (int i = 0; i <= 60; i++) laneEdge(i / 60, left: false),
        for (int i = 60; i > 0; i--) laneEdge(i / 60, left: true),
      ], true);
    // Measured crown and visible toe samples from the 720 × 540 reference tracing.
    const steps = [
      (
        [Offset(221, 175), Offset(255, 183), Offset(288, 189), Offset(323, 198), Offset(353, 203), Offset(383, 211)],
        [Offset(221, 181), Offset(258, 190), Offset(292, 197), Offset(322, 204), Offset(352, 210), Offset(383, 214)],
      ),
      (
        [Offset(243, 192), Offset(274, 198), Offset(307, 208), Offset(344, 215), Offset(375, 223), Offset(410, 226)],
        [Offset(243, 200), Offset(292, 212), Offset(324, 219), Offset(357, 227), Offset(393, 231), Offset(410, 229)],
      ),
      (
        [Offset(268, 215), Offset(300, 218), Offset(339, 223), Offset(375, 231), Offset(410, 235), Offset(451, 245)],
        [Offset(268, 233), Offset(309, 241), Offset(345, 243), Offset(382, 244), Offset(423, 252), Offset(451, 249)],
      ),
      (
        [Offset(285, 258), Offset(316, 253), Offset(355, 253), Offset(387, 256), Offset(420, 264), Offset(463, 259), Offset(502, 255), Offset(551, 254), Offset(580, 264)],
        [Offset(285, 279), Offset(332, 278), Offset(371, 277), Offset(409, 284), Offset(447, 282), Offset(483, 278), Offset(524, 274), Offset(559, 273), Offset(580, 266)],
      ),
      (
        [Offset(615, 320), Offset(599, 303), Offset(575, 296), Offset(548, 303), Offset(519, 313), Offset(491, 324), Offset(471, 339), Offset(469, 351), Offset(486, 366), Offset(515, 379), Offset(551, 390), Offset(592, 404), Offset(636, 415), Offset(683, 425), Offset(719, 431)],
        [Offset(615, 325), Offset(599, 321), Offset(577, 320), Offset(551, 330), Offset(522, 343), Offset(499, 351), Offset(490, 362), Offset(501, 374), Offset(521, 385), Offset(539, 393), Offset(557, 400), Offset(599, 413), Offset(642, 425), Offset(689, 434), Offset(719, 440)],
      ),
    ];
    Offset screen(Offset point) => Offset(point.dx * w / 720, point.dy * h / 540);

    // The toe of the fourth wall is also the upstream edge of the lower paddy.
    final upstream = steps[3].$2.map(screen).toList();
    final lowerPaddy = Path()..moveTo(upstream.first.dx, upstream.first.dy);
    for (final point in upstream.skip(1)) {
      lowerPaddy.lineTo(point.dx, point.dy);
    }
    lowerPaddy
      ..quadraticBezierTo(w * 0.90, h * 0.523, w, h * 0.590)
      ..lineTo(w, h)
      ..lineTo(pathEdge(1) * w, h);
    final upstreamY = upstream.first.dy / h;
    for (int i = 40; i >= 0; i--) {
      final y = upstreamY + (1 - upstreamY) * i / 40;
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
    final waterTexture = Random(seed + 1107);
    final ripples = Path();
    final paddyBounds = lowerPaddy.getBounds();
    for (var i = 0; i < 360; i++) {
      final depth = waterTexture.nextDouble();
      final x = paddyBounds.left + paddyBounds.width * waterTexture.nextDouble();
      final y = paddyBounds.top + paddyBounds.height * depth;
      final length = min(w, h) * (0.002 + waterTexture.nextDouble() * 0.052 * depth);
      ripples
        ..moveTo(x, y)
        ..relativeQuadraticBezierTo(length * 0.56, -scale * 0.7, length, 0);
    }
    canvas.drawPath(ripples, paint
      ..style = PaintingStyle.stroke
      ..strokeWidth = max(0.45, scale * 0.9)
      ..color = Color.lerp(flooded, p.haze, 0.53)!.withValues(alpha: 0.6));
    final lowerRice = Path(), lowerReflection = Path();
    for (int row = 0; row < 18; row++) {
      final depth = row / 17;
      final base = upstreamY + (1.02 - upstreamY) * pow(depth, 1.62);
      final spacing = w * (0.011 + 0.030 * depth);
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

    Path ribbon(List<Offset> front, List<Offset> back) =>
        Path()..addPolygon([...front, ...back.reversed], true);

    for (int tier = 0; tier < steps.length; tier++) {
      final (crown, toe) = steps[tier];
      final top = crown.map(screen).toList();
      final bottom = toe.map(screen).toList();
      final isBend = tier == steps.length - 1;
      final wall = ribbon(top, bottom);
      if (!isBend) {
        final previousToe = tier > 0 ? steps[tier - 1].$2.map(screen).toList() : <Offset>[];
        final upperEdge = [
          for (final p in top)
            Offset(
              p.dx,
              previousToe.isEmpty
                  ? p.dy - h * 0.014
                  : _shimenTerraceBack(previousToe, p, h),
            ),
        ];
        final field = ribbon(upperEdge, top);
        final bounds = field.getBounds();
        canvas.drawPath(
          field,
          paint..shader = ui.Gradient.linear(
            bounds.topCenter, bounds.bottomCenter,
            [
              Color.lerp(flooded, p.land, 0.47)!,
              Color.lerp(p.land, p.tree, 0.17)!,
            ],
          ),
        );
        paint.shader = null;
        canvas.save();
        canvas.clipPath(field);
        final stems = Path();
        for (int i = 0; i < 180; i++) {
          final root = Offset(
            bounds.left + rng.nextDouble() * bounds.width,
            bounds.top + rng.nextDouble() * bounds.height,
          );
          stems
            ..moveTo(root.dx, root.dy)
            ..relativeLineTo(scale * 1.1, -scale * (1.5 + rng.nextDouble() * 2.3));
        }
        canvas.drawPath(
          stems,
          paint
            ..style = PaintingStyle.stroke
            ..strokeWidth = max(0.5, scale * 0.72)
            ..color = Color.lerp(p.land, p.tree, 0.38)!,
        );
        paint.style = PaintingStyle.fill;
        canvas.restore();
      }

      if (isBend) {
        // The raised rice bed and retaining face share the same crown contour.
        final raisedPaddy = Path()..addPolygon([
          ...top,
          Offset(w, top.last.dy),
          Offset(w, h * 0.568),
          Offset(w * 0.91, h * 0.553),
        ], true);
        canvas.drawPath(
          raisedPaddy,
          Paint()..shader = ui.Gradient.linear(
            Offset(w, h * 0.56), Offset(w * 0.68, h * 0.78),
            [Color.lerp(p.land, flooded, 0.58)!, Color.lerp(p.land, flooded, 0.77)!],
          ),
        );
        canvas.save();
        canvas.clipPath(raisedPaddy);
        final rice = Path();
        for (var row = 0; row < 14; row++) {
          final depth = row / 13;
          for (double x = w * 0.64; x < w; x += w * (0.016 + depth * 0.018)) {
            final root = Offset(x + rng.nextDouble() * scale * 3,
                h * (0.55 + depth * 0.26) + (w - x) * 0.032);
            final blade = scale * (2.1 + depth * 9.5);
            rice..moveTo(root.dx - blade * 0.26, root.dy - blade * 0.64)
              ..quadraticBezierTo(root.dx, root.dy - blade * 0.2, root.dx, root.dy)
              ..relativeQuadraticBezierTo(0, -blade * 0.65, blade * 0.37, -blade);
          }
        }
        canvas.drawPath(rice, Paint()
          ..color = Color.lerp(p.tree, p.land, 0.24)!
          ..style = PaintingStyle.stroke
          ..strokeWidth = max(0.45, scale * 1.1));
        canvas.restore();
      }

      canvas.drawPath(
        wall,
        paint..color = Color.lerp(p.darkLand, p.tree, isBend ? 0.31 : 0.18)!,
      );
      canvas.save();
      canvas.clipPath(wall);
      for (int segment = 0; segment < top.length - 1; segment++) {
        final a = top[segment], b = top[segment + 1];
        final c = bottom[segment], d = bottom[segment + 1];
        final across = max(1, (a - b).distance ~/ (scale * 5));
        final courses = ((a - c).distance / (scale * 5.0)).round().clamp(2, 9);
        for (int i = 0; i < across; i++) {
          for (int row = 0; row < courses; row++) {
            final t = (i + (row.isEven ? 0.23 : 0.73)) / across;
            final lip = Offset.lerp(a, b, t)!;
            final base = Offset.lerp(c, d, t)!;
            final center = Offset.lerp(lip, base, (row + 0.38 + rng.nextDouble() * 0.28) / courses)!;
            final stone = _stone(center, scale * (1.45 + rng.nextDouble() * 2.65),
                (base - lip).distance * (0.31 + rng.nextDouble() * 0.27) / courses,
                rng, angular: true);
            final weathered = Color.lerp(p.darkLand, p.haze,
                0.12 + rng.nextDouble() * 0.32)!;
            canvas.drawPath(stone, paint..color = Color.lerp(
                weathered, p.tree, 0.13 + (row / courses) * 0.32)!);
          }
        }
      }
      canvas.restore();

      final lip = Path()..addPolygon(top, false);
      canvas.drawPath(
        lip,
        paint
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = scale * (isBend ? 1.6 : 1.1)
          ..color = Color.lerp(p.land, p.tree, 0.27)!,
      );
      final tufts = Path();
      final edge = lip.computeMetrics().first;
      for (double d = scale; d < edge.length; d += scale * (2.1 + rng.nextDouble() * 3.8)) {
        final root = edge.getTangentForOffset(d)!.position;
        final blade = scale * (1.4 + 4.8 * rng.nextDouble());
        tufts
          ..moveTo(root.dx - blade * 0.45, root.dy - blade * 0.46)
          ..quadraticBezierTo(root.dx - blade * 0.17, root.dy - blade * 0.21,
              root.dx, root.dy)
          ..relativeQuadraticBezierTo(blade * 0.10, -blade * 0.57, blade * 0.49, -blade);
      }
      canvas.drawPath(tufts, paint
        ..strokeWidth = max(0.42, scale * 0.85)
        ..color = Color.lerp(p.tree, p.accent, 0.33)!);
      paint.style = PaintingStyle.fill;
    }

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
          [0, 0.04, 0.16, 1],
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
      canvas.drawPath(
        wet,
        paint..color = (wetGround ? sheen : Color.lerp(concrete, p.darkLand, 0.27)!)
            .withValues(alpha: min(1.0, t * 2)),
      );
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
      ..cubicTo(w * 0.382, h * 0.45, w * 0.419, h * 0.59, w * 0.384, h * 0.705)
      ..cubicTo(w * 0.361, h * 0.81, w * 0.302, h * 0.947, w * 0.241, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(wall, paint..color = _tone(const Color(0xFF535950)));
    canvas.save();
    canvas.clipPath(wall);
    final stoneRandom = Random(seed + 8189);
    Offset wallPoint(double x, double course) {
      final recession = (x / 0.42).clamp(0.0, 1.0);
      final aspectCorrection = min(1.0, w * 1.08 / h);
      final height = (0.090 - 0.038 * recession) * aspectCorrection;
      final line = 0.342 + recession * 0.047 + course * height;
      final warp = height * 0.13 * sin(x * 47 + course * 1.37);
      return Offset(w * x, h * (line + warp));
    }

    final stoneCourses = max(16, (16 * h / (w * 1.08)).ceil());
    for (int row = 0; row < stoneCourses; row++) {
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
        final moss = Path();
        for (var patch = 0; patch < 7; patch++) {
          final x = bounds.left + bounds.width * stoneRandom.nextDouble();
          final y = bounds.bottom - bounds.height * stoneRandom.nextDouble() * 0.65;
          final radius = min(w, h) * (0.002 + stoneRandom.nextDouble() * 0.009);
          moss.addPath(_stone(Offset(x, y), radius, radius * 0.62, stoneRandom), Offset.zero);
        }
        canvas.drawPath(moss, paint
          ..color = Color.lerp(p.tree, p.accent, 0.33)!.withValues(alpha: 0.54));
        final fractures = Path();
        for (var crack = 0; crack < 3; crack++) {
          final start = Offset(
            bounds.left + bounds.width * stoneRandom.nextDouble(),
            bounds.top + bounds.height * stoneRandom.nextDouble(),
          );
          fractures
            ..moveTo(start.dx, start.dy)
            ..relativeLineTo(bounds.width * 0.11, bounds.height * 0.05)
            ..relativeLineTo(bounds.width * 0.19, -bounds.height * 0.03);
        }
        canvas.drawPath(
          fractures,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = max(0.45, scale * 0.78)
            ..color = Color.lerp(base, p.darkLand, 0.72)!.withValues(alpha: 0.77),
        );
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

    // Ferns at the stone foot and the paddy lip overlap the concrete edges.
    final ferns = Random(seed + 643);
    final fronds = Paint();
    for (var clump = 0; clump < 26; clump++) {
      final depth = 0.25 + 0.77 * ferns.nextDouble();
      final bank = laneEdge(depth, left: clump.isEven);
      final foot = bank.translate(
        scale * (clump.isEven ? -3.0 : 5.0) * ferns.nextDouble(), 0);
      final length = min(w, h) * (0.009 + 0.049 * depth * depth) *
          (0.56 + ferns.nextDouble() * 0.52);
      for (var leaf = -2; leaf <= 2; leaf++) {
        final tip = foot.translate(length * leaf * 0.40, -length * (1 - leaf.abs() * 0.14));
        final control = foot.translate(length * leaf * 0.12, -length * 0.63);
        canvas.drawPath(
          Path()
            ..moveTo(foot.dx, foot.dy)
            ..quadraticBezierTo(control.dx, control.dy, tip.dx, tip.dy),
          fronds
            ..style = PaintingStyle.stroke
            ..strokeWidth = max(0.38, length * 0.039)
            ..color = Color.lerp(p.tree, p.accent, 0.49)!,
        );
        fronds.style = PaintingStyle.fill;
        for (var leaflet = 1; leaflet <= 6; leaflet++) {
          final t = leaflet / 7;
          final middle = _quad(foot, control, tip, t);
          final span = length * (0.22 - t * 0.15);
          for (final side in [-1, 1]) {
            final end = middle.translate(side * span, -span * 0.43);
            canvas.drawPath(
              Path()
                ..moveTo(middle.dx, middle.dy)
                ..quadraticBezierTo(middle.dx + side * span * 0.4,
                    middle.dy - span * 0.6, end.dx, end.dy)
                ..quadraticBezierTo(middle.dx + side * span * 0.6,
                    middle.dy + span * 0.12, middle.dx, middle.dy)
                ..close(),
              fronds..color = Color.lerp(p.tree, p.accent, 0.30 + t * 0.35)!,
            );
          }
        }
      }
    }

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

  double _shimenTerraceBack(List<Offset> uphill, Offset point, double height) {
    for (int i = 1; i < uphill.length; i++) {
      if (point.dx > uphill[i].dx) continue;
      final a = uphill[i - 1], b = uphill[i];
      final t = ((point.dx - a.dx) / (b.dx - a.dx)).clamp(0.0, 1.0);
      return min(point.dy - height * 0.006, ui.lerpDouble(a.dy, b.dy, t)!);
    }
    return point.dy - height * 0.016;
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

}

/// Level ground and water share the horizon; only their elevations differ.
class _ErshuiPerspective {
  const _ErshuiPerspective(this.size);

  final Size size;

  double get _planeHeight => min(size.height, size.width * 1.04);
  double get _horizon => size.height * 0.276 + (size.height - _planeHeight) * 0.20;
  double get far => 6.2;
  double get near => (_planeHeight * 0.548 / (size.height - _horizon) - 1.18)
      .clamp(-0.83, -0.27);
  double get fieldTop => at(0, far).dy - size.height * 0.008;

  Offset at(double across, double forward, [double elevation = 0]) {
    final crossDepth = across * 0.026;
    final depth = 1 + forward + crossDepth;
    final bend = ((forward - 1.7) / (far - 1.7)).clamp(0.0, 1.0);
    final shift = 0.54 * bend * bend;
    return Offset(
      size.width * (0.543 + crossDepth * 4.6 + forward * 0.025 - shift) / depth,
      _horizon + _planeHeight * (0.548 - elevation) / depth,
    );
  }

  double waterX(double across, double y) {
    const waterLevel = -0.046;
    final depth = _planeHeight * (0.548 - waterLevel) / (y - _horizon);
    return at(across, depth - 1 - across * 0.026, waterLevel).dx;
  }

  Path strip(
    double left,
    double right,
    double near,
    double far, [
    double elevation = 0,
  ]) => _ribbon(
    near,
    far,
    (z) => at(left, z, elevation),
    (z) => at(right, z, elevation),
  );

  Path lining(double across, double waterLevel, double height) => _ribbon(
    near,
    far,
    (z) => at(across, z, height),
    (z) => at(across, z, waterLevel),
  );

  Path _ribbon(
    double start,
    double end,
    Offset Function(double) firstEdge,
    Offset Function(double) secondEdge,
  ) {
    const segments = 38;
    double depth(int i) => start + (end - start) * i / segments;
    return Path()..addPolygon([
      for (var i = 0; i <= segments; i++) firstEdge(depth(i)),
      for (var i = segments; i >= 0; i--) secondEdge(depth(i)),
    ], true);
  }
}
