import 'dart:async';

import 'package:material_ui/material_ui.dart';

class CanalExplorationPage extends StatefulWidget {
  const CanalExplorationPage({super.key, required this.landscape});

  final Widget landscape;

  @override
  State<CanalExplorationPage> createState() => _CanalExplorationPageState();
}

class _CanalExplorationPageState extends State<CanalExplorationPage> {
  static const _minDepthMm = 20;
  static const _maxDepthMm = 50;
  static const _capacityMm = 100;

  static const _spots = [
    (Offset(0.54, 0.36), '水閘', '轉動手輪，就能調整流往田裡的水量。'),
    (Offset(0.59, 0.88), '水圳', '水沿著圳道流過田埂，灌溉下游的稻田。'),
    (Offset(0.83, 0.56), '稻田', '一排排秧苗從水裡探出頭，順著田埂向遠處延伸。'),
  ];

  final _found = <int>{};
  int? _selected;
  late final Timer _fieldClock;
  bool _gateOpen = false;
  int _waterDepthMm = 30;
  double _cropHealth = 100;
  double _growthHours = 0;

  bool get _hasSuitableDepth =>
      _waterDepthMm >= _minDepthMm && _waterDepthMm <= _maxDepthMm;

  @override
  void initState() {
    super.initState();
    _fieldClock = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() {
        _waterDepthMm = (_waterDepthMm + (_gateOpen ? 4 : -2))
            .clamp(0, _capacityMm);
        final suitableDepth = _hasSuitableDepth;
        _cropHealth = (_cropHealth + (suitableDepth ? 0.1 : -0.3))
            .clamp(0.0, 100.0);
        if (suitableDepth) {
          _growthHours += (_cropHealth / 100) / 3600;
        }
      });
    });
  }

  @override
  void dispose() {
    _fieldClock.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selected = _selected;
    final waterStatus = _waterDepthMm < _minDepthMm
        ? '水位過低'
        : _hasSuitableDepth
        ? '水位適宜'
        : '水位過高';
    return Scaffold(
      backgroundColor: const Color(0xFF17251F),
      appBar: AppBar(title: const Text('二水水圳探索')),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: AspectRatio(
                  aspectRatio: 4 / 3,
                  child: InteractiveViewer(
                    maxScale: 3,
                    child: LayoutBuilder(
                      builder: (context, bounds) => Stack(
                        fit: StackFit.expand,
                        children: [
                          widget.landscape,
                          for (var i = 0; i < _spots.length; i++)
                            Positioned(
                              left: bounds.maxWidth * _spots[i].$1.dx - 24,
                              top: bounds.maxHeight * _spots[i].$1.dy - 24,
                              child: IconButton.filledTonal(
                                tooltip: _spots[i].$2,
                                onPressed: () => setState(() {
                                  _found.add(i);
                                  _selected = i;
                                }),
                                icon: Icon(
                                  _found.contains(i)
                                      ? Icons.check
                                      : Icons.explore_outlined,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Text(
                    '${_found.length}/${_spots.length} 處地景已探索\n'
                    '${selected == null ? '雙指縮放，點選標記探索。' : _spots[selected].$3}\n'
                    '水深 ${(_waterDepthMm / 10).toStringAsFixed(1)} cm · $waterStatus\n'
                    '稻株健康 ${_cropHealth.toStringAsFixed(1)}% · '
                    '生長 ${(_growthHours / 20).clamp(0, 100).toStringAsFixed(3)}%',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white),
                  ),
                  const SizedBox(height: 8),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 320),
                    child: Semantics(
                      label: '水位計，適宜水深 2 至 5 公分',
                      value: waterStatus,
                      child: LayoutBuilder(
                        builder: (context, bounds) {
                          final width = bounds.maxWidth;
                          return Stack(
                            children: [
                              LinearProgressIndicator(
                                value: _waterDepthMm / _capacityMm,
                                minHeight: 10,
                                color: _hasSuitableDepth
                                    ? Colors.lightBlueAccent
                                    : Colors.amberAccent,
                                backgroundColor: Colors.white24,
                              ),
                              Positioned(
                                left: width * _minDepthMm / _capacityMm,
                                width: width * (_maxDepthMm - _minDepthMm) /
                                    _capacityMm,
                                top: 0,
                                bottom: 0,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    border: Border.all(color: Colors.white),
                                    borderRadius: BorderRadius.circular(3),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                  if (_found.contains(0))
                    FilledButton(
                      onPressed: () => setState(() => _gateOpen = !_gateOpen),
                      child: Text(_gateOpen ? '關閉水閘' : '打開水閘'),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
