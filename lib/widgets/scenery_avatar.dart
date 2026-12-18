import 'package:extended_tooltip/extended_tooltip.dart';
import 'package:flutter/material.dart';
import 'package:octo_image/octo_image.dart';

import '../models/ecosystem.dart';

class SceneryAvatar extends StatelessWidget {
  final Ecosystem ecosystem;
  final double size;
  final int frame;
  final VoidCallback? onTap;

  const SceneryAvatar({
    super.key,
    required this.ecosystem,
    this.size = 112,
    this.frame = 0,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final e = ecosystem;
    final cols = e.spriteColumns;
    final rows = e.spriteRows;
    final f = frame.clamp(0, e.spriteTotalFrames - 1);
    final col = f % cols;
    final row = f ~/ cols;
    final frameAlignment = Alignment(
      cols > 1 ? -1 + 2 * col / (cols - 1) : 0,
      rows > 1 ? -1 + 2 * row / (rows - 1) : 0,
    );

    final base = OctoSet.circleAvatar(
      backgroundColor: e.background.bottom,
      text: Text(
        e.title.substring(0, 1),
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
    );

    final set = OctoSet(
      placeholderBuilder: base.placeholderBuilder,
      errorBuilder: base.errorBuilder,
      imageBuilder: (context, child) => Center(
        child: AspectRatio(
          aspectRatio: 1,
          child: ClipOval(
            child: OverflowBox(
              alignment: frameAlignment,
              minWidth: size * cols,
              maxWidth: size * cols,
              minHeight: size * rows,
              maxHeight: size * rows,
              child: child,
            ),
          ),
        ),
      ),
    );

    final avatar = Semantics(
      label: e.title,
      button: onTap != null,
      child: InkResponse(
        onTap: onTap,
        radius: size / 2 + 8,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white.withValues(alpha: 0.85), width: 2),
            boxShadow: const [BoxShadow(blurRadius: 8, color: Colors.black38, offset: Offset(0, 3))],
          ),
          child: SizedBox.square(
            dimension: size,
            child: OctoImage.fromSet(
              image: AssetImage(e.spritePath),
              fit: BoxFit.fill,
              octoSet: set,
            ),
          ),
        ),
      ),
    );

    return ExtendedToolTip(
      message: _AvatarTooltipCard(
        ecosystem: e,
        sprite: _SpriteFrame(ecosystem: e, size: 120, frame: f, alignment: frameAlignment),
      ),
      child: avatar,
    );
  }
}

class _SpriteFrame extends StatelessWidget {
  final Ecosystem ecosystem;
  final double size;
  final int frame;
  final Alignment alignment;
  const _SpriteFrame({required this.ecosystem, required this.size, required this.frame, required this.alignment});

  @override
  Widget build(BuildContext context) {
    final e = ecosystem;
    return SizedBox.square(
      dimension: size,
      child: ClipOval(
        child: OverflowBox(
          alignment: alignment,
          minWidth: size * e.spriteColumns,
          maxWidth: size * e.spriteColumns,
          minHeight: size * e.spriteRows,
          maxHeight: size * e.spriteRows,
          child: Image.asset(e.spritePath, fit: BoxFit.fill),
        ),
      ),
    );
  }
}

class _AvatarTooltipCard extends StatelessWidget {
  final Ecosystem ecosystem;
  final Widget sprite;
  const _AvatarTooltipCard({required this.ecosystem, required this.sprite});

  @override
  Widget build(BuildContext context) {
    final e = ecosystem;
    final top = e.background.top, bottom = e.background.bottom;

    final ring = Color.lerp(bottom, Colors.white, 0.25)!;
    return Container(
      width: 180,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [top, bottom]),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: ring, width: 5),
        boxShadow: const [BoxShadow(blurRadius: 12, color: Colors.black45, offset: Offset(0, 4))],
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Color.lerp(top, Colors.white, 0.45)!, width: 6),
          ),
          child: sprite,
        ),
        const SizedBox(height: 10),
        Text(
          e.title,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14),
        ),
        const SizedBox(height: 2),
        Text(
          e.type,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white70, fontSize: 11),
        ),
      ]),
    );
  }
}
