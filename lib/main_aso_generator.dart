import 'dart:io';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';

void main() {
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: AsoGeneratorScreen(),
    ),
  );
}

const asoCaptureNames = [
  'screenshot_1_seedling.png',
  'screenshot_2_stormy.png',
  'screenshot_3_local_variety.png',
  'screenshot_4_night_time.png',
  'screenshot_5_harvested_clean.png',
];

const asoHeadlines = {
  'zh': [
    '這一口飯，\n從這裡開始',
    '收割以前，\n田裡下過的雨',
    '從這裡，\n到你的便當',
    '夜深了，\n田裡還有聲音',
    '收割後，\n田也歇一會',
    '粒粒｜台灣稻田',
  ],
  'en': [
    'Your lunch\nstarted here',
    'Before harvest,\nthe rain',
    'From this field\nto your lunch',
    'After dark,\nthe field hums',
    'After harvest,\nthe field rests',
    'Rice Journey',
  ],
  'ja': [
    'ひと口のごはんは、\nここから',
    '収穫の前に、\n田んぼに降る雨',
    'この田んぼから、\nお弁当へ',
    '夜の田んぼに、\n虫の声',
    '収穫を終え、\n田んぼもひと休み',
    'Rice Journey｜台湾の田んぼ',
  ],
};

Size asoArtboardSize({required bool ios, required bool banner}) => banner
    ? const Size(512, 250)
    : ios
    ? const Size(440, 956)
    : const Size(360, 640);

class AsoArtboard extends StatelessWidget {
  const AsoArtboard({
    super.key,
    required this.capture,
    required this.locale,
    required this.index,
    required this.ios,
  });

  final ImageProvider capture;
  final String locale;
  final int index;
  final bool ios;

  @override
  Widget build(BuildContext context) {
    final banner = index == asoCaptureNames.length;
    final size = asoArtboardSize(ios: ios, banner: banner);
    return SizedBox.fromSize(
      size: size,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image(
            image: capture,
            fit: BoxFit.cover,
            alignment: banner
                ? const Alignment(0, 0.72)
                : Alignment.bottomCenter,
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: banner ? Alignment.centerLeft : Alignment.topCenter,
                end: banner ? Alignment.centerRight : Alignment.bottomCenter,
                colors: const [
                  Color(0xDF101911),
                  Color(0x80101911),
                  Color(0x00101911),
                ],
                stops: banner ? const [0, 0.55, 1] : const [0, 0.27, 0.58],
              ),
            ),
          ),
          Positioned(
            left: banner ? 44 : size.width * 0.095,
            right: banner ? 44 : size.width * 0.095,
            top: banner ? 100 : size.height * 0.12,
            child: Column(
              crossAxisAlignment: banner
                  ? CrossAxisAlignment.stretch
                  : CrossAxisAlignment.start,
              children: [
                if (index == 0 || index == 2)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 16),
                    child: CustomPaint(
                      size: Size(48, 29),
                      painter: _RiceGrain(),
                    ),
                  ),
                Text(
                  asoHeadlines[locale]![index],
                  textAlign: banner ? TextAlign.center : TextAlign.start,
                  locale: switch (locale) {
                    'zh' => const Locale('zh', 'TW'),
                    'ja' => const Locale('ja'),
                    _ => const Locale('en'),
                  },
                  style: TextStyle(
                    color: const Color(0xFFFFF3D6),
                    fontSize: banner
                        ? 30
                        : size.width * (locale == 'zh' ? 0.126 : 0.115),
                    fontWeight: FontWeight.w800,
                    height: 1.08,
                    letterSpacing: -0.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RiceGrain extends CustomPainter {
  const _RiceGrain();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 36, size.height / 22);
    final grain = Path()
      ..moveTo(2, 18)
      ..cubicTo(-2, 9, 20, 0, 30, 1)
      ..cubicTo(45, 5, 26, 21, 9, 22)
      ..quadraticBezierTo(4, 22, 2, 18)
      ..close();
    canvas.drawPath(grain, Paint()..color = const Color(0xFFFFF0C8));
    final highlight = Path()
      ..moveTo(7, 14)
      ..quadraticBezierTo(16, 7, 28, 5);
    canvas.drawPath(
      highlight,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFFCDA972),
    );
  }

  @override
  bool shouldRepaint(covariant _RiceGrain oldDelegate) => false;
}

String asoFilename(String locale, int index, {required bool ios}) {
  if (index == asoCaptureNames.length) {
    return 'feature_graphic_$locale${ios ? '_ios' : ''}.png';
  }
  return 'aso_$locale${ios ? '_ios' : ''}_screen_${index + 1}.png';
}

class AsoGeneratorScreen extends StatefulWidget {
  const AsoGeneratorScreen({super.key});

