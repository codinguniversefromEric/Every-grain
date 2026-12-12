import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/field_state.dart';
import '../visuals/scenery/biome_scenery_layer.dart';
import '../visuals/scenery/rainy_field_lane.dart';
import '../visuals/scenery/scenery_atmosphere.dart';

/// A debug page that lets testers preview landscape variants
/// with toggleable day phase and weather conditions.
class SceneryPreviewPage extends StatefulWidget {
  const SceneryPreviewPage({super.key});

  @override
  State<SceneryPreviewPage> createState() => _SceneryPreviewPageState();
}

class _SceneryPreviewPageState extends State<SceneryPreviewPage> {
  DayPhase _dayPhase = DayPhase.afternoon;
  WeatherCondition _weather = WeatherCondition.clear;
  int? _fullscreenIndex;
  double _horizontalDragDistance = 0;

  static const _previewScenes = <LandscapeVariant?>[
    null, // Rainy Field Lane has its own interactive painter.
    ...LandscapeVariant.riceFieldBackgrounds,
  ];
  static const _rainyFieldLaneHint =
      '點天空切換細雨，點稻田驚起白鷺鷥。\n'
      '點屋子開關燈，輕觸或滑過水圳看漣漪。';

  static const _rainyFieldLaneTitle = '雨後的田邊';

  static const _variantLabels = {
    LandscapeVariant.centralPlains: 'Central Plains\n中部平原',
    LandscapeVariant.southPlains: 'South Plains\n南部平原',
    LandscapeVariant.northTerraces: 'North Terraces\n北部梯田',
    LandscapeVariant.centralValley: 'Central Valley\n中部山谷',
    LandscapeVariant.eastRiftValley: 'East Rift Valley\n花東縱谷',
    LandscapeVariant.eastFoothills: 'East Foothills\n東部丘陵',
    LandscapeVariant.northEstuary: 'North Estuary\n北部河口',
    LandscapeVariant.southCoast: 'South Coast\n南部海岸',
    LandscapeVariant.eastCoast: 'East Coast\n東部海岸',
  };

  static const _interactionHints = {
    LandscapeVariant.centralPlains: '點水圳，看水流往下游。',
    LandscapeVariant.southPlains: '點鳳梨田，看葉尖彈動。',
    LandscapeVariant.northTerraces: '點梯田，看水從石階溢下。',
    LandscapeVariant.centralValley: '點河床，讓卵石在水面跳躍。',
    LandscapeVariant.eastRiftValley: '點稻田，看蜻蜓繞圈。',
    LandscapeVariant.eastFoothills: '點金針花，看花瓣散開。',
    LandscapeVariant.northEstuary: '點紅樹林泥灘，看小螃蟹橫移。',
    LandscapeVariant.southCoast: '點潮池，看氣泡浮起。',
    LandscapeVariant.eastCoast: '點礫岸，看碎浪沖過石頭。',
  };

  static const _landscapeReferences = {
    LandscapeVariant.centralPlains: (
      '彰化二水・八堡圳',
      'https://www.iachu.nat.gov.tw/about/WorkStationPage?a=10461&id=144',
    ),
    LandscapeVariant.southPlains: (
      '高雄大樹・鳳梨田',
      'https://www.kcg.gov.tw/News_Video_Content.aspx?n=068B982FDBB4C923&s=9E7AC85F1954DDA8',
    ),
    LandscapeVariant.northTerraces: (
      '新北石門嵩山・石砌梯田',
      'https://www.ca.ntpc.gov.tw/home.jsp?id=103&parentpath=0%2C3%2C101',
    ),
    LandscapeVariant.centralValley: (
      '台中大甲溪・卵礫石河床',
      'https://web.wra.gov.tw/WraLib/wSite/books_63919',
    ),
    LandscapeVariant.eastRiftValley: (
      '台東池上・新開園老田區',
      'https://nchdb.boch.gov.tw/city/TAITUNG/assets/overview/culturalLandscape/20140530000007/',
    ),
    LandscapeVariant.eastFoothills: (
      '花蓮富里六十石山・金針花田',
      'https://www.erv-nsa.gov.tw/zh-tw/Attractions/Detail/58',
    ),
    LandscapeVariant.northEstuary: (
      '新北淡水・紅樹林棧道',
      'https://newtaipei.travel/zh-tw/attractions/detail/109656',
    ),
    LandscapeVariant.southCoast: (
      '屏東恆春・珊瑚礁海岸',
      'https://www.ktnp.gov.tw/News_Content2.aspx?n=85E1E406503C665B&s=AF9EF3A8785FF5A8',
    ),
    LandscapeVariant.eastCoast: (
      '花蓮清水斷崖・礫灘',
      'https://www.taroko.gov.tw/ch/sglarticle/transportation-and-trails',
    ),
  };

