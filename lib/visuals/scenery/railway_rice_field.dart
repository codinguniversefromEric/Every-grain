import 'dart:math';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../models/field_state.dart';

class RailwayRiceFieldScene extends StatefulWidget {
  const RailwayRiceFieldScene({
    super.key,
    required this.phase,
    required this.animated,
  });

  final DayPhase phase;
  final bool animated;

  @override
  State<RailwayRiceFieldScene> createState() => _RailwayRiceFieldSceneState();
}

class _RailwayRiceFieldSceneState extends State<RailwayRiceFieldScene>
    with SingleTickerProviderStateMixin {
  late final _travel = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 4000),
    value: 0.34,
  );

  @override
  void initState() {
    super.initState();
    if (widget.animated) _travel.repeat();
  }

  @override
  void didUpdateWidget(covariant RailwayRiceFieldScene oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animated == widget.animated) return;
    if (widget.animated) {
      _travel.repeat();
    } else {
      _travel.stop();
    }
  }

  @override
  void dispose() {
    _travel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      RepaintBoundary(
        child: CustomPaint(painter: _RailwayLandscape(widget.phase)),
      ),
      RepaintBoundary(
        child: CustomPaint(
          painter: _RailwayTrain(
            widget.phase,
            widget.animated ? _travel : null,
          ),
        ),
      ),
    ],
  );
}

double _trackY(Size size, double x) =>
    size.height * 0.50 +
    min(size.width, size.height * 1.9) * (0.032 - x / size.width * 0.049);

class _RailwayLandscape extends CustomPainter {
  const _RailwayLandscape(this.phase);

  final DayPhase phase;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final unit = min(w, h * 1.9);
    final paint = Paint();
    final random = Random(700);
    Color tone(int color) => _railwayTone(color, phase);
    void fill(Path path, int color) =>
        canvas.drawPath(path, paint..color = tone(color));

