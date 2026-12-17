import 'package:flutter/material.dart';
import 'package:octo_image/octo_image.dart';

import '../models/ecosystem.dart';

/// One scene sprite shown as a circle avatar.
///
/// Built on `OctoImage.fromSet` with an `OctoSet.circleAvatar` look: a coloured
/// circle with the scene's initial while the sprite loads (or fails to load),
/// then the image fades in clipped as a circle.
///
/// The sprite files are sprite *sheets* (6 x 4 frames), so the image builder
/// crops the requested [frame] instead of squeezing the whole sheet into the circle.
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

    // The circle-avatar set: coloured circle + initial for loading and error.
    final base = OctoSet.circleAvatar(
      backgroundColor: e.background.bottom,
      text: Text(
        e.title.substring(0, 1),
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
    );

    // Same set, but its image builder shows one frame of the sheet inside the circle.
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

    return Semantics(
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
  }
}