  static SceneryBiome _biomeFor(LandscapeVariant v) {
    switch (v) {
      case LandscapeVariant.centralPlains:
      case LandscapeVariant.southPlains:
        return SceneryBiome.plains;
      case LandscapeVariant.northTerraces:
        return SceneryBiome.terraces;
      case LandscapeVariant.centralValley:
      case LandscapeVariant.eastRiftValley:
      case LandscapeVariant.eastFoothills:
        return SceneryBiome.valley;
      case LandscapeVariant.northEstuary:
      case LandscapeVariant.southCoast:
      case LandscapeVariant.eastCoast:
        return SceneryBiome.coast;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_fullscreenIndex case final index?) {
      return _buildFullscreen(index);
    }
    return _buildGrid();
  }

  Widget _buildGrid() {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Scenery Preview'),
        backgroundColor: Colors.black87,
        foregroundColor: Colors.white,
        actions: [
          _buildWeatherMenu(),
          PopupMenuButton<DayPhase>(
            icon: Icon(_dayPhaseIcon(_dayPhase), color: Colors.white),
            onSelected: (phase) => setState(() => _dayPhase = phase),
            itemBuilder: (_) => DayPhase.values.map((p) => PopupMenuItem(
              value: p,
              child: Row(
                children: [
                  Icon(_dayPhaseIcon(p), size: 18),
                  const SizedBox(width: 8),
                  Text(p.name),
                ],
              ),
            )).toList(),
          ),
        ],
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(8),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 275,
          childAspectRatio: 1.0,
          crossAxisSpacing: 6,
          mainAxisSpacing: 6,
        ),
        itemCount: _previewScenes.length,
        itemBuilder: (context, index) {
          final variant = _previewScenes[index];
          return GestureDetector(
            onTap: () => setState(() => _fullscreenIndex = index),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _buildLandscape(variant),
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [
                            Colors.black.withValues(alpha: 0.7),
                            Colors.transparent,
                          ],
                        ),
                      ),
                      child: Text(
                        _sceneLabel(variant),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          height: 1.3,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  String _sceneLabel(LandscapeVariant? variant) =>
      variant == null ? _rainyFieldLaneTitle : _variantLabels[variant] ?? variant.name;

  Widget _buildLandscape(LandscapeVariant? variant, {bool interactive = false}) {
    if (variant == null) return RainyFieldLane(interactive: interactive, dayPhase: _dayPhase);
    final sky = switch (_dayPhase) {
      DayPhase.morning => const [Color(0xFFA6B9C5), Color(0xFFDFE3D5)],
      DayPhase.afternoon => const [Color(0xFF9EADB9), Color(0xFFD8DFDD)],
      DayPhase.evening => const [Color(0xFF737A8C), Color(0xFFCCAC96)],
      DayPhase.night => const [Color(0xFF171F30), Color(0xFF344759)],
    };
    final cloudCover = switch (_weather) {
      WeatherCondition.clear => 0.0,
      WeatherCondition.cloudy => 0.30,
      WeatherCondition.rainy => 0.46,
      WeatherCondition.stormy => 0.64,
    };
    final overcast = _dayPhase == DayPhase.night
        ? const Color(0xFF202632)
        : const Color(0xFF687789);

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.center,
          colors: [
            for (final color in sky) Color.lerp(color, overcast, cloudCover)!,
          ],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          BiomeSceneryLayer(
            biome: _biomeFor(variant),
            dayPhase: _dayPhase,
            weather: _weather,
            variantOverride: variant,
            interactive: interactive,
          ),
          if (interactive)
            SceneryAtmosphere(dayPhase: _dayPhase, weather: _weather),
        ],
      ),
    );
  }

  Widget _buildWeatherMenu() {
    return PopupMenuButton<WeatherCondition>(
      tooltip: '預覽天氣',
      initialValue: _weather,
      iconColor: Colors.white,
      icon: Icon(switch (_weather) {
        WeatherCondition.clear => Icons.wb_sunny_outlined,
        WeatherCondition.cloudy => Icons.cloud_outlined,
        WeatherCondition.rainy => Icons.water_drop_outlined,
        WeatherCondition.stormy => Icons.thunderstorm_outlined,
      }),
      onSelected: (weather) => setState(() => _weather = weather),
      itemBuilder: (_) => const [
        PopupMenuItem(value: WeatherCondition.clear, child: Text('晴天')),
        PopupMenuItem(value: WeatherCondition.cloudy, child: Text('多雲')),
        PopupMenuItem(value: WeatherCondition.rainy, child: Text('下雨')),
        PopupMenuItem(value: WeatherCondition.stormy, child: Text('雷雨')),
      ],
    );
  }

  void _openComparison([LandscapeVariant? variant]) {
    const directory = 'assets/scenery_references';
    const sheets = [
      'plains_and_maokong.jpg',
      'terraces_and_valleys.jpg',
      'foothills_and_coasts.jpg',
    ];
    const quadrants = [
      Alignment.topLeft,
      Alignment.topRight,
      Alignment.bottomLeft,
      Alignment.bottomRight,
    ];
    // The contact sheets still contain the retired Qigu, Maokong and Songboling tiles.
    final variantIndex = variant?.index;
    final index = switch (variantIndex) {
      null => null,
      < 2 => variantIndex,
      2 => 4,
      _ => variantIndex + 3,
    };
    final asset = index == null
        ? '$directory/rainy_field_lane.jpg'
        : '$directory/${sheets[index ~/ quadrants.length]}';
    final alignment = index == null ? null : quadrants[index % quadrants.length];
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => _SceneryComparisonPage(
        title: variant == null ? _rainyFieldLaneTitle : _landscapeReferences[variant]!.$1,
        asset: asset,
        alignment: alignment,
        scene: _buildLandscape(variant),
      ),
    ));
  }

  Widget _buildFullscreen(int index) {
    final variant = _previewScenes[index];
    final (place, source) = _landscapeReferences[variant] ?? (null, null);
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Swipe left/right to navigate variants
          GestureDetector(
            behavior: HitTestBehavior.translucent,
            onHorizontalDragStart: (_) => _horizontalDragDistance = 0,
            onHorizontalDragUpdate: (details) =>
                _horizontalDragDistance += details.delta.dx,
            onHorizontalDragEnd: (details) {
              final velocity = details.primaryVelocity ?? 0;
              final direction = _horizontalDragDistance.abs() >= 56
                  ? _horizontalDragDistance
                  : (velocity.abs() >= 300 ? velocity : 0);
              if (direction < 0 && index + 1 < _previewScenes.length) {
                setState(() => _fullscreenIndex = index + 1);
              } else if (direction > 0 && index > 0) {
                setState(() => _fullscreenIndex = index - 1);
              }
            },
            child: _buildLandscape(variant, interactive: true),
          ),
          // Top bar
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                color: Colors.black.withValues(alpha: 0.4),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: '返回場景總覽',
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => setState(() => _fullscreenIndex = null),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _sceneLabel(variant),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (place != null) Text(place,
                              style: const TextStyle(color: Colors.white70)),
                        ],
                      ),
                    ),
                    if (variant != null) _buildWeatherMenu(),
                    IconButton(
                      tooltip: '畫面對照',
                      icon: const Icon(Icons.compare_outlined, color: Colors.white),
                      onPressed: () => _openComparison(variant),
                    ),
                    if (source != null) IconButton(
                      tooltip: '開啟地景參考',
                      icon: const Icon(Icons.open_in_new, color: Colors.white70),
                      onPressed: () async {
                        final opened = await launchUrl(
                          Uri.parse(source),
                          mode: LaunchMode.externalApplication,
                        );
                        if (!opened && mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('無法開啟地景參考')),
                          );
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Bottom controls
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                color: Colors.black.withValues(alpha: 0.5),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      variant == null ? _rainyFieldLaneHint : _interactionHints[variant]!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white70),
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 8,
                      runSpacing: 4,
                      children: DayPhase.values.map((phase) {
                        final isSelected = phase == _dayPhase;
                        return ChoiceChip(
                          label: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(_dayPhaseIcon(phase), size: 16,
                                color: isSelected ? Colors.black : Colors.white70),
                              const SizedBox(width: 4),
                              Text(phase.name,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: isSelected ? Colors.black : Colors.white70,
                                ),
                              ),
                            ],
                          ),
                          selected: isSelected,
                          onSelected: (_) => setState(() => _dayPhase = phase),
                          selectedColor: Colors.amber,
                          backgroundColor: const Color(0xCC252D23),
                          surfaceTintColor: Colors.transparent,
                          side: BorderSide.none,
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  IconData _dayPhaseIcon(DayPhase phase) {
    switch (phase) {
      case DayPhase.morning: return Icons.wb_twilight;
      case DayPhase.afternoon: return Icons.wb_sunny;
      case DayPhase.evening: return Icons.nights_stay_outlined;
      case DayPhase.night: return Icons.dark_mode;
    }
  }
}