    final sky = Offset.zero & size;
    canvas.drawRect(
      sky,
      Paint()
        ..shader = ui.Gradient.linear(sky.topCenter, Offset(0, h * 0.62), [
          tone(0xFF91BFD9),
          tone(0xFFD4DCD0),
        ]),
    );
    final cloud = Paint()
      ..color = tone(0xFFE4EBE8).withValues(alpha: 0.43)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, unit * 0.012);
    for (var i = 0; i < 11; i++) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(
            random.nextDouble() * w,
            random.nextDouble() * h * 0.36,
          ),
          width: unit * (0.12 + random.nextDouble() * 0.33),
          height: unit * (0.009 + random.nextDouble() * 0.021),
        ),
        cloud,
      );
    }

    double track(double x) => _trackY(size, x);
    double toe(double x) => track(x) + unit * (0.039 + x / w * 0.112);

    // The open plain behind the rails reads as a separate, hazy distance layer.
    final horizon = Path()..moveTo(0, track(0) + unit * 0.018);
    for (var i = 0; i <= 92; i++) {
      final x = w * i / 92;
      final rise =
          unit *
          (0.007 + 0.013 * random.nextDouble() + 0.014 * pow(sin(i / 6.3), 2));
      horizon.lineTo(x, track(x) - rise);
    }
    horizon
      ..lineTo(w, track(w) + unit * 0.025)
      ..close();
    fill(horizon, 0xFF8A9C83);

    final bank = Path()
      ..addPolygon([
        Offset(0, track(0)),
        Offset(w, track(w)),
        Offset(w, toe(w)),
        Offset(0, toe(0)),
      ], true);
    canvas.drawPath(
      bank,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(w * 0.50, track(w * 0.50)),
          Offset(w * 0.74, toe(w * 0.74)),
          [tone(0xFF949477), tone(0xFF69704C), tone(0xFF4A5B38)],
          [0, 0.40, 1],
        ),
    );
    canvas.save();
    canvas.clipPath(bank);
    for (var i = 0; i < 2900; i++) {
      final x = random.nextDouble() * w;
      final depth = random.nextDouble();
      final y = track(x) + (toe(x) - track(x)) * depth;
      final r =
          unit * (0.0007 + random.nextDouble() * (0.0021 + depth * 0.0038));
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, y), width: r * 2.2, height: r),
        paint..color = tone(i.isEven ? 0xFF596A40 : 0xFFA1A066),
      );
    }
    canvas.restore();
    fill(
      Path()..addPolygon([
        Offset(w * 0.236, toe(w * 0.236)),
        Offset(w * 0.278, toe(w * 0.278)),
        Offset(w * 0.33, track(w * 0.33) + unit * 0.007),
        Offset(w * 0.304, track(w * 0.304) + unit * 0.009),
      ], true),
      0xFFBEB9A0,
    );

    final fence = Paint()
      ..strokeCap = StrokeCap.round
      ..color = tone(0xFFA5A38D).withValues(alpha: 0.63)
      ..strokeWidth = max(0.45, unit * 0.00155);
    Offset fenceTop(double x) =>
        Offset(x, toe(x) - unit * (0.007 + 0.009 * x / w));
    for (var i = 0; i <= 40; i++) {
      final x = w * i / 40;
      final top = fenceTop(x);
      canvas.drawLine(top, Offset(x, toe(x) - unit * 0.001), fence);
      if (i < 40) {
        canvas.drawLine(
          top.translate(0, unit * 0.004),
          fenceTop(w * (i + 1) / 40).translate(0, unit * 0.004),
          fence,
        );
      }
    }

    final stems = [Path(), Path(), Path()];
    final field = Path()
      ..addPolygon([
        Offset(0, toe(0)),
        Offset(w, toe(w)),
        Offset(w, h),
        Offset(0, h),
      ], true);
    canvas.drawPath(
      field,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(w * 0.12, toe(w * 0.12)),
          Offset(w * 0.15, h),
          [tone(0xFF91AD27), tone(0xFF648B25)],
        ),
    );
    canvas.save();
    canvas.clipPath(field);
    Offset fieldPoint(double x, double depth) {
      final edge = toe(w * x) / h;
      return Offset(w * x, h * (edge + (1 - edge) * depth));
    }

    const rows = 72;
    for (var row = 0; row < rows + 2; row++) {
      final depth = pow((row + 0.3) / rows, 2.08).toDouble();
      final spacing = 0.005 + depth * 0.016;
      for (double x = -spacing; x < 1.02; x += spacing) {
        final across = x + spacing * random.nextDouble();
        final foot = fieldPoint(
          across,
          depth + (random.nextDouble() - 0.5) * 0.008,
        );
        final length =
            unit *
            (0.0015 + depth * 0.014) *
            (0.52 + random.nextDouble() * 0.85);
        final tuft = stems[random.nextInt(stems.length)];
        tuft
          ..moveTo(foot.dx - length * 0.38, foot.dy - length * 0.59)
          ..quadraticBezierTo(
            foot.dx - length * 0.16,
            foot.dy - length * 0.24,
            foot.dx,
            foot.dy,
          )
          ..relativeQuadraticBezierTo(
            length * 0.06,
            -length * 0.67,
            length * 0.23,
            -length,
          );
      }
    }
    for (var i = 0; i < stems.length; i++) {
      canvas.drawPath(
        stems[i],
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = max(0.4, unit * 0.00125)
          ..color = tone(
            [0xFF537921, 0xFFAFBC3D, 0xFF77962C][i],
          ).withValues(alpha: 0.72),
      );
    }
    canvas.restore();

    final line = Paint()..strokeWidth = max(0.5, unit * 0.002);
    final ballast = Path()
      ..addPolygon([
        Offset(0, track(0) - unit * 0.006),
        Offset(w, track(w) - unit * 0.006),
        Offset(w, track(w) + unit * 0.018),
        Offset(0, track(0) + unit * 0.006),
      ], true);
    fill(ballast, 0xFF858176);
    for (var i = 0; i < 106; i++) {
      final x = w * i / 105;
      final extent = unit * (0.002 + 0.009 * i / 105);
      canvas.drawLine(
        Offset(x - extent * 0.5, track(x) - extent * 0.24),
        Offset(x + extent, track(x) + extent),
        line..color = tone(0xFF635D4D),
      );
    }
    Offset? previousWire;
    for (var i = 0; i < 11; i++) {
      final x = w * (0.025 + i * 0.087);
      final base = track(x);
      final rise = unit * (0.054 + i * 0.0058);
      final wire = Offset(x + unit * 0.010, base - rise + unit * 0.010);
      if (previousWire case final previous?) {
        canvas.drawPath(
          Path()
            ..moveTo(previous.dx, previous.dy)
            ..quadraticBezierTo(
              (previous.dx + wire.dx) / 2,
              (previous.dy + wire.dy) / 2 + unit * 0.006,
              wire.dx,
              wire.dy,
            ),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = max(0.45, unit * 0.001)
            ..color = tone(0xFF858A80).withValues(alpha: 0.68),
        );
      }
      previousWire = wire;
      canvas.drawLine(
        Offset(x, base),
        Offset(x, base - rise),
        line..color = tone(0xFF7D8172),
      );
      canvas.drawLine(
        Offset(x - unit * 0.012, base - rise + unit * 0.005),
        Offset(x + unit * 0.016, base - rise + unit * 0.005),
        line,
      );
    }
    canvas.drawLine(
      Offset(0, track(0)),
      Offset(w, track(w)),
      line..color = tone(0xFF5B5D51),
    );
  }

  @override
  bool shouldRepaint(_RailwayLandscape oldDelegate) =>
      oldDelegate.phase != phase;
}

