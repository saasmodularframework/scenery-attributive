import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/ecosystems.dart';
import '../data/gallery_filters.dart';
import '../l10n/app_strings.dart';
import '../models/ecosystem.dart';
import '../services/core_image_engine.dart';
import '../services/kaleidoscope_service.dart';
import '../widgets/gallery_fallback_fx.dart';
import '../widgets/page_shell.dart';
import 'landscape.dart' show SpriteFramePainter, landscapeIcon, showSpriteViewer;

class GalleryPage extends StatefulWidget {
  const GalleryPage({super.key});

  static const int imageCount = 30;

  @override
  State<GalleryPage> createState() => _GalleryPageState();
}

class _GalleryPageState extends State<GalleryPage> {
  final List<Ecosystem> _scenes = getEcosystems();
  final Map<String, ui.Image> _original = {};
  Map<String, ui.Image> _filtered = {};
  GalleryFilter _selected = originalFilter;
  bool _loadFailed = false;
  bool _busy = false;
  int _token = 0;

  ({Ecosystem e, int frame}) _tile(int i) {
    final e = _scenes[i % _scenes.length];
    final round = i ~/ _scenes.length;
    return (e: e, frame: (round * 5 + i % _scenes.length) % e.spriteTotalFrames);
  }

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
        final f = await codec.getNextFrame();
        if (!mounted) return;
        setState(() => _original[e.spritePath] = f.image);
      }
    } catch (err) {
      debugPrint('Gallery: sprite load failed: $err');
      if (mounted) setState(() => _loadFailed = true);
    }
  }

  Future<void> _select(GalleryFilter f) async {
    final token = ++_token;
    setState(() {
      _selected = f;
      _filtered = {};
      _busy = false;
    });
    if (f.id == originalFilter.id || !coreImageSupported) return;

    setState(() => _busy = true);
    final out = <String, ui.Image>{};
    try {

      for (final e in _scenes) {
        final img = await applyCoreImage(f.id, e.spritePath);
        if (token != _token) return; 
        if (img != null) out[e.spritePath] = img;
      }
      if (!mounted) return;
      setState(() => _filtered = out);
    } catch (err) {
      debugPrint('Gallery: CoreImage ${f.id} failed: $err');
      if (mounted && token == _token) {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          SnackBar(content: Text('${f.title} could not be applied, showing the original.')),
        );
      }
    } finally {
      if (mounted && token == _token) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final native = coreImageSupported;
    return KaleidoscopeService.scope(
      module: 'gallery',
      page: '/gallery',
      child: PageShell(
        slug: 'gallery',
        title: context.tr('gallery'),
        crumbs: [context.tr('gallery')],
        busy: _original.isEmpty && !_loadFailed,
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Text(
              '${GalleryPage.imageCount} images · ${galleryFilters.length} filters · ${_selected.title}',
              style: t.titleMedium?.copyWith(color: Colors.white),
              textAlign: TextAlign.center,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              native
                  ? 'Rendered by CoreImage (flutter_core_image_filters).'
                  : 'CoreImage runs on iOS and macOS only; this platform shows a visual approximation.',
              style: t.bodySmall?.copyWith(color: Colors.white70),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 8),
          _FilterBar(selected: _selected, onSelect: _select),
          SizedBox(height: 3, child: _busy ? const LinearProgressIndicator() : null),
          Expanded(
            child: _loadFailed
                ? const Center(child: Text('Sprites could not be loaded.', style: TextStyle(color: Colors.white)))
                : GridView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
                    gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 180,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.82,
                    ),
                    itemCount: GalleryPage.imageCount,
                    itemBuilder: (context, i) {
                      final tile = _tile(i);
                      final original = _original[tile.e.spritePath];
                      if (original == null) return const SizedBox.shrink();
                      final nativeSheet = _filtered[tile.e.spritePath];
                      final decorate = (!native && _selected.id != originalFilter.id)
                          ? (Widget c) => galleryFallbackFx(_selected.id, c)
                          : null;
                      return _GalleryTile(
                        index: i + 1,
                        ecosystem: tile.e,
                        sheet: nativeSheet ?? original,
                        frame: tile.frame,
                        filter: _selected,
                        decorate: decorate,
                      );
                    },
                  ),
          ),
        ]),
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  final GalleryFilter selected;
  final ValueChanged<GalleryFilter> onSelect;
  const _FilterBar({required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final all = [originalFilter, ...galleryFilters];
    final cs = Theme.of(context).colorScheme;
    return SizedBox(
      height: 84,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: all.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final f = all[i];
          final on = f.id == selected.id;
          return Semantics(
            button: true,
            selected: on,
            label: f.title,
            child: Material(
              color: on ? cs.primary : Colors.black45,
              borderRadius: BorderRadius.circular(14),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => onSelect(f),
                child: Container(
                  width: 82,
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: on ? Colors.white : Colors.white24, width: on ? 2 : 1),
                  ),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(f.icon, size: 26, color: on ? cs.onPrimary : Colors.white),
                    const SizedBox(height: 6),
                    Text(
                      f.title,
                      maxLines: 2,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11, height: 1.1, fontWeight: FontWeight.w700, color: on ? cs.onPrimary : Colors.white),
                    ),
                  ]),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _GalleryTile extends StatelessWidget {
  final int index, frame;
  final Ecosystem ecosystem;
  final ui.Image sheet;
  final GalleryFilter filter;
  final Widget Function(Widget)? decorate;

  const _GalleryTile({
    required this.index,
    required this.ecosystem,
    required this.sheet,
    required this.frame,
    required this.filter,
    required this.decorate,
  });

  @override
  Widget build(BuildContext context) {
    final e = ecosystem;
    Widget art = SizedBox.expand(
      child: CustomPaint(painter: SpriteFramePainter(sheet: sheet, ecosystem: e, frame: frame)),
    );
    if (decorate != null) art = decorate!(art);

    return Semantics(
      button: true,
      label: '${e.title} image $index, ${filter.title}',
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => showSpriteViewer(context, ecosystem: e, sheet: sheet, frame: frame, decorate: decorate),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withValues(alpha: 0.8), width: 2),
            gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [e.background.top, e.background.bottom]),
            boxShadow: const [BoxShadow(blurRadius: 6, color: Colors.black38, offset: Offset(0, 2))],
          ),
          child: Column(children: [
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
                child: Stack(fit: StackFit.expand, children: [
                  art,
                  Positioned(
                    top: 6,
                    right: 6,
                    child: DecoratedBox(
                      decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
                      child: Padding(padding: const EdgeInsets.all(4), child: Icon(filter.icon, size: 14, color: Colors.white)),
                    ),
                  ),
                ]),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
              child: Row(children: [
                Icon(landscapeIcon(e.slug), size: 14, color: Colors.white),
                const SizedBox(width: 5),
                Expanded(
                  child: Text('#$index · ${e.title}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
                ),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}
