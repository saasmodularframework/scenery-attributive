import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';

import '../data/ecosystems.dart';
import '../l10n/app_strings.dart';
import '../widgets/page_shell.dart';
import '../widgets/scene_giffy_dialog.dart';
import '../widgets/scenery_avatar.dart';

class SceneryPage extends StatelessWidget {
  const SceneryPage({super.key});

  static const int repeats = 3;

  @override
  Widget build(BuildContext context) {
    final scenes = getEcosystems();

    final list = [
      for (var r = 0; r < repeats; r++)
        for (final e in scenes) (ecosystem: e, round: r),
    ];
    final t = Theme.of(context).textTheme;
    return PageShell(
      slug: 'scenery',
      title: context.tr('scenery'),
      crumbs: [context.tr('scenery')],
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 110),
        child: Column(children: [
          Text(
            '${list.length} sprites (${scenes.length} × $repeats)',
            style: t.titleMedium?.copyWith(color: Colors.white),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 24,
            runSpacing: 24,
            children: [
              for (final item in list)
                SizedBox(
                  width: 140,
                  child: Column(children: [
                    SceneryAvatar(
                      key: ValueKey('${item.ecosystem.slug}-${item.round}'),
                      ecosystem: item.ecosystem,
                      size: 112,
                      frame: item.round * 8,
                      onTap: () => openSceneWithGiffy(context, item.ecosystem),
                    ),
                    const SizedBox(height: 8),
                    AutoSizeText(
                      item.ecosystem.title,
                      maxLines: 2,
                      minFontSize: 11,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ]),
                ),
            ],
          ),
        ]),
      ),
    );
  }
}
