part of 'biome_scenery_layer.dart';

extension _SixtyStoneMountain on _SceneryPainter {
  void _drawSixtyStoneMountain(Canvas canvas, Size size) {
    // Coordinates follow the 450 × 337 reference quadrant.
    const referenceWidth = 450.0;
    const referenceHeight = 337.0;
    final scaleX = size.width / referenceWidth;
    final scaleY = min(scaleX, size.height / referenceHeight);
    final extraHeight = max(0.0, size.height / scaleY - referenceHeight);
    // Keep the main composition clear of the top and bottom controls.
    final skyExtension = extraHeight * 0.38;
    final groundBottom = referenceHeight + extraHeight - skyExtension;
    canvas.save();
    canvas.scale(scaleX, scaleY);
    canvas.translate(0, skyExtension);
    final random = Random(6070);
    final paint = Paint();

    void fill(Path path, int color) {
      canvas.drawPath(path, paint..color = _tone(Color(color)));
    }

    void gradient(Path path, Offset top, Offset bottom, int light, int dark) {
      canvas.drawPath(
        path,
        Paint()
          ..shader = ui.Gradient.linear(top, bottom, [
            _tone(Color(light)),
            _tone(Color(dark)),
          ]),
      );
    }

    gradient(
      Path()..addRect(Rect.fromLTRB(0, -skyExtension, 450, groundBottom)),
      Offset(0, -skyExtension),
      const Offset(0, 125),
      0xFF9FAEC2,
      0xFFE1E3DB,
    );

    if (skyExtension > 0) {
      final cloudWash = Paint()
        ..color = _tone(const Color(0xFFE7E9E5)).withValues(alpha: 0.49)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
      final cloudHeight = -skyExtension * 0.30;
      canvas.drawPath(
        Path()
          ..moveTo(0, cloudHeight + 5)
          ..cubicTo(
            66,
            cloudHeight - 19,
            112,
            cloudHeight + 14,
            193,
            cloudHeight,
          )
          ..cubicTo(
            126,
            cloudHeight + 31,
            70,
            cloudHeight + 1,
            0,
            cloudHeight + 21,
          )
          ..close()
          ..moveTo(233, cloudHeight + 18)
          ..cubicTo(
            311,
            cloudHeight - 6,
            375,
            cloudHeight + 12,
            450,
            cloudHeight - 12,
          )
          ..lineTo(450, cloudHeight + 7)
          ..cubicTo(
            372,
            cloudHeight + 28,
            316,
            cloudHeight + 8,
            233,
            cloudHeight + 18,
          )
          ..close(),
        cloudWash,
      );
    }

    final distant = Path()
      ..moveTo(0, 68)
      ..cubicTo(26, 67, 57, 51, 85, 49)
      ..lineTo(127, 44)
      ..lineTo(146, 30)
      ..lineTo(185, 24)
      ..lineTo(204, 19)
      ..lineTo(237, 16)
      ..lineTo(250, 18)
      ..lineTo(268, 13)
      ..lineTo(291, 12)
      ..lineTo(324, 19)
      ..lineTo(353, 10)
      ..lineTo(383, 21)
      ..lineTo(400, 25)
      ..lineTo(426, 20)
      ..lineTo(450, 18)
      ..lineTo(450, 183)
      ..lineTo(0, 139)
      ..close();
    gradient(
      distant,
      const Offset(0, 15),
      const Offset(0, 155),
      0xFF56738F,
      0xFFA0AFB3,
    );

    final ridge = Path()
      ..moveTo(112, 98)
      ..cubicTo(168, 79, 206, 72, 254, 55)
      ..cubicTo(288, 45, 317, 41, 352, 40)
      ..cubicTo(380, 46, 403, 83, 450, 95)
      ..lineTo(450, 170)
      ..close();
    gradient(
      ridge,
      const Offset(330, 43),
      const Offset(415, 143),
      0xFF365563,
      0xFF829898,
    );
    fill(
      Path()
        ..moveTo(352, 43)
        ..cubicTo(332, 73, 282, 88, 264, 119)
        ..lineTo(309, 127)
        ..cubicTo(333, 101, 356, 83, 366, 62)
        ..close(),
      0xFF486873,
    );

    final mist = Paint()
      ..color = _tone(const Color(0xFFE3E8E8)).withValues(alpha: 0.52)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.5);
    canvas.drawPath(
      Path()
        ..moveTo(169, 64)
        ..cubicTo(205, 45, 243, 64, 283, 47)
        ..cubicTo(319, 35, 326, 42, 357, 26)
        ..cubicTo(340, 50, 321, 44, 285, 55)
        ..cubicTo(238, 75, 201, 54, 169, 64)
        ..close(),
      mist,
    );
    canvas.drawPath(
      Path()
        ..moveTo(368, 62)
        ..cubicTo(406, 64, 414, 47, 450, 47)
        ..lineTo(450, 58)
        ..cubicTo(420, 54, 404, 77, 368, 62)
        ..close(),
      mist,
    );

