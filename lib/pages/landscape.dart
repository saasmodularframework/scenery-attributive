import 'dart:ui' as ui;

import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animation_plus/flutter_animation_plus.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';

import '../data/ecosystems.dart';
import '../data/gallery_filters.dart';
import '../l10n/app_strings.dart';
import '../models/ecosystem.dart';
import '../services/core_image_engine.dart';
import '../services/kaleidoscope_service.dart';
import '../widgets/filter_grid.dart';
import '../widgets/gallery_fallback_fx.dart';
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

class _SpriteHue {
  final double hue, contrastHue;
  const _SpriteHue(this.hue, this.contrastHue);
}

const Map<String, _SpriteHue> _spriteHues = {
  'flora': _SpriteHue(345, 95),
  'subsurface-conveyance': _SpriteHue(205, 25), 
  'cloud-flora': _SpriteHue(265, 48), 
  'seagrass-meadow': _SpriteHue(165, 10), 
  'tropical-savanna': _SpriteHue(38, 210),
  'desert-fauna': _SpriteHue(18, 180),
  'canopy-epiphytic': _SpriteHue(125, 340), 
};
const _SpriteHue _defaultHue = _SpriteHue(290, 95);

_SpriteHue _hueOf(String slug) => _spriteHues[slug] ?? _defaultHue;

Color _soft(double hue, double light, {double saturation = 0.30}) =>
    HSLColor.fromAHSL(1, hue, saturation, light).toColor();

List<Color> _shades(String slug) {
  final h = _hueOf(slug).hue;
  return [for (final l in const [0.30, 0.40, 0.50, 0.60]) _soft(h, l)];
}

Color landscapeContrast(String slug) => _soft(_hueOf(slug).contrastHue, 0.58, saturation: 0.34);

List<Color> landscapePalette(String slug) => _shades(slug);

Gradient landscapeGradient(String slug) {
  final c = landscapePalette(slug);
  return SweepGradient(colors: [...c, c.first]);
}

class SpriteStripes extends StatelessWidget {
  final String slug;
  const SpriteStripes(this.slug, {super.key});

  @override
  Widget build(BuildContext context) => SizedBox.expand(
        child: CustomPaint(painter: _StripesPainter(slug, landscapePalette(slug), landscapeContrast(slug))),
      );
}

class _StripesPainter extends CustomPainter {
  final String slug;
  final List<Color> shades;
  final Color contrast;
  const _StripesPainter(this.slug, this.shades, this.contrast);

  static const int _period = 10;
  static const List<int> _ramp = [0, 1, 2, 3, 2, 1, 0, 1, 2];

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || shades.isEmpty) return;
    final stripe = size.longestSide / 12;
    final reach = size.longestSide * 1.5;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(-0.785398); // 45 degrees
    final n = (reach / stripe).ceil();
    for (var k = -n; k <= n; k++) {
      final i = ((k % _period) + _period) % _period;
      final color = i == 0 ? contrast : shades[_ramp[i - 1] % shades.length];
      canvas.drawRect(
        Rect.fromLTWH(k * stripe, -reach, stripe + 0.5, reach * 2),
        Paint()..color = color,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _StripesPainter old) =>
      old.slug != slug || old.contrast != contrast || old.shades != shades;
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
                  SpriteStripes(e.slug),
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

  ui.Image? originalSheet,

  GalleryFilter? filter,
}) {
  return Navigator.of(context, rootNavigator: true).push<void>(
    PageRouteBuilder<void>(
      opaque: true,
      fullscreenDialog: true,
      transitionDuration: const Duration(milliseconds: 250),
      reverseTransitionDuration: const Duration(milliseconds: 180),
      pageBuilder: (_, __, ___) => _FullPageViewer(ecosystem: ecosystem, sheet: sheet, originalSheet: originalSheet, frame: frame, filter: filter),
      transitionsBuilder: (_, a, __, child) => FadeTransition(opacity: a, child: child),
    ),
  );
}

class _FullPageViewer extends StatefulWidget {
  final Ecosystem ecosystem;
  final ui.Image sheet;
  final ui.Image? originalSheet;
  final int frame;
  final GalleryFilter? filter;
  const _FullPageViewer({required this.ecosystem, required this.sheet, required this.frame, this.originalSheet, this.filter});

  @override
  State<_FullPageViewer> createState() => _FullPageViewerState();
}

