import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_gradient_animation_text/flutter_gradient_animation_text.dart';

import 'title_marker.dart';

const Color gradationLight = Color(0xFF91A092);
const Color gradationDark = Color(0xFFA196BD);
const List<Color> gradationColors = [gradationLight, gradationDark];

class GradationTitleText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final bool autoSize;
  final int index;
  final bool upper;

  const GradationTitleText(
    this.text, {
    super.key,
    this.style,
    this.autoSize = false,
    this.index = 0,
    this.upper = true,
  });

  @override
  Widget build(BuildContext context) {
    const fatten = [
      Shadow(color: Colors.white, offset: Offset(0.8, 0)),
      Shadow(color: Colors.white, offset: Offset(-0.8, 0)),
      Shadow(color: Colors.white, offset: Offset(0, 0.8)),
      Shadow(color: Colors.white, offset: Offset(0, -0.8)),
    ];
    final s = (style ?? const TextStyle()).copyWith(
      color: Colors.white, // required opaque base; the gradient replaces it
      fontSize: upper ? (style?.fontSize ?? 20) * 1.15 : style?.fontSize,
      fontWeight: upper ? FontWeight.w900 : style?.fontWeight,
      letterSpacing: upper ? 1.2 : style?.letterSpacing,
      shadows: upper ? fatten : style?.shadows,
    );
    final dark = Theme.of(context).brightness == Brightness.dark;
    final pair = MarkerPalette.of(Theme.of(context).brightness);
    final marker = dark ? const Color(0xFF000000) : pair.primary;
    final base = index.isOdd ? gradationColors.reversed.toList() : gradationColors;
    final colors = dark ? base : [for (final c in base) Color.lerp(c, Colors.black, 0.72)!];

    final gradient = GradientAnimationText(
      text: Text(upper ? text.toUpperCase() : text, style: s, maxLines: 1, overflow: TextOverflow.ellipsis),
      colors: colors,
      duration: const Duration(seconds: 3), 
      transform: const GradientRotation(math.pi / 4),
    );
    final highlighted = Tooltip(
      message: markerTitle(text), 
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: marker,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: pair.secondary, width: 2),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(6, 3, 10, 3),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            TitleMarkerBadge(text),
            const SizedBox(width: 8),
            gradient,
          ]),
        ),
      ),
    );
    return autoSize
        ? Align(
            alignment: Alignment.centerLeft,
            child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: highlighted),
          )
        : highlighted;
  }
}
