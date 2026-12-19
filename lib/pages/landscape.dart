import 'dart:ui' as ui;

import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animation_plus/flutter_animation_plus.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';

import '../data/ecosystems.dart';
import '../l10n/app_strings.dart';
import '../models/ecosystem.dart';
import '../services/kaleidoscope_service.dart';
import '../widgets/page_shell.dart';

IconData landscapeIcon(String slug) {
  switch (slug) {
    case 'flora':
      return MaterialCommunityIcons.flower;
    case 'subsurface-conveyance':
      return MaterialCommunityIcons.waves;
    case 'cloud-flora':
      return MaterialCommunityIcons.weather_fog;
    case 'seagrass-meadow':
      return MaterialCommunityIcons.sprout;
    case 'tropical-savanna':
      return MaterialCommunityIcons.tree;
    case 'desert-fauna':
      return MaterialCommunityIcons.cactus;
    case 'canopy-epiphytic':
      return MaterialCommunityIcons.leaf;
    default:
      return MaterialCommunityIcons.image_filter_hdr;
  }
}

List<Color> landscapePalette(String slug) {
  switch (slug) {
    case 'flora':
      return const [Color(0xFFFF6F61), Color(0xFFFFC857), Color(0xFF8AC926), Color(0xFF1982C4)];
    case 'subsurface-conveyance':
      return const [Color(0xFF00B4D8), Color(0xFF0077B6), Color(0xFF7209B7), Color(0xFF4CC9F0)];
    case 'cloud-flora':
      return const [Color(0xFFB8C0FF), Color(0xFFE7C6FF), Color(0xFFBBD0FF), Color(0xFFFFD6FF)];
    case 'seagrass-meadow':
      return const [Color(0xFF06D6A0), Color(0xFF118AB2), Color(0xFFEFEA5A), Color(0xFF073B4C)];
    case 'tropical-savanna':
      return const [Color(0xFFF77F00), Color(0xFFFCBF49), Color(0xFFD62828), Color(0xFF6A994E)];
    case 'desert-fauna':
      return const [Color(0xFFE76F51), Color(0xFFF4A261), Color(0xFFE9C46A), Color(0xFF9C4A1A)];
    case 'canopy-epiphytic':
      return const [Color(0xFF2D6A4F), Color(0xFFB7E4C7), Color(0xFFFF70A6), Color(0xFF40916C)];
    default:
      return const [Color(0xFF6D597A), Color(0xFFB56576), Color(0xFFE56B6F), Color(0xFFEAAC8B)];
  }
}

Gradient landscapeGradient(String slug) {
  final c = landscapePalette(slug);
  return SweepGradient(colors: [...c, c.first]);
}

class LandscapePage extends StatefulWidget {
  const LandscapePage({super.key});

  @override
  State<LandscapePage> createState() => _LandscapePageState();
}

class _LandscapePageState extends State<LandscapePage> {
  final List<Ecosystem> _scenes = getEcosystems();
  final Map<String, ui.Image> _sheets = {};
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _loadSheets();
  }

  Future<void> _loadSheets() async {
    try {
      for (final e in _scenes) {
        final data = await rootBundle.load(e.spritePath);
        final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
        final frame = await codec.getNextFrame();
        if (!mounted) return;
        setState(() => _sheets[e.spritePath] = frame.image);
      }
    } catch (err) {
      debugPrint('Landscape: sprite load failed: $err');
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final total = _scenes.fold<int>(0, (s, e) => s + e.spriteTotalFrames);
    final t = Theme.of(context).textTheme;

    return KaleidoscopeService.scope(
      module: 'landscape',
      page: '/landscape',
      child: PageShell(
        slug: 'landscape',
        title: context.tr('landscape'),
        crumbs: [context.tr('landscape')],
        busy: _sheets.isEmpty && !_failed,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                child: Text(
                  '$total images · ${_scenes.length} sprites. Tap an image to zoom full page.',
                  style: t.titleMedium?.copyWith(color: Colors.white),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            if (_failed)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: Text('Sprites could not be loaded.', style: TextStyle(color: Colors.white))),
                ),
              ),
            for (final e in _scenes) ..._sprite(context, e),
            const SliverToBoxAdapter(child: SizedBox(height: 110)),
          ],
        ),
      ),
    );
  }

  List<Widget> _sprite(BuildContext context, Ecosystem e) {
    final sheet = _sheets[e.spritePath];
    if (sheet == null) return const [];
    final aspect = (sheet.width / e.spriteColumns) / (sheet.height / e.spriteRows);

    return [
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
          child: Row(children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                gradient: landscapeGradient(e.slug),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white70, width: 1.5),
              ),
              child: Icon(landscapeIcon(e.slug), size: 20, color: Colors.white),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: AutoSizeText(
                '${e.title} · ${e.spriteTotalFrames} frames',
                maxLines: 1,
                minFontSize: 12,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 18),
              ),
            ),
          ]),
        ),
      ),
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        sliver: SliverGrid(
          gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 170,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: aspect,
          ),
          delegate: SliverChildBuilderDelegate(
            (context, i) => _FrameTile(
              key: ValueKey('${e.slug}-$i'),
              ecosystem: e,
              sheet: sheet,
              frame: i,
              onTap: () => showSpriteViewer(context, ecosystem: e, sheet: sheet, frame: i),
            ),
            childCount: e.spriteTotalFrames,
          ),
        ),
      ),
    ];
  }
}

