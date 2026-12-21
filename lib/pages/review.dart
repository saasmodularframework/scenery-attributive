import 'package:flutter/material.dart';

import '../data/ecosystems.dart';
import '../models/ecosystem.dart';
import '../widgets/page_shell.dart';

class ReviewPage extends StatefulWidget {
  const ReviewPage({super.key});

  static String gifFor(Ecosystem e) => e.spritePath
      .replaceFirst('assets/sprites/', 'assets/gifs/')
      .replaceFirst('sprite--', 'sprite-')
      .replaceFirst('.png', '.gif');

  @override
  State<ReviewPage> createState() => _ReviewPageState();
}

class _ReviewPageState extends State<ReviewPage> {
  late final PageController _controller;
  int _focusedIndex = 1;

  @override
  void initState() {
    super.initState();
    final count = getEcosystems().length;
    final initial = count > 1 ? 1 : 0;
    _focusedIndex = initial;
    _controller = PageController(
      initialPage: initial,
      viewportFraction: 0.58,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scenes = getEcosystems();
    final theme = Theme.of(context);

    return PageShell(
      slug: 'review',
      title: 'Review',
      crumbs: const ['Review'],
      child: LayoutBuilder(builder: (context, box) {
        final cardW = (box.maxWidth * 0.5).clamp(170.0, 280.0).toDouble();
        final cardH = (cardW * 1.3).clamp(220.0, 364.0).toDouble();
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Text(
                '${scenes.length} sprite GIFs · swipe to review',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium,
              ),
            ),
            Expanded(
              child: Center(
                child: SizedBox(
                  height: cardH + 24,
                  child: PageView.builder(
                    controller: _controller,
                    itemCount: scenes.length,
                    onPageChanged: (index) {
                      setState(() {
                        _focusedIndex = index;
                      });
                    },
                    itemBuilder: (context, index) {
                      final scene = scenes[index];
                      final focused = index == _focusedIndex;
                      return Center(
                        child: SizedBox(
                          width: cardW,
                          height: cardH,
                          child: _GifCard(
                            scene: scene,
                            focused: focused,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
              child: Text(
                'Each GIF is made from the 24 frames of its sprite sheet.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall,
              ),
            ),
          ],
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
        border: Border.all(
          color: focused ? Colors.white : Colors.white24,
          width: focused ? 3 : 1,
        ),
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
