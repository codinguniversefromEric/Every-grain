import 'dart:math';

import 'package:flutter/widgets.dart';

/// An illustrated study of the lane beneath Lukang's Shiyi Building.
class LukangLane extends StatefulWidget {
  const LukangLane({
    super.key,
    this.interactive = false,
    this.fit = BoxFit.contain,
    this.portraitFraming = false,
  });

  final bool interactive;
  final BoxFit fit;
  final bool portraitFraming;

  @override
  State<LukangLane> createState() => _LukangLaneState();
}

class _LukangLaneState extends State<LukangLane> {
  bool _lampOn = false;

  void _toggleLamp() => setState(() => _lampOn = !_lampOn);

  @override
  Widget build(BuildContext context) {
    final sceneWidth = widget.portraitFraming ? 680.0 : 960.0;
    return FittedBox(
      fit: widget.fit,
      clipBehavior: Clip.hardEdge,
      child: SizedBox(
        width: sceneWidth,
        height: 540,
        child: Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(painter: _LukangLanePainter(lampOn: _lampOn)),
            if (widget.interactive)
              Positioned(
                left: sceneWidth * 0.646 - 27,
                top: 139,
                width: 54,
                height: 54,
                child: Semantics(
                  button: true,
                  toggled: _lampOn,
                  label: '切換門燈',
                  onTap: _toggleLamp,
                  child: GestureDetector(
                    excludeFromSemantics: true,
                    behavior: HitTestBehavior.opaque,
                    onTap: _toggleLamp,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _LukangLanePainter extends CustomPainter {
  const _LukangLanePainter({required this.lampOn});

  final bool lampOn;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final bounds = Offset.zero & size;
    final paint = Paint();
    final rng = Random(1947);
    // One level camera for the lane floor and right-hand street frontage.
    const horizon = 0.672;
    const eyeHeight = 0.223;
    const wallX = 0.37;
    const wallHeight = 0.80;
    Offset project(double x, double elevation, double depth) => Offset(
      w * (0.35 + x / depth),
      h * (horizon + (eyeHeight - elevation) / depth),
    );
    Offset point(double x, double y) => Offset(w * x, h * y);
    Path polygon(List<Offset> points) => Path()..addPolygon(points, true);

    void plane(List<Offset> points, Color color) {
      canvas.drawPath(polygon(points), paint..color = color);
    }

    void masonry(
      Offset topLeft,
      Offset topRight,
      Offset bottomRight,
      Offset bottomLeft, {
      required Color mortar,
      required Color brick,
      required int courses,
      required int columns,
      bool paving = false,
      Offset Function(double, double)? projection,
    }) {
      Offset at(double x, double y) {
        if (projection != null) return projection(x, y);
        final depth = y;
        final a = Offset.lerp(topLeft, bottomLeft, depth)!;
        final b = Offset.lerp(topRight, bottomRight, depth)!;
        return Offset.lerp(a, b, x)!;
      }

      final shape = polygon([topLeft, topRight, bottomRight, bottomLeft]);
      canvas.drawPath(shape, paint..color = mortar);
      canvas.save();
      canvas.clipPath(shape);
      for (int row = 0; row < courses; row++) {
        final y = row / courses;
        final end = (row + 0.94) / courses;
        for (int column = -1; column <= columns; column++) {
          final x = (column + (row.isOdd ? 0.5 : 0)) / columns;
          final right = x + 0.95 / columns;
          final tone = Color.lerp(
            brick,
            (paving && x > 0.45) || rng.nextBool()
                ? const Color(0xFFE4B093)
                : const Color(0xFF443432),
            rng.nextDouble() * (paving ? 0.20 : 0.18),
          )!;
          plane([at(x, y), at(right, y), at(right, end), at(x, end)], tone);
        }
      }
      canvas.restore();
    }

    canvas.drawRect(
      bounds,
      paint
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFE5E6DB), Color(0xFFF5E7CE)],
        ).createShader(bounds),
    );
    paint.shader = null;

    // Where the passage bends, a small sunlit return remains visible beyond the bridge.
    plane([
      point(0.368, 0.40),
      point(0.423, 0.48),
      point(0.425, 0.676),
      point(0.368, 0.69),
    ], const Color(0xFFAB9680));
    masonry(
      point(0.369, 0.552),
      point(0.403, 0.566),
      point(0.403, 0.679),
      point(0.366, 0.688),
      mortar: const Color(0xFF806656),
      brick: const Color(0xFFB28D71),
      courses: 17,
      columns: 3,
    );
    const floorFar = 7.4, floorNear = 0.62;
    Offset pavingPoint(double across, double towardCamera) => project(
      -0.085 + 1.14 * across,
      0,
      floorFar + (floorNear - floorFar) * towardCamera,
    );
    // The old side passage continues beyond the tessellated foreground floor.
    plane([
      point(0.359, 0.676),
      point(0.433, 0.671),
      project(0.50, 0, floorFar),
      project(-0.085, 0, floorFar),
    ], const Color(0xFF9B8070));
    masonry(
      pavingPoint(0, 0),
      pavingPoint(1, 0),
      pavingPoint(1, 1),
      pavingPoint(0, 1),
      mortar: const Color(0xFF655653),
      brick: const Color(0xFF946356),
      courses: 58,
      columns: 14,
      paving: true,
      projection: pavingPoint,
    );

    // A recessed wall closes the distant turn, leaving a narrow strip of daylight.
    plane([
      point(0.408, 0.472),
      point(0.435, 0.437),
      point(0.447, 0.662),
      point(0.416, 0.672),
    ], const Color(0xFFC3A68C));
    plane([
      point(0.421, 0.512),
      point(0.435, 0.491),
      point(0.439, 0.655),
      point(0.427, 0.666),
    ], const Color(0xFF816F63));
    plane([
      point(0.440, 0.431),
      point(0.515, 0.301),
      point(0.489, 0.754),
      point(0.444, 0.673),
    ], const Color(0xFF625B52));
    plane([
      point(0.440, 0.594),
      point(0.479, 0.588),
      point(0.481, 0.712),
      point(0.444, 0.673),
    ], const Color(0xFF554B41));

    // The bridge is supported by the side walls; the ceiling and wall bases are distinct planes.
    masonry(
      point(0.374, 0.175),
      point(0.558, 0.205),
      point(0.555, 0.298),
      point(0.374, 0.273),
      mortar: const Color(0xFF5E473C),
      brick: const Color(0xFF975C48),
      courses: 9,
      columns: 16,
    );
    for (int tile = 0; tile < 5; tile++) {
      final x = 0.400 + tile * 0.026;
      final y = 0.214 + tile * 0.0041;
      plane([
        point(x, y),
        point(x + 0.022, y + 0.003),
        point(x + 0.022, y + 0.026),
        point(x, y + 0.022),
      ], const Color(0xFF456356));
      for (int hole = 0; hole < 4; hole++) {
        final center = point(
          x + 0.006 + (hole % 2) * 0.010,
          y + 0.007 + (hole ~/ 2) * 0.010,
        );
        plane([
          center.translate(-2.3, 0),
          center.translate(0, -2.8),
          center.translate(2.3, 0),
          center.translate(0, 2.8),
        ], const Color(0xFFC3C6AB));
      }
    }
    plane([
      point(0.376, 0.270),
      point(0.555, 0.293),
      point(0.545, 0.334),
      point(0.375, 0.314),
    ], const Color(0xFF9E8B74));
    plane([
      point(0.375, 0.314),
      point(0.545, 0.334),
      point(0.442, 0.455),
      point(0.378, 0.438),
    ], const Color(0xFF413832));
    for (int beam = 1; beam <= 6; beam++) {
      final t = beam / 7;
      final left = Offset.lerp(point(0.375, 0.315), point(0.378, 0.438), t)!;
      final right = Offset.lerp(point(0.545, 0.335), point(0.442, 0.455), t)!;
      canvas.drawLine(
        left,
        right,
        paint
          ..color = const Color(0xFF695244)
          ..strokeWidth = 7 - t * 4,
      );
    }

    // The exposed left plaster face and the stepped brick facade meet the paving.
    final plaster = polygon([
      point(0, 0),
      point(0.376, 0),
      point(0.380, 0.421),
      point(0.365, 0.817),
      point(0.332, 1),
      point(0, 1),
    ]);
    canvas.drawPath(
      plaster,
      paint
        ..shader = const LinearGradient(
          colors: [Color(0xFFAB8E73), Color(0xFF7C6656), Color(0xFFAE8C6D)],
        ).createShader(Rect.fromLTWH(0, 0, w * 0.38, h)),
    );
    paint.shader = null;
    canvas.save();
    canvas.clipPath(plaster);
    for (int i = 0; i < 225; i++) {
      final x = rng.nextDouble() * 0.38;
      final y = rng.nextDouble();
      final width = 1.5 + rng.nextDouble() * rng.nextDouble() * (23 - x * 41);
      final center = point(x, y);
      canvas.drawOval(
        Rect.fromCenter(
          center: center,
          width: width,
          height: width * (0.17 + rng.nextDouble() * 1.7),
        ),
        paint
          ..color =
              (i.isEven ? const Color(0xFF624F40) : const Color(0xFFF3CF9F))
                  .withValues(alpha: 0.065 + rng.nextDouble() * 0.12),
      );
    }
    canvas.restore();

    final eaveInside = point(0.548, 0.224);
    final eaveOutside = point(0.597, 0.211);
    final roofNearInside = point(0.642, -0.02);
    final roofNearOutside = point(0.733, -0.02);
    final upperWall = polygon([
      point(0.508, 0.198),
      eaveInside,
      roofNearInside,
      roofNearOutside,
      point(0.711, 0.168),
      point(0.643, 0.852),
      point(0.461, 0.741),
    ]);
    canvas.drawPath(
      upperWall,
      paint
        ..color = const Color(0xFFFFFFFF)
        ..shader = const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [Color(0xFF918778), Color(0xFF645E55), Color(0xFF58514A)],
        ).createShader(Rect.fromLTRB(w * 0.46, 0, w * 0.72, h * 0.76)),
    );
    paint.shader = null;
    canvas.save();
    canvas.clipPath(upperWall);
    final plasterRandom = Random(1702);
    for (int patch = 0; patch < 50; patch++) {
      final center = point(
        0.474 + plasterRandom.nextDouble() * 0.244,
        0.055 + plasterRandom.nextDouble() * 0.638,
      );
      final radius = 1 + plasterRandom.nextDouble() * 10;
      canvas.drawOval(
        Rect.fromCenter(center: center, width: radius, height: radius * 1.6),
        paint
          ..color =
              (patch.isEven ? const Color(0xFFB3A695) : const Color(0xFF4B443C))
                  .withValues(alpha: 0.075 + plasterRandom.nextDouble() * 0.09),
      );
    }
    canvas.restore();

    // A roof plane caps the plaster instead of leaving an exposed diagonal sheet.
    plane([
      eaveInside,
      eaveOutside,
      roofNearOutside,
      roofNearInside,
    ], const Color(0xFF4B3D34));
    for (int rafter = 1; rafter <= 8; rafter++) {
      final depth = rafter / 9;
      canvas.drawLine(
        Offset.lerp(eaveInside, roofNearInside, depth)!,
        Offset.lerp(eaveOutside, roofNearOutside, depth)!,
        paint
          ..color = const Color(0xFF79604C)
          ..strokeWidth = 1.7 + depth * 1.4,
      );
    }
    canvas.drawLine(
      eaveOutside,
      roofNearOutside,
      paint
        ..color = const Color(0xFF65594A)
        ..strokeWidth = 5,
    );
    final wallJoint = Path()
      ..moveTo(w * 0.531, h * 0.208)
      ..lineTo(w * 0.519, h * 0.242)
      ..lineTo(w * 0.501, h * 0.441);
    canvas.save();
    canvas.clipPath(upperWall);
    canvas.drawPath(
      wallJoint,
      paint
        ..color = const Color(0x456E5141)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    paint.style = PaintingStyle.fill;
    canvas.restore();

    void facade(
      double far,
      double near,
      Color mortar,
      Color brick,
      int columns,
    ) {
      Offset surface(double along, double down) =>
          project(wallX, wallHeight * (1 - down), far + (near - far) * along);
      masonry(
        surface(0, 0),
        surface(1, 0),
        surface(1, 1),
        surface(0, 1),
        mortar: mortar,
        brick: brick,
        courses: 25,
        columns: columns,
        projection: surface,
      );
    }

    facade(2.75, 1, const Color(0xFF71584A), const Color(0xFFAA624C), 13);
    // Beyond the doorway corner the wall turns away across the lane.
    const returnHeight = 1.22;
    Offset returnPoint(double along, double elevation, [double outset = 0]) =>
        project(wallX + 0.68 * along, elevation, 1 + 0.45 * along - outset);
    Offset returnSurface(double along, double down) =>
        returnPoint(along, returnHeight * (1 - down));
    masonry(
      returnSurface(0, 0),
      returnSurface(1, 0),
      returnSurface(1, 1),
      returnSurface(0, 1),
      mortar: const Color(0xFF92715B),
      brick: const Color(0xFFBA795E),
      courses: 36,
      columns: 14,
      projection: returnSurface,
    );
    plane([
      project(wallX, 0.028, 2.75),
      project(wallX, 0.028, 1),
      project(wallX, 0, 1),
      project(wallX, 0, 2.75),
    ], const Color(0xFF735A4A));
    plane([
      returnPoint(0, 0.028),
      returnPoint(1, 0.028),
      returnPoint(1, 0),
      returnPoint(0, 0),
    ], const Color(0xFF92715B));

    const doorFar = 1.47, doorNear = 1.02;
    const sillHeight = 0.034, lintelHeight = 0.568;
    const jambFace = wallX - 0.022, doorBack = wallX + 0.063;
    List<Offset> opening(
      double x,
      double top,
      double bottom,
      double far,
      double near,
    ) => [
      project(x, top, far),
      project(x, top, near),
      project(x, bottom, near),
      project(x, bottom, far),
    ];

    final aperture = opening(
      jambFace,
      lintelHeight,
      sillHeight,
      doorFar,
      doorNear,
    );
    final recessedDoor = opening(
      doorBack,
      lintelHeight,
      sillHeight,
      doorFar,
      doorNear,
    );
    final casing = opening(
      jambFace,
      lintelHeight + 0.050,
      0,
      doorFar + 0.036,
      doorNear - 0.050,
    );
    canvas.drawPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addPolygon(casing, true)
        ..addPolygon(aperture, true),
      paint..color = const Color(0xFFB57758),
    );
    canvas.save();
    canvas.clipPath(polygon(aperture));
    plane(aperture, const Color(0xFF342D2A));
    plane(recessedDoor, const Color(0xFF292421));
    plane([
      aperture[0],
      recessedDoor[0],
      recessedDoor[3],
      aperture[3],
    ], const Color(0xFF705044));
    plane([
      aperture[0],
      aperture[1],
      recessedDoor[1],
      recessedDoor[0],
    ], const Color(0xFF865E48));
    canvas.restore();
    final thresholdFrontFar = project(wallX - 0.062, sillHeight, doorFar);
    final thresholdFrontNear = project(wallX - 0.062, sillHeight, doorNear);
    plane([
      thresholdFrontFar,
      thresholdFrontNear,
      aperture[2],
      aperture[3],
    ], const Color(0xFFC3A78B));
    plane([
      thresholdFrontFar,
      thresholdFrontNear,
      project(wallX - 0.062, 0, doorNear),
      project(wallX - 0.062, 0, doorFar),
    ], const Color(0xFF806B59));
    plane([
      casing[0],
      casing[1],
      aperture[1],
      aperture[0],
    ], const Color(0xFFD8AA89));
    plane([
      point(0.481, 0.472),
      point(0.605, 0.337),
      point(0.607, 0.369),
      point(0.455, 0.510),
    ], const Color(0xFF533B31));
    // The timber case and its hood sit on the turned face of the building.
    const windowLeft = 0.074, windowRight = 0.218;
    const windowTop = 0.606, windowBottom = 0.392;
    const caseDepth = 0.033;
    List<Offset> windowFace(double inset, double top, double bottom) => [
      returnPoint(windowLeft, top, inset),
      returnPoint(windowRight, top, inset),
      returnPoint(windowRight, bottom, inset),
      returnPoint(windowLeft, bottom, inset),
    ];
    final back = windowFace(0, windowTop, windowBottom);
    final boxFace = windowFace(caseDepth, windowTop, windowBottom);
    plane([
      returnPoint(windowLeft, windowTop - 0.025),
      returnPoint(windowRight + 0.026, windowTop - 0.066),
      returnPoint(windowRight + 0.041, windowBottom - 0.070),
      returnPoint(windowLeft, windowBottom),
    ], const Color(0x6037221D));
    plane([back[0], boxFace[0], boxFace[3], back[3]], const Color(0xFF725045));
    plane([back[3], boxFace[3], boxFace[2], back[2]], const Color(0xFFAF795E));
    plane(boxFace, const Color(0xFF614237));
    plane([
      returnPoint(windowLeft + 0.012, windowTop - 0.027, caseDepth),
      returnPoint(windowRight - 0.012, windowTop - 0.027, caseDepth),
      returnPoint(windowRight - 0.012, windowBottom + 0.023, caseDepth),
      returnPoint(windowLeft + 0.012, windowBottom + 0.023, caseDepth),
    ], const Color(0xFF42322C));
    for (int bar = 1; bar < 5; bar++) {
      final x = windowLeft + (windowRight - windowLeft) * bar / 5;
      canvas.drawLine(
        returnPoint(x, windowTop - 0.026, caseDepth + 0.001),
        returnPoint(x, windowBottom + 0.019, caseDepth + 0.001),
        paint
          ..color = const Color(0xFF9C6C56)
          ..strokeWidth = 2.4,
      );
    }
    final hoodLeft = returnPoint(windowLeft - 0.015, windowTop + 0.002, 0.067);
    final hoodRight = returnPoint(
      windowRight + 0.018,
      windowTop + 0.002,
      0.067,
    );
    plane([
      returnPoint(windowLeft - 0.015, windowTop + 0.058),
      returnPoint(windowRight + 0.018, windowTop + 0.058),
      hoodRight,
      hoodLeft,
    ], const Color(0xFF665042));
    plane([
      hoodLeft,
      hoodRight,
      hoodRight.translate(0, 2.8),
      hoodLeft.translate(0, 2.8),
    ], const Color(0xFF47362C));

    // The smaller awning covers a noticeboard and is braced back to the facade.
    final notice = [
      point(0.494, 0.552),
      point(0.591, 0.455),
      point(0.592, 0.708),
      point(0.490, 0.689),
    ];
    plane(notice, const Color(0xFF47362F));
    plane([
      point(0.501, 0.557),
      point(0.583, 0.476),
      point(0.585, 0.695),
      point(0.500, 0.678),
    ], const Color(0xFF7B6353));
    plane([
      point(0.510, 0.576),
      point(0.548, 0.549),
      point(0.547, 0.659),
      point(0.509, 0.663),
    ], const Color(0xFFB6A189));
    plane([
      point(0.553, 0.527),
      point(0.575, 0.509),
      point(0.576, 0.662),
      point(0.554, 0.664),
    ], const Color(0xFF99816C));
    plane([
      point(0.454, 0.510),
      point(0.605, 0.352),
      point(0.606, 0.390),
      point(0.462, 0.524),
    ], const Color(0xFF594037));
    final timber = Paint()
      ..strokeWidth = 3.5
      ..color = const Color(0xFF604236);
    for (final (base, outer) in [
      (point(0.501, 0.565), point(0.471, 0.506)),
      (point(0.589, 0.488), point(0.559, 0.407)),
    ]) {
      canvas.drawLine(base, outer, timber);
      canvas.drawLine(outer, base.translate(12, -33), timber);
    }

    final drainpipe = Path()
      ..moveTo(w * 0.577, h * 0.211)
      ..lineTo(w * 0.573, h * 0.252)
      ..quadraticBezierTo(w * 0.572, h * 0.261, w * 0.566, h * 0.260)
      ..lineTo(w * 0.496, h * 0.252)
      ..quadraticBezierTo(w * 0.489, h * 0.25, w * 0.489, h * 0.270)
      ..lineTo(w * 0.469, h * 0.726)
      ..quadraticBezierTo(w * 0.468, h * 0.742, w * 0.473, h * 0.743);
    canvas.drawPath(
      drainpipe.shift(const Offset(1.8, 1)),
      paint
        ..color = const Color(0xFF493E35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawPath(
      drainpipe,
      paint
        ..color = const Color(0xFF9A9080)
        ..strokeWidth = 3,
    );
    paint.style = PaintingStyle.fill;

    for (final y in [0.325, 0.435, 0.546, 0.663]) {
      final x = 0.489 + (0.469 - 0.489) * (y - 0.270) / (0.726 - 0.270);
      canvas.drawLine(
        point(x - 0.005, y),
        point(x + 0.005, y - 0.002),
        paint
          ..color = const Color(0xFF605448)
          ..strokeWidth = 2.3,
      );
    }
    canvas.drawOval(
      Rect.fromCenter(center: point(0.473, 0.743), width: 4, height: 2.6),
      paint..color = const Color(0xFF423830),
    );

    // The cables leave a junction under the crossing and follow the eave.
    final crossingAnchor = point(0.423, 0.345);
    final eaveAnchor = point(0.626, 0.066);
    final conduit = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < 2; i++) {
      final spacing = i * h * 0.010;
      final wire = Path()
        ..moveTo(crossingAnchor.dx, crossingAnchor.dy + spacing)
        ..cubicTo(
          w * 0.484,
          h * 0.309 + spacing,
          w * 0.574,
          h * 0.177 + spacing,
          eaveAnchor.dx,
          eaveAnchor.dy + spacing * 0.44,
        )
        ..quadraticBezierTo(
          w * 0.660,
          h * 0.033 + spacing * 0.34,
          w * 0.694,
          h * -0.022 + spacing * 0.27,
        );
      canvas.drawPath(
        wire.shift(const Offset(0.7, 1)),
        conduit
          ..color = const Color(0x8640342C)
          ..strokeWidth = 1.2,
      );
      canvas.drawPath(
        wire,
        conduit
          ..color = const Color(0xFFC6BDB0)
          ..strokeWidth = i == 1 ? 1.32 : 0.77,
      );
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: crossingAnchor.translate(-0.9, h * 0.009),
          width: 4.9,
          height: h * 0.024,
        ),
        const Radius.circular(1.3),
      ),
      paint..color = const Color(0xFF635346),
    );
    for (final y in [0.345, 0.361]) {
      canvas.drawCircle(
        point(0.422, y),
        0.85,
        paint..color = const Color(0xFFB9AC96),
      );
    }
    final junction = point(0.479, 0.298);
    canvas.drawOval(
      Rect.fromCenter(center: junction, width: 8, height: 5),
      paint..color = const Color(0xFF544539),
    );
    // Brick-mounted junction box and camera, with a short loop into the bracket.
    final box = point(0.858, 0.121);
    final mount = [
      point(0.896, 0.098),
      point(0.902, 0.093),
      point(0.903, 0.126),
      point(0.897, 0.132),
    ];
    final bracket = [
      point(0.899, 0.109),
      point(0.875, 0.126),
      point(0.876, 0.135),
      point(0.901, 0.118),
    ];
    final housing = [
      point(0.862, 0.104),
      point(0.875, 0.078),
      point(0.898, 0.075),
      point(0.888, 0.101),
      point(0.875, 0.117),
    ];
    for (final component in [mount, bracket, housing]) {
      plane([
        for (final vertex in component) vertex.translate(w * 0.021, h * 0.029),
      ], const Color(0x4D382620));
    }
    plane(mount, const Color(0xFF5C6258));
    plane(bracket, const Color(0xFF979B88));
    plane(housing, const Color(0xFFDFDCC4));
    plane([
      point(0.862, 0.104),
      point(0.875, 0.117),
      point(0.887, 0.103),
      point(0.874, 0.093),
    ], const Color(0xFF4C514A));
    canvas.drawOval(
      Rect.fromCenter(center: point(0.8742, 0.1055), width: 4.8, height: 4),
      paint..color = const Color(0xFF202824),
    );
    canvas.drawOval(
      Rect.fromCenter(center: point(0.8738, 0.105), width: 1.7, height: 1.4),
      paint..color = const Color(0xFF9FA6A1),
    );
    plane([
      box.translate(-10, -3),
      box.translate(3, -10),
      box.translate(4, 9),
      box.translate(-9, 16),
    ], const Color(0xFFC4C4A7));
    plane([
      box.translate(3, -10),
      box.translate(7, -7),
      box.translate(8, 10),
      box.translate(4, 9),
    ], const Color(0xFF858671));
    final cameraLead = Path()
      ..moveTo(box.dx + 6, box.dy + 8)
      ..cubicTo(
        w * 0.876,
        h * 0.176,
        w * 0.902,
        h * 0.167,
        w * 0.898,
        h * 0.124,
      )
      ..quadraticBezierTo(w * 0.891, h * 0.109, w * 0.886, h * 0.104);
    canvas.drawPath(
      cameraLead,
      conduit
        ..color = const Color(0xFF4D4437)
        ..strokeWidth = 1.4,
    );
    final incoming = Path()
      ..moveTo(w * 0.841, 0)
      ..cubicTo(
        w * 0.835,
        h * 0.059,
        w * 0.842,
        h * 0.13,
        box.dx - 4,
        box.dy - 5,
      );
    canvas.drawPath(
      incoming,
      conduit
        ..color = const Color(0xFF6C6252)
        ..strokeWidth = 1.25,
    );

    final lamp = point(0.646, 0.309);
    if (lampOn) {
      final pool = Rect.fromCircle(
        center: lamp.translate(0, h * 0.06),
        radius: w * 0.111,
      );
      canvas.drawOval(
        pool,
        paint
          ..shader = const RadialGradient(
            colors: [Color(0xA6FFCA6C), Color(0x00FFCA6C)],
          ).createShader(pool),
      );
      paint.shader = null;
    }
    final arm = Path()
      ..moveTo(lamp.dx + w * 0.020, lamp.dy + h * 0.023)
      ..quadraticBezierTo(
        lamp.dx + w * 0.020,
        lamp.dy - h * 0.037,
        lamp.dx,
        lamp.dy - h * 0.023,
      )
      ..lineTo(lamp.dx, lamp.dy);
    canvas.drawPath(
      arm,
      paint
        ..color = const Color(0xFF47352D)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
    paint.style = PaintingStyle.fill;
    canvas.drawOval(
      Rect.fromCenter(center: lamp.translate(0, 2), width: 9, height: 9),
      paint..color = lampOn ? const Color(0xFFFFDA89) : const Color(0xFFB29E80),
    );
    plane([
      lamp.translate(-13, 1),
      lamp.translate(-6, -6),
      lamp.translate(7, -7),
      lamp.translate(14, -2),
    ], const Color(0xFF584239));

    // The drain, roof shadow and potted foliage sit on the same lane geometry.
    final shadow = polygon([
      point(0.37, 0.667),
      point(0.487, 0.664),
      point(0.626, 1),
      point(0.333, 1),
    ]);
    canvas.drawPath(shadow, paint..color = const Color(0x38604449));
    plane([
      point(0.472, 0.748),
      point(0.516, 0.754),
      point(0.541, 0.782),
      point(0.493, 0.777),
    ], const Color(0xFF534743));
    for (int slot = 0; slot < 6; slot++) {
      final x = 0.478 + slot * 0.0064;
      canvas.drawLine(
        point(x, 0.752),
        point(x + 0.020, 0.775),
        paint
          ..color = const Color(0xFF8A6D5D)
          ..strokeWidth = 1,
      );
    }
    // Two parked scooters sit below the bridge, against the shaded wall.
    for (final (x, y, k) in [(0.424, 0.711, 0.76), (0.451, 0.739, 1.0)]) {
      final ground = point(x, y);
      final scale = w * k / 960;
      Offset part(double dx, double dy) =>
          ground.translate(dx * scale, dy * scale);
      canvas.drawOval(
        Rect.fromCenter(
          center: part(3, 0),
          width: 31 * scale,
          height: 5 * scale,
        ),
        paint..color = const Color(0x64412F2B),
      );
      for (final dx in [-8.0, 10.0]) {
        canvas.drawOval(
          Rect.fromCenter(
            center: part(dx, -5),
            width: 8 * scale,
            height: 12 * scale,
          ),
          paint..color = const Color(0xFF302D2E),
        );
      }
      plane([
        part(-12, -10),
        part(-13, -27),
        part(-8, -37),
        part(0, -34),
        part(4, -26),
        part(17, -23),
        part(17, -14),
        part(10, -6),
      ], const Color(0xFF494A4C));
      plane([
        part(-8, -34),
        part(0, -30),
        part(3, -24),
        part(15, -23),
        part(16, -19),
        part(3, -20),
        part(-3, -25),
      ], const Color(0xFF8A8A85));
      plane([
        part(2, -27),
        part(15, -27),
        part(17, -24),
        part(5, -23),
      ], const Color(0xFF2E3031));
      plane([
        part(13, -20),
        part(18, -20),
        part(17, -16),
        part(13, -17),
      ], const Color(0xFF884239));
      canvas.drawLine(
        part(-7, -36),
        part(-13, -45),
        paint
          ..color = const Color(0xFF46494A)
          ..strokeWidth = 1.3 * scale,
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: part(-14, -46),
          width: 7 * scale,
          height: 4 * scale,
        ),
        paint..color = const Color(0xFFAFB6AF),
      );
    }

    for (final (x, y, extent) in [
      (0.831, 0.940, 0.046),
      (0.922, 0.975, 0.051),
    ]) {
      plane([
        point(x - extent, y - 0.056),
        point(x + extent, y - 0.056),
        point(x + extent * 0.61, y),
        point(x - extent * 0.60, y),
      ], const Color(0xFF9A533B));
      canvas.drawOval(
        Rect.fromCenter(
          center: point(x, y - 0.056),
          width: w * extent * 2,
          height: h * 0.024,
        ),
        paint..color = const Color(0xFF684736),
      );
      for (int leaf = 0; leaf < 54; leaf++) {
        final branch = rng.nextDouble();
        final position = point(
          x + (rng.nextDouble() - 0.5) * extent * (1.1 + branch * 1.8),
          y - 0.065 - branch * 0.145,
        );
        final tone = Color.lerp(
          const Color(0xFF465737),
          const Color(0xFF8B9655),
          rng.nextDouble(),
        )!;
        canvas.drawOval(
          Rect.fromCenter(
            center: position,
            width: 4 + rng.nextDouble() * 15,
            height: 3 + rng.nextDouble() * 6,
          ),
          paint..color = tone,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _LukangLanePainter oldDelegate) =>
      oldDelegate.lampOn != lampOn;
}