class _RailwayTrain extends CustomPainter {
  _RailwayTrain(this.phase, this.travel) : super(repaint: travel);

  final DayPhase phase;
  final Animation<double>? travel;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final unit = min(w, size.height * 1.9);
    final paint = Paint();
    Color tone(int color) => _railwayTone(color, phase);
    void fill(Path path, int color) =>
        canvas.drawPath(path, paint..color = tone(color));

    final length = w * 0.87;
    final x = travel == null
        ? w * 0.09
        : -length -
              w * 0.075 +
              (w + length + w * 0.15) * (travel!.value / 0.60).clamp(0.0, 1.0);
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.translate(x, _trackY(size, x));
    canvas.rotate(-unit * 0.049 / w);
    final height = unit * 0.030;
    final nose = min(unit * 0.103, length * 0.18);
    const cars = 10;
    final carLength = (length - nose) / cars;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(length * 0.49, height * 0.06),
        width: length * 0.97,
        height: height * 0.32,
      ),
      paint..color = tone(0xFF323A30).withValues(alpha: 0.42),
    );
    for (var car = 0; car < cars; car++) {
      for (final fraction in [0.19, 0.79]) {
        final wheel = Offset(
          nose * 0.42 + carLength * (car + fraction),
          -height * 0.06,
        );
        canvas.drawOval(
          Rect.fromCenter(
            center: wheel,
            width: height * 0.54,
            height: height * 0.21,
          ),
          paint..color = tone(0xFF393F3C),
        );
      }
    }
    final body = Path()
      ..moveTo(0, -height * 0.18)
      ..quadraticBezierTo(nose * 0.14, -height, nose * 0.43, -height)
      ..lineTo(length - nose, -height)
      ..cubicTo(
        length - nose * 0.57,
        -height,
        length - nose * 0.20,
        -height * 0.74,
        length,
        -height * 0.18,
      )
      ..lineTo(length, 0)
      ..lineTo(0, -height * 0.13)
      ..close();
    canvas.drawPath(
      body,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(0, -height),
          Offset.zero,
          [tone(0xFFFAF8EE), tone(0xFFF3EEE1), tone(0xFFACA99E)],
          [0, 0.56, 1],
        ),
    );
    canvas.save();
    canvas.clipPath(body);
    fill(
      Path()..addPolygon([
        Offset(0, -height * 0.30),
        Offset(length - nose * 0.14, -height * 0.30),
        Offset(length, -height * 0.12),
        Offset(0, -height * 0.12),
      ], true),
      0xFFD78236,
    );
    for (var car = 1; car < cars; car++) {
      final seam = nose * 0.42 + carLength * car;
      canvas.drawLine(
        Offset(seam, -height),
        Offset(seam, 0),
        paint
          ..strokeWidth = max(0.42, height * 0.051)
          ..color = tone(0xFF6D7168),
      );
      final door = Rect.fromLTWH(
        seam + height * 0.20,
        -height * 0.81,
        height * 0.38,
        height * 0.53,
      );
      canvas.drawRect(
        door,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = max(0.45, height * 0.033)
          ..color = tone(0xFF898D81),
      );
    }
    for (var i = 0; i < 80; i++) {
      if (i % 9 == 8) continue;
      final x = nose * 0.45 + (length - nose * 1.7) * i / 80;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, -height * 0.78, unit * 0.0051, height * 0.24),
          Radius.circular(unit * 0.001),
        ),
        paint..color = tone(phase == DayPhase.night ? 0xFFF4CD75 : 0xFF495B5E),
      );
    }
    fill(
      Path()..addPolygon([
        Offset(length - nose * 0.7, -height * 0.90),
        Offset(length - nose * 0.47, -height * 0.79),
        Offset(length - nose * 0.35, -height * 0.66),
        Offset(length - nose * 0.62, -height * 0.72),
      ], true),
      0xFF4A5D60,
    );
    canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(_RailwayTrain oldDelegate) =>
      oldDelegate.phase != phase || oldDelegate.travel != travel;
}

Color _railwayTone(int value, DayPhase phase) {
  final tint = switch (phase) {
    DayPhase.morning => const Color(0xFFF6F1E4),
    DayPhase.afternoon => const Color(0xFFFFFFFF),
    DayPhase.evening => const Color(0xFFD68B62),
    DayPhase.night => const Color(0xFF526589),
  };
  final color = Color(value);
  return Color.from(
    alpha: color.a,
    red: color.r * tint.r,
    green: color.g * tint.g,
    blue: color.b * tint.b,
  );
}