class _FrameTile extends StatelessWidget {
  final Ecosystem ecosystem;
  final ui.Image sheet;
  final int frame;
  final VoidCallback onTap;

  const _FrameTile({
    super.key,
    required this.ecosystem,
    required this.sheet,
    required this.frame,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final e = ecosystem;
    return Semantics(
      button: true,
      label: '${e.title} frame ${frame + 1}',
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withValues(alpha: 0.8), width: 2),
            color: landscapePalette(e.slug).first,
            boxShadow: const [BoxShadow(blurRadius: 6, color: Colors.black38, offset: Offset(0, 2))],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: KaleidoscopeAnimation(
              duration: const Duration(seconds: 1),
              repeat: false,
              child: SizedBox.expand(
                child: Stack(fit: StackFit.expand, children: [
                  DecoratedBox(decoration: BoxDecoration(gradient: landscapeGradient(e.slug))),
                  CustomPaint(painter: SpriteFramePainter(sheet: sheet, ecosystem: e, frame: frame)),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class SpriteFramePainter extends CustomPainter {
  final ui.Image sheet;
  final Ecosystem ecosystem;
  final int frame;
  final FilterQuality quality;

  const SpriteFramePainter({
    required this.sheet,
    required this.ecosystem,
    required this.frame,
    this.quality = FilterQuality.medium,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final cols = ecosystem.spriteColumns;
    final rows = ecosystem.spriteRows;
    final fw = sheet.width / cols;
    final fh = sheet.height / rows;
    final src = Rect.fromLTWH((frame % cols) * fw, (frame ~/ cols) * fh, fw, fh);

    // BoxFit.contain, centered.
    final scale = (size.width / fw) < (size.height / fh) ? size.width / fw : size.height / fh;
    final dw = fw * scale, dh = fh * scale;
    final dst = Rect.fromLTWH((size.width - dw) / 2, (size.height - dh) / 2, dw, dh);
    canvas.drawImageRect(sheet, src, dst, Paint()..filterQuality = quality);
  }

  @override
  bool shouldRepaint(covariant SpriteFramePainter old) =>
      old.sheet != sheet || old.frame != frame || old.ecosystem != ecosystem || old.quality != quality;
}

Future<void> showSpriteViewer(
  BuildContext context, {
  required Ecosystem ecosystem,
  required ui.Image sheet,
  required int frame,
  Widget Function(Widget child)? decorate,
}) {
  return Navigator.of(context, rootNavigator: true).push<void>(
    PageRouteBuilder<void>(
      opaque: true,
      fullscreenDialog: true,
      transitionDuration: const Duration(milliseconds: 250),
      reverseTransitionDuration: const Duration(milliseconds: 180),
      pageBuilder: (_, __, ___) => _FullPageViewer(ecosystem: ecosystem, sheet: sheet, frame: frame, decorate: decorate),
      transitionsBuilder: (_, a, __, child) => FadeTransition(opacity: a, child: child),
    ),
  );
}

class _FullPageViewer extends StatefulWidget {
  final Ecosystem ecosystem;
  final ui.Image sheet;
  final int frame;
  final Widget Function(Widget child)? decorate;
  const _FullPageViewer({required this.ecosystem, required this.sheet, required this.frame, this.decorate});

  @override
  State<_FullPageViewer> createState() => _FullPageViewerState();
}

class _FullPageViewerState extends State<_FullPageViewer> {
  static const double _minScale = 1, _maxScale = 8;
  final _tc = TransformationController();
  late int _frame = widget.frame;
  Offset _lastTap = Offset.zero;

  @override
  void dispose() {
    _tc.dispose();
    super.dispose();
  }

  double get _scale => _tc.value.getMaxScaleOnAxis();

  void _zoomBy(double factor, Size box) {
    final target = (_scale * factor).clamp(_minScale, _maxScale);
    final f = target / _scale;
    final c = Offset(box.width / 2, box.height / 2);

    final m = Matrix4.identity()
      ..translate(c.dx, c.dy)
      ..scale(f)
      ..translate(-c.dx, -c.dy);
    setState(() => _tc.value = m * _tc.value);
    if (target <= _minScale) _tc.value = Matrix4.identity();
  }

  void _doubleTap() {
    setState(() {
      if (_scale > 1.01) {
        _tc.value = Matrix4.identity();
      } else {
        const s = 3.0;
        _tc.value = Matrix4.identity()
          ..translate(-_lastTap.dx * (s - 1), -_lastTap.dy * (s - 1))
          ..scale(s);
      }
    });
  }

  Widget _decorated(Widget c) => widget.decorate == null ? c : widget.decorate!(c);

  void _step(int d) {
    final n = widget.ecosystem.spriteTotalFrames;
    setState(() {
      _frame = (_frame + d) % n;
      if (_frame < 0) _frame += n;
      _tc.value = Matrix4.identity();
    });
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.ecosystem;
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): () => Navigator.of(context).maybePop(),
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () => _step(-1),
        const SingleActivator(LogicalKeyboardKey.arrowRight): () => _step(1),
        const SingleActivator(LogicalKeyboardKey.equal): () => _zoomBy(1.5, MediaQuery.sizeOf(context)),
        const SingleActivator(LogicalKeyboardKey.minus): () => _zoomBy(1 / 1.5, MediaQuery.sizeOf(context)),
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          backgroundColor: Colors.black,
          body: LayoutBuilder(builder: (context, box) {
            final size = Size(box.maxWidth, box.maxHeight);
            return Stack(children: [
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(gradient: landscapeGradient(e.slug)),
                ),
              ),
              Positioned.fill(
                child: GestureDetector(
                  onDoubleTapDown: (d) => _lastTap = d.localPosition,
                  onDoubleTap: _doubleTap,
                  child: InteractiveViewer(
                    transformationController: _tc,
                    minScale: _minScale,
                    maxScale: _maxScale,
                    child: KaleidoscopeAnimation(
                      key: ValueKey(_frame),
                      duration: const Duration(seconds: 1),
                      repeat: false,
                      child: _decorated(
                        SizedBox.expand(
                          child: CustomPaint(
                            painter: SpriteFramePainter(
                              sheet: widget.sheet,
                              ecosystem: e,
                              frame: _frame,
                              quality: FilterQuality.high,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
  
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 8, 0),
                    child: Row(children: [
                      Icon(landscapeIcon(e.slug), color: Colors.white, size: 22),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${e.title} · ${_frame + 1}/${e.spriteTotalFrames}',
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16, shadows: [Shadow(blurRadius: 6)]),
                        ),
                      ),
                      IconButton.filledTonal(
                        tooltip: context.tr('Close'),
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.of(context).maybePop(),
                      ),
                    ]),
                  ),
                ),
              ),
   
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Center(
                      child: Material(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(28),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          IconButton(tooltip: context.tr('prev'), color: Colors.white, icon: const Icon(Icons.chevron_left), onPressed: () => _step(-1)),
                          IconButton(tooltip: 'Zoom out', color: Colors.white, icon: const Icon(Icons.zoom_out), onPressed: () => _zoomBy(1 / 1.5, size)),
                          IconButton(tooltip: 'Reset', color: Colors.white, icon: const Icon(Icons.center_focus_strong), onPressed: () => setState(() => _tc.value = Matrix4.identity())),
                          IconButton(tooltip: 'Zoom in', color: Colors.white, icon: const Icon(Icons.zoom_in), onPressed: () => _zoomBy(1.5, size)),
                          IconButton(tooltip: context.tr('next'), color: Colors.white, icon: const Icon(Icons.chevron_right), onPressed: () => _step(1)),
                        ]),
                      ),
                    ),
                  ),
                ),
              ),
            ]);
          }),
        ),
      ),
    );
  }
}
