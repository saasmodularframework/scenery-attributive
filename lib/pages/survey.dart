import 'dart:convert';
import 'dart:math' as math;

import 'package:custom_refresh_indicator/custom_refresh_indicator.dart';
import 'package:custom_rounded_rectangle_border/custom_rounded_rectangle_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dropdown_alert/alert_controller.dart';
import 'package:flutter_dropdown_alert/model/data_alert.dart';
import 'package:flutter_survey/flutter_survey.dart';
import 'package:ntb_vistech_widgets/ntb_vistech_widgets.dart' as ntb;
import 'package:shared_preferences/shared_preferences.dart';

import '../data/survey_data.dart';
import '../pages_registry.dart' show openPage;
import '../services/email_service.dart';
import '../widgets/page_shell.dart';

class SurveyPage extends StatelessWidget {
  const SurveyPage({super.key});

  @override
  Widget build(BuildContext context) => PageShell(
        slug: 'survey',
        title: 'Survey',
        bottom: const _FormBottomMenu(currentIndex: 1),
        crumbs: const ['Survey'],
        child: _FormBody(
          storageKey: 'survey_answers_v1',
          title: 'Survey',
          heading: 'Part A · Survey',
          subtitle:
              '${surveyItems.length} technical SQL database items. The normative answer is pre-selected; change any you disagree with.',
          submitLabel: 'Submit survey',
          items: [
            for (final s in surveyItems)
              _FormItem(
                id: s.id,
                title: s.question,
                options: s.options,
                initial: [s.normative],
              ),
          ],
        ),
      );
}

class QuestionnairePage extends StatelessWidget {
  const QuestionnairePage({super.key});

  @override
  Widget build(BuildContext context) => PageShell(
        slug: 'questionnaire',
        title: 'Questionnaire',
        bottom: const _FormBottomMenu(currentIndex: 2),
        crumbs: const ['Questionnaire'],
        child: _FormBody(
          storageKey: 'questionnaire_answers_v1',
          title: 'Questionnaire',
          heading: 'Part B · Questionnaire',
          subtitle:
              '${questionnaireItems.length} technical SQL database questions. Tick every step that applies; the model answer is pre-selected and the scored dimensions are shown as chips.',
          submitLabel: 'Submit questionnaire',
          items: [
            for (final q in questionnaireItems)
              _FormItem(
                id: q.id,
                title: q.question,
                options: q.options,
                initial: q.steps,
                multi: true,
                rubric: q.dimensions,
              ),
          ],
        ),
      );
}

class _FormItem {
  final String id, title;
  final List<String> options;
  final List<String> initial;
  final bool multi;
  final List<String> rubric;

  const _FormItem({
    required this.id,
    required this.title,
    required this.options,
    required this.initial,
    this.multi = false,
    this.rubric = const [],
  });
}

class _FormBody extends StatefulWidget {
  final String storageKey, title, heading, subtitle, submitLabel;
  final List<_FormItem> items;

  const _FormBody({
    required this.storageKey,
    required this.title,
    required this.heading,
    required this.subtitle,
    required this.submitLabel,
    required this.items,
  });

  @override
  State<_FormBody> createState() => _FormBodyState();
}