    final valley = Path()
      ..moveTo(290, 146)
      ..cubicTo(341, 134, 374, 124, 450, 124)
      ..lineTo(450, 222)
      ..close();
    gradient(
      valley,
      const Offset(402, 123),
      const Offset(428, 189),
      0xFF82988C,
      0xFF526E55,
    );
    canvas.save();
    canvas.clipPath(valley);
    final valleyRows = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    for (final (x, y, width) in [
      (353.0, 137.0, 33.0),
      (394.0, 131.0, 48.0),
      (381.0, 144.0, 27.0),
      (419.0, 140.0, 36.0),
      (409.0, 151.0, 49.0),
      (426.0, 159.0, 31.0),
    ]) {
      canvas.drawPath(
        Path()
          ..moveTo(x, y + 3)
          ..quadraticBezierTo(x + width * 0.45, y - 1, x + width, y),
        valleyRows
          ..strokeWidth = 1.5
          ..color = _tone(const Color(0xFFB1AA80)).withValues(alpha: 0.45),
      );
    }
    canvas.restore();

    final slope = Path()
      ..moveTo(0, 87)
      ..cubicTo(46, 79, 79, 77, 114, 86)
      ..cubicTo(155, 94, 173, 94, 212, 109)
      ..cubicTo(260, 108, 278, 130, 324, 140)
      ..cubicTo(354, 154, 393, 160, 450, 185)
      ..lineTo(450, groundBottom)
      ..lineTo(0, groundBottom)
      ..close();
    gradient(
      slope,
      const Offset(0, 86),
      const Offset(112, 337),
      0xFF82904B,
      0xFF36482A,
    );

    final fields = [
      Path()
        ..moveTo(13, 90)
        ..cubicTo(62, 79, 95, 86, 126, 99)
        ..cubicTo(82, 94, 42, 98, 9, 108)
        ..close(),
      Path()
        ..moveTo(106, 125)
        ..cubicTo(155, 108, 193, 107, 220, 116)
        ..cubicTo(194, 124, 161, 121, 120, 145)
        ..close(),
      Path()
        ..moveTo(139, 155)
        ..cubicTo(198, 126, 237, 132, 274, 119)
        ..cubicTo(304, 116, 326, 131, 308, 134)
        ..cubicTo(262, 143, 211, 141, 173, 165)
        ..quadraticBezierTo(157, 176, 139, 155)
        ..close(),
      Path()
        ..moveTo(211, 179)
        ..cubicTo(243, 165, 282, 169, 315, 153)
        ..cubicTo(331, 145, 355, 149, 363, 158)
        ..cubicTo(369, 168, 334, 174, 320, 177)
        ..cubicTo(284, 181, 264, 181, 239, 191)
        ..quadraticBezierTo(219, 198, 211, 179)
        ..close(),
      Path()
        ..moveTo(269, 194)
        ..cubicTo(316, 191, 356, 180, 379, 172)
        ..cubicTo(397, 172, 433, 184, 422, 192)
        ..cubicTo(393, 199, 363, 206, 334, 213)
        ..quadraticBezierTo(300, 224, 269, 194)
        ..close(),
      Path()
        ..moveTo(0, 171)
        ..cubicTo(109, 146, 203, 194, 273, 213)
        ..cubicTo(334, 221, 406, 241, 450, 255)
        ..lineTo(450, groundBottom)
        ..lineTo(0, groundBottom)
        ..close(),
    ];

