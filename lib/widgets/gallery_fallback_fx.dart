import 'dart:ui' as ui;

import 'package:flutter/material.dart';

Widget galleryFallbackFx(String id, Widget child) {
  switch (id) {
    case 'photo-chrome':
      return _cm(child, _mul(_contrast(1.25), _sat(1.35)));
    case 'photo-fade':
      return _cm(child, _mul(_contrast(0.8, 22), _sat(0.7)));
    case 'photo-instant':
      return _cm(child, _mul(_tint(1.1, 1.0, 0.82, 12, 4, 0), _contrast(0.95)));
    case 'photo-mono':
      return _cm(child, _sat(0));
    case 'photo-noir':
      return _cm(child, _mul(_contrast(1.6), _sat(0)));
    case 'photo-process':
      return _cm(child, _tint(0.88, 1.0, 1.12, 0, 0, 12));
    case 'photo-tonal':
      return _cm(child, _mul(_contrast(0.9), _sat(0)));
    case 'photo-transfer':
      return _cm(child, _mul(_tint(1.2, 1.0, 0.8, 8, 0, 0), _sat(1.2)));
    case 'sepia':
      return _cm(child, _sepia);
    case 'invert':
      return _cm(child, _invert);
    case 'posterize':
      return _cm(child, _contrast(3.2));
    case 'vignette':
      return Stack(fit: StackFit.expand, children: [
        child,
        const IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(radius: 0.85, colors: [Color(0x00000000), Color(0xCC000000)], stops: [0.45, 1]),
            ),
          ),
        ),
      ]);
    case 'bloom':
      return _glow(child, dark: false);
    case 'gloom':
      return _cm(_glow(child, dark: true), _contrast(0.9, -18));
    case 'pixellate':
      return _overlay(_cm(child, _contrast(1.1)), _Pattern.grid);
    case 'pointillize':
      return _overlay(_cm(child, _sat(1.3)), _Pattern.dots);
    case 'crystallize':
      return _overlay(_cm(child, _contrast(1.15)), _Pattern.crystals);
    case 'comic':
      return _cm(child, _mul(_contrast(2.0), _sat(1.6)));
    case 'edges':
      return _cm(child, _mul(_invert, _mul(_contrast(4), _sat(0))));
    case 'edge-work':
      return _cm(child, _mul(_contrast(3), _sat(0)));
    case 'gaussian-blur':
      return _blur(child, 4, 4);
    case 'box-blur':
      return _blur(child, 3, 3);
    case 'disc-blur':
      return _blur(child, 6, 6);
    case 'motion-blur':
      return _blur(child, 9, 0.1);
    case 'zoom-blur':
      return _blur(child, 2.5, 2.5);
    case 'thermal':
      return _cm(child, _mul(_tint(1.7, 0.9, 0.5, 0, 0, 30), _sat(0)));
    case 'xray':
      return _cm(child, _mul(_invert, _sat(0)));
    case 'twirl':
      return ClipRect(child: Transform.rotate(angle: 0.35, child: Transform.scale(scale: 1.35, child: child)));
    case 'pinch':
      return ClipRect(child: Transform.scale(scale: 1.3, child: child));
    case 'kaleidoscope':
      return Stack(fit: StackFit.expand, children: [
        child,
        ClipRect(clipper: _RightHalf(), child: Transform.flip(flipX: true, child: child)),
      ]);
  }
  return child;
}

Widget _cm(Widget c, List<double> m) => ColorFiltered(colorFilter: ColorFilter.matrix(m), child: c);

Widget _blur(Widget c, double sx, double sy) =>
    ClipRect(child: ImageFiltered(imageFilter: ui.ImageFilter.blur(sigmaX: sx, sigmaY: sy), child: c));

Widget _glow(Widget c, {required bool dark}) => Stack(fit: StackFit.expand, children: [
      c,
      Opacity(opacity: dark ? 0.55 : 0.5, child: _blur(_cm(c, _sat(1.3)), 6, 6)),
    ]);

List<double> _sat(double s) {
  const r = 0.2126, g = 0.7152, b = 0.0722;
  final i = 1 - s;
  return [
    r * i + s, g * i, b * i, 0, 0, //
    r * i, g * i + s, b * i, 0, 0,
    r * i, g * i, b * i + s, 0, 0,
    0, 0, 0, 1, 0,
  ];
}

List<double> _contrast(double c, [double bright = 0]) {
  final t = (1 - c) / 2 * 255 + bright;
  return [c, 0, 0, 0, t, 0, c, 0, 0, t, 0, 0, c, 0, t, 0, 0, 0, 1, 0];
}

List<double> _tint(double r, double g, double b, double or, double og, double ob) =>
    [r, 0, 0, 0, or, 0, g, 0, 0, og, 0, 0, b, 0, ob, 0, 0, 0, 1, 0];

const List<double> _invert = [-1, 0, 0, 0, 255, 0, -1, 0, 0, 255, 0, 0, -1, 0, 255, 0, 0, 0, 1, 0];

const List<double> _sepia = [
  0.393, 0.769, 0.189, 0, 0, //
  0.349, 0.686, 0.168, 0, 0,
  0.272, 0.534, 0.131, 0, 0,
  0, 0, 0, 1, 0,
];

List<double> _mul(List<double> a, List<double> b) {
  final o = List<double>.filled(20, 0);
  for (var r = 0; r < 4; r++) {
    for (var c = 0; c < 5; c++) {
      var v = 0.0;
      for (var k = 0; k < 4; k++) {
        v += a[r * 5 + k] * b[k * 5 + c];
      }
      if (c == 4) v += a[r * 5 + 4];
      o[r * 5 + c] = v;
    }
  }
  return o;
}

enum _Pattern { grid, dots, crystals }

Widget _overlay(Widget c, _Pattern p) =>
    Stack(fit: StackFit.expand, children: [c, IgnorePointer(child: CustomPaint(painter: _PatternPainter(p)))]);

class _PatternPainter extends CustomPainter {
  final _Pattern pattern;
  _PatternPainter(this.pattern);

  @override
  void paint(Canvas canvas, Size size) {
    final step = size.shortestSide / 14;
    if (step <= 0) return;
    final line = Paint()
      ..color = Colors.black.withValues(alpha: 0.28)
      ..strokeWidth = 1;
    switch (pattern) {
      case _Pattern.grid:
        for (var x = 0.0; x < size.width; x += step) {
          canvas.drawLine(Offset(x, 0), Offset(x, size.height), line);
        }
        for (var y = 0.0; y < size.height; y += step) {
          canvas.drawLine(Offset(0, y), Offset(size.width, y), line);
        }
      case _Pattern.dots:
        final dot = Paint()..color = Colors.black.withValues(alpha: 0.3);
        for (var x = step / 2; x < size.width; x += step) {
          for (var y = step / 2; y < size.height; y += step) {
            canvas.drawCircle(Offset(x, y), step * 0.18, dot);
          }
        }
      case _Pattern.crystals:
        for (var d = -size.height; d < size.width; d += step * 1.6) {
          canvas.drawLine(Offset(d, 0), Offset(d + size.height, size.height), line);
          canvas.drawLine(Offset(d + size.height, 0), Offset(d, size.height), line);
        }
    }
  }

  @override
  bool shouldRepaint(covariant _PatternPainter old) => old.pattern != pattern;
}

class _RightHalf extends CustomClipper<Rect> {
  @override
  Rect getClip(Size s) => Rect.fromLTWH(s.width / 2, 0, s.width / 2, s.height);
  @override
  bool shouldReclip(covariant CustomClipper<Rect> old) => false;
}