class _FullPageViewerState extends State<_FullPageViewer> {
  static const double _minScale = 1, _maxScale = 8;
  final _tc = TransformationController();
  final _panelScroll = ScrollController();
  late int _frame = widget.frame;
  late ui.Image _sheet = widget.sheet;
  late final ui.Image _original = widget.originalSheet ?? widget.sheet;
  late GalleryFilter _filter = widget.filter ?? originalFilter;
  bool _panelOpen = true;
  bool _busy = false;
  int _token = 0;
  Offset _lastTap = Offset.zero;

  @override
  void dispose() {
    _tc.dispose();
    _panelScroll.dispose();
    super.dispose();
  }

  Future<void> _selectFilter(GalleryFilter f) async {
    final token = ++_token;
    setState(() {
      _filter = f;
      _busy = false;
    });
    if (f.id == originalFilter.id || !coreImageSupported) {
      setState(() => _sheet = _original);
      return;
    }
    setState(() => _busy = true);
    try {
      final img = await applyCoreImage(f.id, widget.ecosystem.spritePath);
      if (!mounted || token != _token) return;
      setState(() => _sheet = img ?? _original);
    } catch (err) {
      debugPrint('Viewer: CoreImage ${f.id} failed: $err');
      if (mounted && token == _token) setState(() => _sheet = _original);
    } finally {
      if (mounted && token == _token) setState(() => _busy = false);
    }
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

  Widget _decorated(Widget c) =>
      (!coreImageSupported && _filter.id != originalFilter.id) ? galleryFallbackFx(_filter.id, c) : c;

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
              Positioned.fill(child: SpriteStripes(e.slug)),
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
                      child: Stack(fit: StackFit.expand, children: [
                        SpriteStripes(e.slug),
                        _decorated(
                          SizedBox.expand(
                            child: CustomPaint(
                              painter: SpriteFramePainter(
                                sheet: _sheet,
                                ecosystem: e,
                                frame: _frame,
                                quality: FilterQuality.high,
                              ),
                            ),
                          ),
                        ),
                      ]),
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
                      Tooltip(
                        message: _filter.title,
                        child: DecoratedBox(
                          decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
                          child: Padding(padding: const EdgeInsets.all(8), child: Icon(_filter.icon, size: 20, color: Colors.white)),
                        ),
                      ),
                      const SizedBox(width: 8),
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
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    if (_panelOpen)
                      ConstrainedBox(
                        constraints: BoxConstraints(maxHeight: size.height * 0.36),
                        child: Material(
                          color: Colors.black.withValues(alpha: 0.72),
                          child: Column(mainAxisSize: MainAxisSize.min, children: [
                            SizedBox(height: 3, child: _busy ? const LinearProgressIndicator() : null),
                            Flexible(
                              child: Scrollbar(
                                controller: _panelScroll,
                                thumbVisibility: true,
                                child: SingleChildScrollView(
                                  controller: _panelScroll,
                                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                                  child: Align(
                                    alignment: Alignment.centerLeft,
                                    child: FilterGrid(selected: _filter, onSelect: _selectFilter),
                                  ),
                                ),
                              ),
                            ),
                          ]),
                        ),
                      ),
                    Padding(
                      padding: const EdgeInsets.only(top: 8, bottom: 16),
                      child: Material(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(28),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          IconButton(tooltip: context.tr('prev'), color: Colors.white, icon: const Icon(Icons.chevron_left), onPressed: () => _step(-1)),
                          IconButton(tooltip: 'Zoom out', color: Colors.white, icon: const Icon(Icons.zoom_out), onPressed: () => _zoomBy(1 / 1.5, size)),
                          IconButton(tooltip: 'Reset', color: Colors.white, icon: const Icon(Icons.center_focus_strong), onPressed: () => setState(() => _tc.value = Matrix4.identity())),
                          IconButton(tooltip: 'Zoom in', color: Colors.white, icon: const Icon(Icons.zoom_in), onPressed: () => _zoomBy(1.5, size)),
                          IconButton(
                            tooltip: _panelOpen ? 'Hide filters' : 'Show filters',
                            color: Colors.white,
                            icon: Icon(_panelOpen ? Icons.filter_list_off : Icons.filter_list),
                            onPressed: () => setState(() => _panelOpen = !_panelOpen),
                          ),
                          IconButton(tooltip: context.tr('next'), color: Colors.white, icon: const Icon(Icons.chevron_right), onPressed: () => _step(1)),
                        ]),
                      ),
                    ),
                  ]),
                ),
              ),
            ]);
          }),
        ),
      ),
    );
  }
}