    for (final field in fields) {
      final bounds = field.getBounds();
      gradient(
        field,
        bounds.topLeft,
        Offset(bounds.center.dx, min(referenceHeight, bounds.bottom)),
        0xFF798047,
        0xFF536139,
      );
      canvas.save();
      canvas.clipPath(field);
      final count = min(24000, (bounds.width * bounds.height * 0.22).round());
      for (var i = 0; i < count; i++) {
        final x = bounds.left + random.nextDouble() * bounds.width;
        final y = bounds.top + random.nextDouble() * bounds.height;
        final clump = sin(x * 0.092 + y * 0.12) + cos(y * 0.19 - x * 0.031);
        final distance = ((250 - y) / 160).clamp(0.0, 1.0);
        final radius = (1.46 - distance * 0.93) * (0.25 + random.nextDouble());
        final color = Color.lerp(
          Color(clump > 0.25 ? 0xFFD29B46 : 0xFF687641),
          const Color(0xFF8E9871),
          distance * 0.50,
        )!;
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(x, y),
            width: radius * 2.2,
            height: radius,
          ),
          paint..color = _tone(color),
        );
      }
      canvas.restore();
    }

    // The farmhouse sits just below the wooded crest on the left shoulder.
    fill(Path()..addRect(const Rect.fromLTWH(137, 92, 29, 11)), 0xFFABA399);
    fill(
      Path()
        ..moveTo(132, 93)
        ..lineTo(143, 87)
        ..lineTo(169, 89)
        ..lineTo(174, 95)
        ..close(),
      0xFF716765,
    );
    fill(Path()..addRect(const Rect.fromLTWH(151, 95, 5, 8)), 0xFF545C4B);

    final branches = Path()
      ..moveTo(-8, 94)
      ..cubicTo(16, 65, 41, 42, 85, 24)
      ..moveTo(17, 66)
      ..quadraticBezierTo(38, 32, 32, 7)
      ..moveTo(39, 45)
      ..quadraticBezierTo(68, 38, 109, 12)
      ..moveTo(51, 38)
      ..quadraticBezierTo(56, 24, 53, 15);
    canvas.drawPath(
      branches,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.3
        ..strokeCap = StrokeCap.round
        ..color = _tone(const Color(0xFF4B5236)),
    );

    for (final (x, y, spread, count) in [
      (107.0, 68.0, 24.0, 58),
      (193.0, 97.0, 20.0, 32),
      (170.0, 133.0, 12.0, 32),
      (267.0, 157.0, 14.0, 40),
      (213.0, 178.0, 24.0, 76),
      (232.0, 185.0, 16.0, 48),
      (402.0, 189.0, 14.0, 35),
      (426.0, 207.0, 29.0, 66),
      (27.0, 36.0, 52.0, 142),
      (88.0, 23.0, 43.0, 98),
    ]) {
      for (var i = 0; i < count; i++) {
        final angle = random.nextDouble() * 2 * pi;
        final radius = sqrt(random.nextDouble()) * spread;
        final leaf = Offset(
          x + cos(angle) * radius,
          y + sin(angle) * radius * 0.68,
        );
        final length = 2 + random.nextDouble() * spread * 0.18;
        canvas.drawOval(
          Rect.fromCenter(center: leaf, width: length, height: length * 0.57),
          paint..color = _tone(Color(i.isEven ? 0xFF3D5533 : 0xFF53683D)),
        );
      }
    }

    // Overlapping foliage forms the near bank below the open fields.
    final foreground = Path()
      ..moveTo(0, 235)
      ..cubicTo(84, 219, 130, 252, 198, 274)
      ..cubicTo(285, 282, 362, 299, 450, 316)
      ..lineTo(450, groundBottom)
      ..lineTo(0, groundBottom)
      ..close();
    canvas.drawPath(
      foreground,
      Paint()
        ..shader = ui.Gradient.linear(
          const Offset(150, 227),
          Offset(125, groundBottom),
          [
            _tone(const Color(0xFF354728)).withValues(alpha: 0),
            _tone(const Color(0xFF354728)).withValues(alpha: 0.66),
            _tone(const Color(0xFF263B24)).withValues(alpha: 0.91),
          ],
          [0, 0.58, 1],
        ),
    );

    // Leaves fan out from individual crowns, with open ground between clumps.
    final plantDepth = groundBottom - 205;
    final plantCount = min(108, (plantDepth * 0.22).round());
    const leafColors = [0xFF364B2B, 0xFF4C6636, 0xFF637849, 0xFF7D8951];
    for (var plant = 0; plant < plantCount; plant++) {
      final depth = plant / (plantCount - 1);
      final x = -20 + random.nextDouble() * 490;
      final y = 209 + plantDepth * depth + x * 0.085;
      final spread = (17 + depth * 49) * (0.56 + random.nextDouble() * 0.78);
      final blades = 3 + random.nextInt(4);
      for (var blade = 0; blade < blades; blade++) {
        final reach = (blade / (blades - 1) - 0.5) * spread * 2.3;
        final height = spread * (0.40 + random.nextDouble() * 0.68);
        final width = height * (0.05 + random.nextDouble() * 0.05);
        final bend = Offset(x + reach * 0.26, y - height * 1.10);
        final tip = Offset(x + reach, y - height * 0.63);
        final leaf = Path()
          ..moveTo(x, y)
          ..quadraticBezierTo(bend.dx - width, bend.dy - width, tip.dx, tip.dy)
          ..quadraticBezierTo(
            bend.dx + width,
            bend.dy + width,
            x + width * 0.42,
            y,
          )
          ..close();
        fill(leaf, leafColors[random.nextInt(leafColors.length)]);
      }
    }

    for (final (x, y, radius, angle) in [
      (192.0, 168.0, 13.0, -0.35),
      (238.0, 193.0, 8.0, 0.38),
      (282.0, 226.0, 11.0, -0.57),
      (357.0, 244.0, 9.0, 0.45),
      (61.0, 157.0, 48.0, -0.34),
      (153.0, 253.0, 55.0, 0.35),
    ]) {
      final stalk = Path()
        ..moveTo(x - radius * 0.75, y + radius * 1.85)
        ..quadraticBezierTo(x - radius * 0.25, y + radius * 0.62, x, y);
      canvas.drawPath(
        stalk,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = radius * 0.09
          ..color = _tone(const Color(0xFF718242)),
      );
      canvas.save();
      canvas.translate(x, y);
      canvas.scale(scaleY / scaleX, 1);
      canvas.rotate(angle);
      for (var petal = 0; petal < 6; petal++) {
        final length = radius * (petal.isEven ? 1.10 : 0.88);
        gradient(
          Path()
            ..moveTo(0, 4)
            ..cubicTo(
              -length * 0.37,
              -length * 0.22,
              -length * 0.42,
              -length * 1.03,
              length * 0.20,
              -length,
            )
            ..cubicTo(
              -length * 0.03,
              -length * 0.72,
              length * 0.40,
              -length * 0.41,
              0,
              4,
            )
            ..close(),
          const Offset(0, 2),
          Offset(0, -length),
          0xFFAC601D,
          petal.isEven ? 0xFFF8BA56 : 0xFFD89136,
        );
        canvas.rotate(pi / 3);
      }
      for (var stamen = 0; stamen < 5; stamen++) {
        final tip = Offset(
          (stamen - 2) * radius * 0.12,
          -radius * (0.37 + stamen * 0.025),
        );
        canvas.drawLine(
          Offset.zero,
          tip,
          Paint()
            ..color = _tone(const Color(0xFFF4C65C))
            ..strokeWidth = radius * 0.025,
        );
        canvas.drawCircle(
          tip,
          radius * 0.038,
          paint..color = _tone(const Color(0xFF91531E)),
        );
      }
      canvas.restore();
    }
    // Long leaves in front of the flowers occlude the distant planting.
    final nearShift = min(88.0, (groundBottom - referenceHeight) * 0.31);
    for (final (baseX, baseY, tipX, tipY, breadth) in [
      (9.0, 327.0, 48.0, 197.0, 12.0),
      (20.0, 353.0, -16.0, 253.0, 13.0),
      (55.0, 357.0, 110.0, 243.0, 15.0),
      (83.0, 367.0, 35.0, 272.0, 12.0),
      (96.0, 382.0, 176.0, 277.0, 16.0),
      (161.0, 386.0, 223.0, 309.0, 18.0),
      (242.0, 388.0, 316.0, 313.0, 15.0),
    ]) {
      final base = Offset(baseX, baseY + nearShift);
      final tip = Offset(tipX, tipY + nearShift * 0.48);
      final bend = Offset(base.dx + (tip.dx - base.dx) * 0.25, tip.dy + 13);
      final blade = Path()
        ..moveTo(base.dx, base.dy)
        ..quadraticBezierTo(bend.dx - breadth, bend.dy, tip.dx, tip.dy)
        ..quadraticBezierTo(
          bend.dx + breadth,
          bend.dy + 12,
          base.dx + 4,
          base.dy,
        )
        ..close();
      gradient(blade, tip, base, 0xFF8D9B5C, 0xFF2A432B);
      canvas.drawPath(
        Path()
          ..moveTo(base.dx + 1, base.dy)
          ..quadraticBezierTo(bend.dx, bend.dy + 6, tip.dx, tip.dy),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.8
          ..color = _tone(const Color(0xFFB1B67C)).withValues(alpha: 0.39),
      );
    }
    canvas.restore();
  }
}
