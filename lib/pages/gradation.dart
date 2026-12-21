import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_radar_animation/flutter_radar_animation.dart';
import 'package:reorderable_staggered_scroll_view/reorderable_staggered_scroll_view.dart';

import '../data/ecosystems.dart';
import '../l10n/app_strings.dart';
import '../models/ecosystem.dart';
import '../widgets/page_shell.dart';
import 'landscape.dart' show SpriteFramePainter;

class GradationPage extends StatefulWidget {
  const GradationPage({super.key});

  static const int tileCount = 30; 

  @override
  State<GradationPage> createState() => _GradationPageState();
}

enum _Shape { triangle, square, octagon }

class _GradationPageState extends State<GradationPage> {
  static const _mixed = [_Shape.triangle, _Shape.square, _Shape.octagon];
  static const _modeNames = ['Mixed', 'Triangle', 'Square', 'Octagon'];

  static const _palette = [
    Color(0xFF382C3E),
    Color(0xFF2F3D3E),
    Color(0xFF767468),
    Color(0xFF534778),
    Color(0xFF414B3C),
  ];
  static Color _p(int i) => _palette[i % _palette.length];
  static const _sizes = [(1, 1), (2, 2), (1, 2), (2, 1), (1, 1), (2, 2)];

  final List<Ecosystem> _scenes = getEcosystems();
  final Map<String, ui.Image> _sheets = {};
  final ValueNotifier<int> _tick = ValueNotifier<int>(0);
  Timer? _timer;
  bool _loadFailed = false;
  final ValueNotifier<int> _modeN = ValueNotifier<int>(0); 
  final ValueNotifier<int> _sheetsN = ValueNotifier<int>(0);
  int get _mode => _modeN.value;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 220), (_) => _tick.value++);
    _loadSheets();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _tick.dispose();
    _modeN.dispose();
    _sheetsN.dispose();
    super.dispose();
  }

  Future<void> _loadSheets() async {
    try {
      for (final e in _scenes) {
        final data = await rootBundle.load(e.spritePath);
        final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
        final f = await codec.getNextFrame();
        if (!mounted) return;
        _sheets[e.spritePath] = f.image;
        _sheetsN.value++;
        setState(() {});
      }
    } catch (err) {
      debugPrint('Gradation: sprite load failed: $err');
      if (mounted) setState(() => _loadFailed = true);
    }
  }

  _Shape _shapeFor(int i) => _mode == 0 ? _mixed[i % 3] : _Shape.values[_mode - 1];

  int _columns(double w) => w < 520 ? 2 : (w < 900 ? 4 : (w < 1300 ? 6 : 8));

  Widget _radar(int i, double side, _Shape shape) {
    final radar = RadarAnimation(
      size: side,
      key: ValueKey('radar-$i-${shape.name}'),
      sweepColor: _p(i),
      backgroundColor: Colors.transparent,
      sweepStyle: RadarSweepStyle.gradient,
      radarShape: shape == _Shape.octagon ? RadarShape.octagon : RadarShape.square,
      showCircles: true,
      numberOfCircles: 3,
      circleColor: _p(i + 2),
      pulseEffect: i.isEven,
      pulseScale: 1.08,
      fadeEdges: true,
      gradientColors: [_p(i), _p(i + 3)],
      reverse: i.isOdd,
      duration: Duration(seconds: 2 + i % 3),
    );
    if (shape != _Shape.triangle) return radar;
    return Stack(children: [
      ClipPath(clipper: _TriangleClipper(), child: radar),
      CustomPaint(size: Size.square(side), painter: _TriangleOutline(_p(i + 1))),
    ]);
  }

  Widget _tile(int i) => ListenableBuilder(
        listenable: Listenable.merge([_modeN, _sheetsN]),
        builder: (context, _) => _tileBody(i),
      );

  Widget _tileBody(int i) {
    final e = _scenes[i % _scenes.length];
    final round = i ~/ _scenes.length;
    final base = (round * 5 + i % _scenes.length) % e.spriteTotalFrames;
    final shape = _shapeFor(i);
    final spritePad = shape == _Shape.triangle
        ? (l: .27, t: .40, r: .27, b: .12)
        : shape == _Shape.square
            ? (l: .10, t: .10, r: .10, b: .10)
            : (l: .18, t: .18, r: .18, b: .18);

    return LayoutBuilder(builder: (context, box) {
      final short = box.biggest.shortestSide;
      final side = ((short.isFinite ? short : 160.0) - 8).clamp(40.0, 600.0).toDouble();
      final sheet = _sheets[e.spritePath];
      return Center(
        child: SizedBox(
          width: side,
          height: side,
          child: Stack(alignment: Alignment.center, children: [
            _radar(i, side, shape),
            if (sheet != null)
              Padding(
                padding: EdgeInsets.fromLTRB(
                    side * spritePad.l, side * spritePad.t, side * spritePad.r, side * spritePad.b),
                child: ValueListenableBuilder<int>(
                  valueListenable: _tick,
                  builder: (_, t, __) => CustomPaint(
                    size: Size.infinite,
                    painter: SpriteFramePainter(
                      sheet: sheet,
                      ecosystem: e,
                      frame: (base + t) % e.spriteTotalFrames,
                    ),
                  ),
                ),
              ),
          ]),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return PageShell(
      slug: 'gradation',
      title: context.tr('gradation'),
      crumbs: [context.tr('gradation')],
      busy: _sheets.isEmpty && !_loadFailed,
      child: LayoutBuilder(builder: (context, box) {
        final cols = _columns(box.maxWidth);
        return Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
            child: Column(children: [
              Text('${GradationPage.tileCount} sprites · radar animation · drag to reorder',
                  style: t.titleMedium, textAlign: TextAlign.center),
              const SizedBox(height: 8),
              Wrap(spacing: 8, runSpacing: 4, alignment: WrapAlignment.center, children: [
                for (var m = 0; m < _modeNames.length; m++)
                  ChoiceChip(
                    label: Text(_modeNames[m]),
                    selected: _mode == m,
                    onSelected: (_) {
                      _modeN.value = m;
                      setState(() {});
                    },
                  ),
              ]),
            ]),
          ),
          Expanded(
            child: _loadFailed
                ? const Center(child: Text('Sprites could not be loaded.'))
                : ReorderableStaggeredScrollView.grid(
                    enable: true,
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 96),
                    scrollDirection: Axis.vertical,
                    physics: const BouncingScrollPhysics(),
                    crossAxisCount: cols,
                    isLongPressDraggable: false, // plain mouse drag starts immediately
                    onDragEnd: (details, item) => debugPrint('Gradation: moved ${item.key}'),
                    children: List.generate(
                      GradationPage.tileCount,
                      (i) => ReorderableStaggeredScrollViewGridCountItem(
                        key: ValueKey('radar-$i'),
                        mainAxisCellCount: _sizes[i % _sizes.length].$2,
                        crossAxisCellCount: _sizes[i % _sizes.length].$1,
                        widget: _tile(i),
                      ),
                    ),
                  ),
          ),
        ]);
      }),
    );
  }
}

class _TriangleClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size s) => Path()
    ..moveTo(s.width / 2, 0)
    ..lineTo(s.width, s.height)
    ..lineTo(0, s.height)
    ..close();

  @override
  bool shouldReclip(covariant CustomClipper<Path> old) => false;
}

class _TriangleOutline extends CustomPainter {
  final Color color;
  const _TriangleOutline(this.color);

  @override
  void paint(Canvas canvas, Size s) {
    canvas.drawPath(
      _TriangleClipper().getClip(s),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(covariant _TriangleOutline old) => old.color != color;
}