  @override
  State<AsoGeneratorScreen> createState() => _AsoGeneratorScreenState();
}

class _AsoGeneratorScreenState extends State<AsoGeneratorScreen> {
  final _boundaryKey = GlobalKey();
  String _locale = 'zh';
  int _index = 0;
  bool _ios = true;
  bool _exporting = false;
  String _status = '';

  FileImage _captureFor(int index) => FileImage(
    File(
      'screenshots/${asoCaptureNames[index == asoCaptureNames.length ? 2 : index]}',
    ),
  );

  Future<void> _export() async {
    setState(() => _exporting = true);
    try {
      final output = Directory('website/assets/screenshots');
      await output.create(recursive: true);
      for (final locale in asoHeadlines.keys) {
        for (var index = 0; index <= asoCaptureNames.length; index++) {
          if (!mounted) return;
          final source = _captureFor(index);
          if (!await source.file.exists()) {
            throw FileSystemException(
              'Missing Flutter capture',
              source.file.path,
            );
          }
          if (!mounted) return;
          await precacheImage(source, context);
          if (!mounted) return;
          final filename = asoFilename(locale, index, ios: _ios);
          setState(() {
            _locale = locale;
            _index = index;
            _status = filename;
          });
          await WidgetsBinding.instance.endOfFrame;
          if (!mounted) return;
          final boundary =
              _boundaryKey.currentContext!.findRenderObject()
                  as RenderRepaintBoundary;
          final image = await boundary.toImage(
            pixelRatio: index == asoCaptureNames.length ? 2 : 3,
          );
          try {
            final data = await image.toByteData(format: ui.ImageByteFormat.png);
            if (data == null) throw StateError('Unable to encode $filename');
            await File(
              '${output.path}/$filename',
            ).writeAsBytes(data.buffer.asUint8List());
          } finally {
            image.dispose();
          }
        }
      }
      if (mounted) setState(() => _status = 'Exported to ${output.path}');
    } catch (error) {
      if (mounted) setState(() => _status = 'Export failed. $error');
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rice Journey Store Screenshots'),
        actions: [
          DropdownButton<bool>(
            value: _ios,
            items: const [
              DropdownMenuItem(value: true, child: Text('iOS')),
              DropdownMenuItem(value: false, child: Text('Android')),
            ],
            onChanged: _exporting
                ? null
                : (value) => setState(() => _ios = value!),
          ),
          const SizedBox(width: 16),
          DropdownButton<String>(
            value: _locale,
            items: [
              for (final locale in asoHeadlines.keys)
                DropdownMenuItem(value: locale, child: Text(locale)),
            ],
            onChanged: _exporting
                ? null
                : (value) => setState(() => _locale = value!),
          ),
          const SizedBox(width: 16),
          DropdownButton<int>(
            value: _index,
            items: [
              for (var i = 0; i < asoCaptureNames.length; i++)
                DropdownMenuItem(value: i, child: Text('Screenshot ${i + 1}')),
              const DropdownMenuItem(value: 5, child: Text('Banner')),
            ],
            onChanged: _exporting
                ? null
                : (value) => setState(() => _index = value!),
          ),
          const SizedBox(width: 16),
          TextButton(
            onPressed: _exporting ? null : _export,
            child: const Text('Export'),
          ),
        ],
      ),
      body: Column(
        children: [
          if (_status.isNotEmpty) Text(_status),
          Expanded(
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: RepaintBoundary(
                  key: _boundaryKey,
                  child: AsoArtboard(
                    capture: _captureFor(_index),
                    locale: _locale,
                    index: _index,
                    ios: _ios,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
