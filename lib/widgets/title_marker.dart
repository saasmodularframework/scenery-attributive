import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:markdown/markdown.dart' as md; 
import 'package:marker/marker.dart' as marker;
import 'package:marker_widget/marker_widget.dart';

String markerTitle(String title) {
  final nodes = md.Document().parseLines(['# $title']);
  return marker.render(nodes).replaceFirst(RegExp(r'^#+\s*'), '').trim();
}

class MarkerPalette {
  final Color primary, secondary;
  const MarkerPalette(this.primary, this.secondary);

  static const night = MarkerPalette(Color(0xFFAAFF32), Color(0xFFFFB89E));
  static const day = MarkerPalette(Color(0xFFFF8559), Color(0xFF8F7470));
  static const nightBackground = Color(0xFF758DA3);

  static MarkerPalette of(Brightness b) => b == Brightness.dark ? night : day;
}

class TitleMarkerBadge extends StatefulWidget {
  final String title;
  final double size;
  const TitleMarkerBadge(this.title, {super.key, this.size = 24});

  @override
  State<TitleMarkerBadge> createState() => _TitleMarkerBadgeState();
}

class _TitleMarkerBadgeState extends State<TitleMarkerBadge> {
  Uint8List? _png;
  Brightness? _rendered;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final b = Theme.of(context).brightness;
    if (b != _rendered) {
      _rendered = b;
      _render(b);
    }
  }

  @override
  void didUpdateWidget(covariant TitleMarkerBadge old) {
    super.didUpdateWidget(old);
    if (old.title != widget.title && _rendered != null) _render(_rendered!);
  }

  Future<void> _render(Brightness b) async {
    final dark = b == Brightness.dark;
    final letter = widget.title.trim().isEmpty ? '?' : widget.title.trim()[0].toUpperCase();
    try {
      final bitmap = await _BadgeFace(
        letter: letter,
        background: dark ? MarkerPalette.night.primary : MarkerPalette.day.secondary,
        foreground: dark ? const Color(0xFF000000) : const Color(0xFFFFFFFF),
      ).toMapBitmap(
        context: context,
        renderOptions: MarkerRenderOptions(
          logicalSize: Size.square(widget.size),
          pixelRatio: 3.0,
          cacheKey: MarkerCacheKey('title-badge-$letter', brightness: b),
        ),
      );
      final Object raw = bitmap.byteData;
      final bytes = raw is Uint8List ? raw : Uint8List.view((raw as ByteData).buffer);
      if (mounted && _rendered == b) setState(() => _png = bytes);
    } catch (e) {
      debugPrint('TitleMarkerBadge: render failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final png = _png;
    if (png == null) return SizedBox.square(dimension: widget.size);
    return Image.memory(png, width: widget.size, height: widget.size, filterQuality: FilterQuality.medium);
  }
}

class _BadgeFace extends StatelessWidget {
  final String letter;
  final Color background, foreground;
  const _BadgeFace({required this.letter, required this.background, required this.foreground});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: DecoratedBox(
        decoration: BoxDecoration(color: background, shape: BoxShape.circle),
        child: Center(
          child: Text(
            letter,
            style: TextStyle(
              color: foreground,
              fontSize: 14,
              fontWeight: FontWeight.w900,
              decoration: TextDecoration.none,
            ),
          ),
        ),
      ),
    );
  }
}
