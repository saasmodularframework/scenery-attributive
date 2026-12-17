import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_survey/flutter_survey.dart';

import '../l10n/app_strings.dart';

/// Shared by every page: once the banner is closed it stays closed for the session.
final ValueNotifier<bool> _rateBannerClosed = ValueNotifier<bool>(false);
double _lastRating = 0;

/// "Rate settings" banner that slides up from the bottom of every page and can be closed.
///
/// The question is a one-item `flutter_survey` [Survey]; its answer field is a
/// `flutter_rating_bar` with cookie-shaped items (Material 3 Expressive `cookie9Sided`).
class RateBanner extends StatefulWidget {
  const RateBanner({super.key});

  @override
  State<RateBanner> createState() => _RateBannerState();
}

class _RateBannerState extends State<RateBanner> {
  static const _cookie = Color(0xFFD9A05B);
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
                  padding: const EdgeInsetsDirectional.fromSTEB(14, 6, 2, 6),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Expanded(
                      child: Form(
                        child: SizedBox(
                          height: 96,
                          child: Survey(
                            key: ValueKey('rate-$lang'),
                            initialData: [
                              Question(question: context.tr('rateSettings')),
                            ],
                            builder: (context, question, update) => _RatingField(
                              title: question.question,
                              onRate: (r) => update([r.toString()]),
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
  const _RatingField({required this.title, required this.onRate});

  @override
  State<_RatingField> createState() => _RatingFieldState();
}

class _RatingFieldState extends State<_RatingField> {
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final rated = _lastRating > 0;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          rated ? '${widget.title} · ${context.tr('rateThanks')}' : widget.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        RatingBar.morph(
          rated: MaterialShapes.cookie9Sided,
          unrated: MaterialShapes.cookie9Sided,
          color: _RateBannerState._cookie,
          unratedColor: cs.outlineVariant,
          itemSize: 28,
          itemSpacing: 6,
          allowHalfRating: true,
          initialRating: _lastRating,
          onRatingUpdate: (r) {
            setState(() => _lastRating = r);
            widget.onRate(r);
          },
        ),
      ],
    );
  }
}