class _FormBodyState extends State<_FormBody> {
  final _formKey = GlobalKey<FormState>();
  late final Map<String, List<String>> _answers = {
    for (final i in widget.items) i.id: List<String>.of(i.initial),
  };
  final _emailService = EmailService();
  final _email = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Widget _ntbScope(Widget child) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return ntb.ShadTheme(
      data: ntb.NTBTheme.getTheme(
        dark ? ntb.NTBTheme.darkColorScheme : ntb.NTBTheme.lightColorScheme,
        dark ? Brightness.dark : Brightness.light,
      ),
      child: child,
    );
  }

  static final _emailRe = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  String? _validateEmail(String? v) {
    final t = (v ?? '').trim();
    if (t.isEmpty) return 'Please enter your email';
    return _emailRe.hasMatch(t) ? null : 'Enter a valid email address';
  }

  String _composeBody() {
    final b = StringBuffer('${widget.heading}\n\n');
    for (final i in widget.items) {
      b.writeln('${i.id}. ${i.title}');
      b.writeln('   → ${(_answers[i.id] ?? const <String>[]).join('; ')}\n');
    }
    return b.toString();
  }

  Future<void> _send() async {
    if (_saving) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    for (final i in widget.items) {
      if ((_answers[i.id] ?? const <String>[]).isEmpty) {
        AlertController.show(
          'Answer missing',
          'Please choose an answer for ${i.id}.',
          TypeAlert.warning,
        );
        return;
      }
    }
    setState(() => _saving = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(widget.storageKey, jsonEncode(_answers));
      final email = _email.text.trim();
      final outcome = await _emailService.send(
        to: email,
        subject: widget.title,
        body: _composeBody(),
      );
      switch (outcome) {
        case SendOutcome.sent:
          AlertController.show(
            'Sent',
            'Your ${widget.title.toLowerCase()} was sent to $email.',
            TypeAlert.success,
          );
        case SendOutcome.composed:
          AlertController.show(
            'Almost there',
            'Your mail app opened with the ${widget.title.toLowerCase()} addressed to $email. Press send there.',
            TypeAlert.success,
          );
        case SendOutcome.failed:
          AlertController.show(
            'Not sent',
            'No email service or mail app is available. Your answers were saved on this device.',
            TypeAlert.warning,
          );
      }
    } catch (e) {
      debugPrint('Survey send error: $e');
      AlertController.show('Could not send', 'Please try again.', TypeAlert.error);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Form(
      key: _formKey,
      child: CustomMaterialIndicator(
        onRefresh: _send,
        backgroundColor: theme.colorScheme.surface,
        indicatorBuilder: (context, controller) => Padding(
          padding: const EdgeInsets.all(6),
          child: CircularProgressIndicator(
            color: theme.colorScheme.primary,
            value: controller.state.isLoading ? null : math.min(controller.value, 1.0),
          ),
        ),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 96),
          children: [
            Text(
              widget.heading,
              style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            Text(widget.subtitle, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 10),
            _ntbScope(
              Align(
                alignment: Alignment.centerLeft,
                child: ntb.NTBBadge(
                  label: Text('${widget.items.length} items · model answers pre-selected'),
                  variant: ntb.NTBBadgeVariant.verified,
                ),
              ),
            ),
            const SizedBox(height: 12),
            for (var i = 0; i < widget.items.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _QuestionSurvey(
                  key: ValueKey('${widget.storageKey}-${widget.items[i].id}'),
                  item: widget.items[i],
                  onAnswer: (v) => _answers[widget.items[i].id] = v,
                ),
              ),
            const SizedBox(height: 4),
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              validator: _validateEmail,
              decoration: InputDecoration(
                labelText: 'Your email (results are sent here)',
                prefixIcon: const Icon(Icons.mail_outline),
                helperText: 'Fill in your email, then pull down or press the button to send.',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 12),
            _ntbScope(
              Align(
                alignment: Alignment.centerLeft,
                child: ntb.NTBButton(
                  label: _saving ? 'Sending…' : widget.submitLabel,
                  icon: const Icon(Icons.check),
                  onPressed: _saving ? null : _send,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuestionSurvey extends StatelessWidget {
  final _FormItem item;
  final ValueChanged<List<String>> onAnswer;

  const _QuestionSurvey({super.key, required this.item, required this.onAnswer});

  @override
  Widget build(BuildContext context) {
    final question = Question(
      question: item.title,
      isMandatory: true,
      answerChoices: {for (final o in item.options) o: null},
    );

    final titleExtra = (item.title.length / 38).ceil() * 22.0;
    final longOptions = item.options.where((o) => o.length > 34).length * 20.0;
    final height = 74.0 +
        titleExtra +
        item.options.length * 46 +
        longOptions +
        (item.rubric.isEmpty ? 0 : 44);

    return SizedBox(
      height: height,
      child: Survey(
        initialData: [question],
        builder: (context, q, update) {
          return _QuestionCard(
            key: ObjectKey(q),
            item: item,
            onChanged: (v) {
              onAnswer(v);
              update(v);
            },
            onReady: () => update(item.initial),
          );
        },
      ),
    );
  }
}

class _QuestionCard extends StatefulWidget {
  final _FormItem item;
  final ValueChanged<List<String>> onChanged;
  final VoidCallback onReady;

  const _QuestionCard({
    super.key,
    required this.item,
    required this.onChanged,
    required this.onReady,
  });

  @override
  State<_QuestionCard> createState() => _QuestionCardState();
}

class _QuestionCardState extends State<_QuestionCard> {
  late final Set<String> _selected = {...widget.item.initial};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onReady();
    });
  }

  void _toggle(String option) {
    setState(() {
      if (widget.item.multi) {
        _selected.contains(option) ? _selected.remove(option) : _selected.add(option);
      } else {
        _selected
          ..clear()
          ..add(option);
      }
    });

    widget.onChanged([
      for (final o in widget.item.options)
        if (_selected.contains(o)) o,
    ]);
  }

  ShapeBorder _shape(ColorScheme cs) {
    final thin = BorderSide(color: cs.outlineVariant, width: 1);
    final accent = BorderSide(color: cs.primary, width: 4);
    return CustomRoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      topSide: accent,
      topLeftCornerSide: accent,
      topRightCornerSide: accent,
      leftSide: thin,
      rightSide: thin,
      bottomSide: thin,
      bottomLeftCornerSide: thin,
      bottomRightCornerSide: thin,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final item = widget.item;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: cs.surfaceContainerLow.withValues(alpha: 0.94),
        shape: _shape(cs),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${item.id} · ${item.title}',
              style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            if (item.rubric.isNotEmpty) ...[
              const SizedBox(height: 6),
              SizedBox(
                height: 34,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: item.rubric.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 6),
                  itemBuilder: (_, i) => Chip(
                    visualDensity: VisualDensity.compact,
                    label: Text(
                      '${i + 1}. ${item.rubric[i]}',
                      style: theme.textTheme.labelSmall,
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 6),
            for (final o in item.options)
              InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => _toggle(o),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
                  child: Row(
                    children: [
                      Icon(
                        item.multi
                            ? (_selected.contains(o) ? Icons.check_box : Icons.check_box_outline_blank)
                            : (_selected.contains(o) ? Icons.radio_button_checked : Icons.radio_button_unchecked),
                        size: 20,
                        color: _selected.contains(o) ? cs.primary : cs.outline,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          o,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: _selected.contains(o) ? FontWeight.w700 : FontWeight.w400,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _FormBottomMenu extends StatelessWidget {
  final int currentIndex;
  const _FormBottomMenu({required this.currentIndex});

  static const _slugs = ['home', 'survey', 'questionnaire'];

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return ntb.ShadTheme(
      data: ntb.NTBTheme.getTheme(
        dark ? ntb.NTBTheme.darkColorScheme : ntb.NTBTheme.lightColorScheme,
        dark ? Brightness.dark : Brightness.light,
      ),
      child: ntb.NTBBottomMenu(
        children: [
          _item(context, 0, Icons.home_outlined, 'Home'),
          _item(context, 1, Icons.poll_outlined, 'Survey'),
          _item(context, 2, Icons.quiz_outlined, 'Questionnaire'),
        ],
      ),
    );
  }

  Widget _item(BuildContext context, int index, IconData iconData, String label) =>
      ntb.NTBBottomMenuItem(
        iconData: iconData,
        label: label,
        isSelected: index == currentIndex,
        onPressed: () {
          if (index != currentIndex) openPage(context, _slugs[index]);
        },
      );
}