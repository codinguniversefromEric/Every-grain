import 'package:material_ui/material_ui.dart';

class SceneryComparisonPage extends StatefulWidget {
  const SceneryComparisonPage({
    super.key,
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
  State<SceneryComparisonPage> createState() => _SceneryComparisonPageState();
}

class _SceneryComparisonPageState extends State<SceneryComparisonPage> {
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
