import 'dart:async';
import 'dart:math';

import 'package:auto_size_text/auto_size_text.dart';
import 'package:counter_animation_enhanced/counter_animation_enhanced.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:iconify_flutter_plus/iconify_flutter_plus.dart';
import 'package:iconify_flutter_plus/icons/mdi.dart';
import 'package:remixicon/remixicon.dart';

import '../l10n/app_strings.dart';
import '../pages_registry.dart';
import '../services/rss_pdf_service.dart';
import '../widgets/page_shell.dart';
import '../widgets/share_bar.dart';
import '../widgets/textured_button.dart';

const List<String> _spriteVersions = [
  '1.1',
  '1.2',
  '1.3',
  '2.1',
  '2.2',
  '2.3',
  '3.1',
  '3.2',
  '4.1',
  '5.1',
];

const List<String> _sprites = [
  'Sprite A',
  'Sprite B',
  'Sprite C',
  'Sprite D',
];

class AboutPage extends StatefulWidget {
  const AboutPage({super.key});
  @override
  State<AboutPage> createState() => _AboutPageState();
}

class _AboutPageState extends State<AboutPage> {
  double _hours = 1240, _apps = 37;
  int _replaySeed = 0;
  Timer? _t;
  final _r = Random();

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _t?.cancel();
    _t = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!mounted) return;
      setState(() {
        _hours += 1 + _r.nextInt(8);
        if (_r.nextBool()) _apps += 1;
      });
    });
  }

  void _replay() {
    setState(() {
      _hours = 1240;
      _apps = 37;
      _replaySeed += 1;
    });
    _startTimer();
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  Widget _stat(
    String label,
    double v,
    IconData icon, {
    int decimals = 0,
    Widget? prefix,
    Widget? suffix,
  }) =>
      Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(children: [
            Icon(icon, size: 32),
            AnimatedCounter(
              key: ValueKey('${label}_$_replaySeed'),
              value: v,
              decimals: decimals,
              separator: ',',
              prefix: prefix,
              suffix: suffix,
              duration: const Duration(milliseconds: 600),
              style: const TextStyle(fontSize: 44, fontWeight: FontWeight.bold),
            ),
            Text(label),
          ]),
        ),
      );

  Widget _spriteGrid(String sprite) => Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      sprite,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                  Text('${_spriteVersions.length} versions'),
                ],
              ),
              const SizedBox(height: 10),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _spriteVersions.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 5,
                  mainAxisSpacing: 6,
                  crossAxisSpacing: 6,
                  childAspectRatio: 2.0,
                ),
                itemBuilder: (context, index) => Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: Theme.of(context).dividerColor),
                  ),
                  child: Text(_spriteVersions[index]),
                ),
              ),
            ],
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return PageShell(
      slug: 'about',
      title: context.tr('about'),
      crumbs: [context.tr('about')],
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        children: [
          const AutoSizeText(
            'Responsive scenery attributive and app development services.',
            maxLines: 3,
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              FilledButton.icon(
                onPressed: _replay,
                icon: const Icon(Icons.replay),
                label: const Text('Replay'),
              ),
              ShareBar(text: 'Scenery Attributive', url: '$baseUrl/about'),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              SizedBox(
                width: 260,
                child: _stat('Service hours delivered', _hours, RemixIcons.time_line),
              ),
              SizedBox(
                width: 260,
                child: _stat('Mobile applications shipped', _apps, RemixIcons.smartphone_line),
              ),
            ],
          ),
          const SizedBox(height: 20),
          for (final sprite in _sprites) ...[
            _spriteGrid(sprite),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}

class ContactPage extends StatelessWidget {
  const ContactPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageShell(
      slug: 'contact',
      title: context.tr('contact'),
      crumbs: [context.tr('contact')],
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        children: [
          const ListTile(leading: Icon(Icons.mail), title: Text('username@domain.tld')),
          const ListTile(leading: Icon(Icons.phone), title: Text('+00 000 000 000')),
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              ShareBar(text: 'Scenery Attributive', url: baseUrl),
              IconButton.filledTonal(
                tooltip: context.tr('rss'),
                icon: const Iconify(Mdi.rss, size: 22),
                onPressed: () => showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  builder: (_) => const _RssSheet(),
                ),
              ),
              TexturedButton(
                label: context.tr('admin'),
                icon: Icons.lock,
                onPressed: () => openPage(context, 'admin'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RssSheet extends StatelessWidget {
  const _RssSheet();
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        shrinkWrap: true,
        children: [
          for (final p in appPages)
            ListTile(
              leading: const Iconify(Mdi.rss, color: Colors.orange),
              title: Text(p.title),
              subtitle: Text('${p.url}/rss.xml'),
              trailing: const Icon(Icons.copy, size: 18),
              onTap: () async {
                final xml = await RssService.build(p);
                await Clipboard.setData(ClipboardData(text: xml));
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('${p.title}: RSS XML copied')),
                  );
                }
              },
            ),
        ],
      ),
    );
  }
}