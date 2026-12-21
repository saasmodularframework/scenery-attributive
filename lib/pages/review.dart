import 'package:flutter/material.dart';
import 'package:mobius_carousel/mobius_carousel.dart';

import '../data/ecosystems.dart';
import '../models/ecosystem.dart';
import '../widgets/page_shell.dart';

class ReviewPage extends StatelessWidget {
  const ReviewPage({super.key});

  static String gifFor(Ecosystem e) => e.spritePath
      .replaceFirst('assets/sprites/', 'assets/gifs/')
      .replaceFirst('sprite--', 'sprite-')
      .replaceFirst('.png', '.gif');

  @override
  Widget build(BuildContext context) {
    final scenes = getEcosystems();
    final items = [
      for (final e in scenes)
        MobiusItem(
          code: e.slug,
          provider: e.title,
          color: e.background.bottom,
          data: e,
        ),
    ];
    final theme = Theme.of(context);

    return PageShell(
      slug: 'review',
      title: 'Review',
      crumbs: const ['Review'],
      child: LayoutBuilder(builder: (context, box) {
        final cardW = (box.maxWidth * 0.5).clamp(170.0, 280.0).toDouble();
        final cardH = (cardW * 1.3).clamp(220.0, 364.0).toDouble();
        return MobiusCarousel(
          items: items,
          initialIndex: 1,
          cardWidth: cardW,
          cardHeight: cardH,
          autoPlayInterval: const Duration(seconds: 5),
          dragToClaimEnabled: false,
          claimEnabled: false,
          showConfetti: false,
          showClaimedDialog: false,
          backgroundColor: Colors.transparent,
          header: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Text(
              '${scenes.length} sprite GIFs · swipe to review',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
          ),
          footer: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
            child: Text(
              'Each GIF is made from the 24 frames of its sprite sheet.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
          ),
          cardBuilder: (context, item, isFocused) => _GifCard(
            scene: item.data! as Ecosystem,
            focused: isFocused,
          ),
        );
      }),
    );
  }
}

class _GifCard extends StatelessWidget {
  final Ecosystem scene;
  final bool focused;
  const _GifCard({required this.scene, required this.focused});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [scene.background.top, scene.background.bottom],
        ),
        border: Border.all(color: focused ? Colors.white : Colors.white24, width: focused ? 3 : 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: focused ? 0.45 : 0.25),
            blurRadius: focused ? 22 : 10,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(19),
        child: Column(children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Image.asset(
                ReviewPage.gifFor(scene),
                fit: BoxFit.contain,
                gaplessPlayback: true,
                filterQuality: FilterQuality.medium,
                errorBuilder: (_, __, ___) => const Center(
                  child: Icon(Icons.broken_image_outlined, color: Colors.white70, size: 40),
                ),
              ),
            ),
          ),
          Container(
            width: double.infinity,
            color: Colors.black38,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Text(
              scene.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14),
            ),
          ),
        ]),
      ),
    );
  }
}