class _SceneryComparisonPage extends StatefulWidget {
  const _SceneryComparisonPage({
    required this.title,
    required this.asset,
    required this.alignment,
    required this.scene,
  });

  final String title;
  final String asset;
  final Alignment? alignment;
  final Widget scene;

  @override
  State<_SceneryComparisonPage> createState() => _SceneryComparisonPageState();
}

class _SceneryComparisonPageState extends State<_SceneryComparisonPage> {
  bool _splitView = true;
  double _split = 0.5;

  @override
  Widget build(BuildContext context) {
    final image = Image.asset(
      widget.asset,
      excludeFromSemantics: true,
      errorBuilder: (_, _, _) => const SizedBox(
        width: 280,
        height: 210,
        child: Center(
          child: Text('參考圖無法顯示', style: TextStyle(color: Colors.white)),
        ),
      ),
    );
    final crop = widget.alignment;
    final reference = FittedBox(
      fit: BoxFit.contain,
      child: crop == null
          ? image
          : ClipRect(
              child: Align(
                alignment: crop,
                widthFactor: 0.5,
                heightFactor: 0.5,
                child: image,
              ),
            ),
    );

    return Scaffold(
      backgroundColor: const Color(0xFF171C1B),
      appBar: AppBar(
        backgroundColor: const Color(0xFF171C1B),
        foregroundColor: Colors.white,
        title: Text(widget.title),
        actions: [
          IconButton(
            tooltip: _splitView ? '並列對照' : '疊圖對照',
            icon: Icon(_splitView ? Icons.view_column_outlined : Icons.compare),
            onPressed: () => setState(() => _splitView = !_splitView),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: _splitView ? _buildSplitView(reference) : _buildPair(reference),
        ),
      ),
    );
  }

  Widget _buildSplitView(Widget reference) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('構圖參考圖（生成）', style: TextStyle(color: Colors.white)),
            Text('程式繪製', style: TextStyle(color: Colors.white)),
          ],
        ),
        const SizedBox(height: 6),
        Expanded(
          child: Center(
            child: _frame(
              LayoutBuilder(
                builder: (context, constraints) {
                  final splitX = constraints.maxWidth * _split;
                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      SizedBox.expand(
                        key: const ValueKey('comparison_scene'),
                        child: widget.scene,
                      ),
                      Positioned(
                        left: 0,
                        top: 0,
                        bottom: 0,
                        width: splitX,
                        child: ClipRect(
                          child: OverflowBox(
                            alignment: Alignment.centerLeft,
                            minWidth: constraints.maxWidth,
                            maxWidth: constraints.maxWidth,
                            child: reference,
                          ),
                        ),
                      ),
                      if (_split > 0 && _split < 1)
                        Positioned(
                          left: splitX - 1,
                          top: 0,
                          bottom: 0,
                          width: 2,
                          child: const ColoredBox(color: Colors.white),
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
        Semantics(
          label: '參考圖與程式畫面的分界',
          child: Slider(
            value: _split,
            onChanged: (value) => setState(() => _split = value),
          ),
        ),
      ],
    );
  }

  Widget _buildPair(Widget reference) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final sideBySide = constraints.maxWidth >= 650;
        return Flex(
          direction: sideBySide ? Axis.horizontal : Axis.vertical,
          children: [
            Expanded(child: _panel('構圖參考圖（生成）', reference)),
            SizedBox(
              width: sideBySide ? 12 : 0,
              height: sideBySide ? 0 : 12,
            ),
            Expanded(child: _panel('程式繪製', widget.scene)),
          ],
        );
      },
    );
  }

  Widget _panel(String caption, Widget content) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(caption, style: const TextStyle(color: Colors.white)),
        const SizedBox(height: 6),
        Flexible(child: _frame(content)),
      ],
    );
  }

  Widget _frame(Widget content) {
    return AspectRatio(
      aspectRatio: 4 / 3,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: ColoredBox(color: Colors.black, child: content),
      ),
    );
  }
}
