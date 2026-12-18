import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_pannable_rating_bar/flutter_pannable_rating_bar.dart';
import 'package:flutter_survey/flutter_survey.dart';

import '../l10n/app_strings.dart';

final ValueNotifier<bool> _rateBannerClosed = ValueNotifier<bool>(false);
double _lastRating = 0;

class RateBanner extends StatefulWidget {
  const RateBanner({super.key});

  @override
  State<RateBanner> createState() => _RateBannerState();
}

class _RateBannerState extends State<RateBanner> {
  Timer? _timer;
  bool _shown = false;

  @override
  void initState() {
    super.initState();
    if (!_rateBannerClosed.value) {
      _timer = Timer(const Duration(milliseconds: 1400), () {
        if (mounted) setState(() => _shown = true);
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final lang = Localizations.localeOf(context).languageCode;
    return ValueListenableBuilder<bool>(
      valueListenable: _rateBannerClosed,
      builder: (context, closed, _) {
        final visible = _shown && !closed;
        return IgnorePointer(
          ignoring: !visible,
          child: AnimatedSlide(
            offset: visible ? Offset.zero : const Offset(0, 1.3),
            duration: const Duration(milliseconds: 450),
            curve: Curves.easeOutCubic,
            child: AnimatedOpacity(
              opacity: visible ? 1 : 0,
              duration: const Duration(milliseconds: 300),
              child: Material(
                elevation: 8,
                color: cs.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(16),
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(14, 6, 2, 8),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Expanded(
                      child: Form(
                        child: SizedBox(
                          height: 128,
                          child: Survey(
                            key: ValueKey('rate-$lang'),
                            initialData: [
                              Question(question: context.tr('rateSettings')),
                            ],
                            builder: (context, question, update) => _RatingField(
                              title: question.question,
                              onRate: (r) => update([r.toString()]),
                              onAnswered: () => _rateBannerClosed.value = true,
                            ),
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: context.tr('Close'),
                      icon: const Icon(Icons.close),
                      onPressed: () => _rateBannerClosed.value = true,
                    ),
                  ]),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _RatingField extends StatefulWidget {
  final String title;
  final ValueChanged<double> onRate;

  final VoidCallback onAnswered;
  const _RatingField({required this.title, required this.onRate, required this.onAnswered});

  @override
  State<_RatingField> createState() => _RatingFieldState();
}

class _RatingFieldState extends State<_RatingField> {
  static const _faces = <IconData>[
    Icons.sentiment_very_dissatisfied,
    Icons.sentiment_dissatisfied,
    Icons.sentiment_neutral,
    Icons.sentiment_satisfied,
    Icons.sentiment_very_satisfied,
  ];

  Color _selectedColor(double r) {
    if (r <= 2) return Colors.red;
    if (r <= 3) return Colors.orange;
    if (r <= 4) return Colors.lightGreen;
    return Colors.green;
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final rating = _lastRating;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        PannableRatingBar(
          rate: rating,
          spacing: 6,
          onChanged: (value) {
            setState(() => _lastRating = value);
            widget.onRate(value);
          },
          items: [
            for (var i = 0; i < _faces.length; i++)
              RatingWidget(
                selectedColor: _selectedColor(rating),
                unSelectedColor: cs.outlineVariant,

                child: AnimatedScale(
                  duration: const Duration(milliseconds: 300),
                  scale: rating >= i + 1 ? 1.15 : 1.0,
                  child: Icon(_faces[i], size: 30),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        _TrueFalseToggle(
          labels: [context.tr('rateTrue'), context.tr('rateFalse')],

          onToggle: (index) => Future<void>.delayed(const Duration(milliseconds: 350), widget.onAnswered),
        ),
      ],
    );
  }
}

class _TrueFalseToggle extends StatefulWidget {
  final List<String> labels;
  final ValueChanged<int> onToggle;
  const _TrueFalseToggle({required this.labels, required this.onToggle});

  @override
  State<_TrueFalseToggle> createState() => _TrueFalseToggleState();
}

class _TrueFalseToggleState extends State<_TrueFalseToggle> {
  static const _colors = [Colors.green, Colors.red];
  int? _selected;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: ColoredBox(
        color: cs.surfaceContainerHighest,
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          for (var i = 0; i < 2; i++)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                setState(() => _selected = i);
                widget.onToggle(i);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 64,
                height: 30,
                alignment: Alignment.center,
                color: _selected == i ? _colors[i] : Colors.transparent,
                child: Text(
                  widget.labels[i],
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: _selected == i ? Colors.white : cs.onSurface,
                  ),
                ),
              ),
            ),
        ]),
      ),
    );
  }
}
