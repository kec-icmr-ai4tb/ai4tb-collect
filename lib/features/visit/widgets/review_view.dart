import 'dart:math' as math;

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/db/audio_repository.dart';
import '../../../core/forms/form_definition.dart';
import '../../../core/forms/form_logic.dart';
import '../../../core/i18n/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/ui/app_icons.dart';
import '../../../core/ui/illustrations.dart';
import '../../../core/ui/motion.dart';
import '../../cough/widgets/cough_step_section.dart';
import '../../xray/xray_preview.dart';
import '../visit_controller.dart';
import 'question_tile.dart';
import 'visit_parts.dart';

/// How a stored answer reads on screen, or null if there is no answer.
String? displayAnswer(AppLocalizations l10n, String lang, Question q, String? value, [Map<String, String?> values = const {}]) {
  if (value == null || value.isEmpty) return null;
  if (value == AnswerCodes.notAnswered) return l10n.notAnsweredValue;
  if (q.type == QuestionType.multiChoice) {
    return [
      for (final code in splitCodes(value))
        if (q.choice(code) case final c?) choiceLabel(l10n, c, lang, values) else code,
    ].join(', ');
  }
  if (q.type.isChoice) {
    final choice = q.choice(value);
    return choice == null ? value : choiceLabel(l10n, choice, lang, values);
  }
  if (q.type == QuestionType.date) return displayDate(value);
  final unit = q.unit?.of(lang);
  return unit == null ? value : '$value $unit';
}

/// Every answer, grouped by step, with an Edit button per step. Used for step 10 and,
/// with "Amend" and no study ID card, on the record screen.
class ReviewView extends StatelessWidget {
  const ReviewView({
    super.key,
    required this.state,
    required this.onEdit,
    this.editLabel,
    this.header = true,
    this.stepCount,
  });

  final VisitState state;

  /// Null: no buttons (the visit can't be changed from here).
  final ValueChanged<int>? onEdit;
  final String? editLabel;

  /// Shows the study ID and the "check the answers" line.
  final bool header;

  /// Shows only this many steps (e.g. a visit ended early).
  final int? stepCount;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final review = state.reviewStep ?? state.form.steps.length;
    final count = stepCount == null ? review : stepCount!.clamp(0, review);
    final shown = state.stepVisibility;
    final incomplete = state.incompleteSteps.toSet();
    final onEdit = this.onEdit;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (header) ...[
          if (state.visit.studyId case final studyId?) StudyIdCard(studyId: studyId, showHint: false),
          Text(l10n.reviewIntro, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 16),
        ],
        for (var i = 0; i < count; i++)
          Rise(
            index: i,
            child: _StepCard(
            state: state,
            index: i,
            shown: shown[i],
            incomplete: incomplete.contains(i),
            editLabel: editLabel ?? l10n.edit,
            onEdit: onEdit == null ? null : () => onEdit(i),
          ),
          ),
      ],
    );
  }
}

class _StepCard extends StatelessWidget {
  const _StepCard({
    required this.state,
    required this.index,
    required this.shown,
    required this.incomplete,
    required this.editLabel,
    required this.onEdit,
  });

  final VisitState state;
  final int index;
  final bool shown;
  final bool incomplete;
  final String editLabel;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final step = state.form.steps[index];
    final visible = state.visibility;
    final earlier = state.completed ? state.logic.visibility(state.values, historical: true, savedWith: state.savedWith) : const <String, bool>{};
    final missing = {
      for (final q in state.logic.stepStatus(index, state.values, invalid: state.invalid, savedWith: state.savedWith).missing)
        q.key,
    };

    final rows = <Widget>[];
    if (!shown) {
      rows.add(Text(step.skipMessage?.of(lang) ?? '–', style: theme.textTheme.bodyMedium));
    } else {
      for (final q in step.questions) {
        final value = state.values[q.key];
        // A question no longer asked is shown only on a finished visit that has an answer to it
        // (never the retired identifiers, e.g. phone number).
        final retiredShown = q.isRetired &&
            earlier[q.key] == true &&
            isAnswered(value) &&
            q.store == AnswerStore.answers;
        final implied = state.logic.isImplied(q, state.values, savedWith: state.savedWith);
        if (visible[q.key] != true && !retiredShown && !implied) continue;
        final text = displayAnswer(l10n, lang, q, value, state.values);
        final label = q.labelAt(state.visit.siteCode).of(lang);
        rows.add(
          _AnswerRow(
            label: retiredShown ? '$label · ${l10n.noLongerAsked}' : label,
            value: state.savedWith != null && !isAnswered(value) && q.notAskedIn(state.savedWith!) ? l10n.notAskedValue : text,
            missing: missing.contains(q.key),
          ),
        );
      }
      if (step.kind == StepKind.cough) rows.addAll(_coughRows(context));
      if (step.kind == StepKind.xray && state.xrayFileNeeded) {
        final count = state.keptXrays.length;
        rows.add(_StatusText(text: count == 0 ? l10n.reviewNoXray : '✓ ${l10n.reviewXrayFiles('$count')}', bad: count == 0));
        for (final x in state.keptXrays) {
          rows.add(Padding(padding: const EdgeInsets.only(top: 6), child: XrayViewButton(fileName: x.fileName)));
        }
      }
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        side: BorderSide(color: incomplete ? AppColors.bad : AppColors.line, width: incomplete ? 2 : 1),
        borderRadius: BorderRadius.circular(AppRadii.card),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 8, 4, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: incomplete ? AppColors.badSoft : AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(AppIcons.named(step.icon ?? 'info'), size: 20, color: incomplete ? AppColors.bad : AppColors.primary),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '${index + 1}. ${step.title.of(lang)}',
                    style: theme.textTheme.titleMedium?.copyWith(color: incomplete ? AppColors.bad : null),
                  ),
                ),
                if (shown && onEdit != null)
                  TextButton.icon(onPressed: onEdit, icon: const Icon(Icons.edit_rounded), label: Text(editLabel)),
              ],
            ),
            if (!shown) const SizedBox(height: 8),
            ...rows,
            CheckNotes(
              checks: [
                for (final c in state.contradictions)
                  if (state.logic.checkStep(c) == index) c,
              ],
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _coughRows(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final used = state.attempts
        .where((a) => a.type == AttemptType.solicited && AttemptStatus.used.contains(a.status))
        .lastOrNull;
    return [
      if (used == null)
        _StatusText(text: l10n.reviewNoCough, bad: true)
      else ...[
        _StatusText(
          text: '${used.status == AttemptStatus.acceptedFlagged ? '⚠' : '✓'} '
              '${l10n.reviewCough(used.fileName, '${used.coughCount ?? '–'}')} · ${qualityText(l10n, used.quality)}',
          bad: false,
        ),
      ],
      Text(l10n.reviewRecordingsTotal('${state.attempts.length}'), style: Theme.of(context).textTheme.bodySmall),
    ];
  }
}

class _AnswerRow extends StatelessWidget {
  const _AnswerRow({required this.label, required this.value, required this.missing});

  final String label;
  final String? value;
  final bool missing;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 6, right: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: theme.textTheme.bodySmall),
          Text(
            missing ? l10n.missingTag : (value ?? '–'),
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: missing ? AppColors.bad : Colors.black,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusText extends StatelessWidget {
  const _StatusText({required this.text, required this.bad});

  final String text;
  final bool bad;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, right: 8),
      child: Text(
        text,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.w700,
          color: bad ? AppColors.bad : AppColors.good,
        ),
      ),
    );
  }
}

/// Step 11: the visit is finished and locked. The study ID is revealed with a short
/// tick-and-burst, and a picture reminds the worker to write it on the paper form.
class FinishView extends StatelessWidget {
  const FinishView({super.key, required this.state});

  final VisitState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final completedAt = state.visit.completedAt;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        const Center(child: _Burst(child: DrawTick(size: 96))),
        const SizedBox(height: 8),
        Text(l10n.finishedTitle, textAlign: TextAlign.center, style: theme.textTheme.headlineSmall),
        const SizedBox(height: 16),
        if (state.visit.studyId case final studyId?)
          Rise(
            index: 2,
            child: StudyIdCard(studyId: studyId, showHint: false, hospitalId: state.hospitalId),
          ),
        Rise(
          index: 3,
          child: IllustrationCard(child: IllustrationView(Illustrations.writeId, semanticLabel: l10n.picWriteId)),
        ),
        const SizedBox(height: 12),
        Text(l10n.finishWriteId, textAlign: TextAlign.center, style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        Text(l10n.finishedBody, textAlign: TextAlign.center, style: theme.textTheme.bodyLarge),
        if (completedAt != null) ...[
          const SizedBox(height: 8),
          Text(
            l10n.finishedAt(DateFormat('dd-MM-yyyy HH:mm', 'en').format(completedAt.toLocal())),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall,
          ),
        ],
      ],
    );
  }
}

/// A short burst of rays around [child], once (about 1 s).
class _Burst extends StatefulWidget {
  const _Burst({required this.child});

  final Widget child;

  @override
  State<_Burst> createState() => _BurstState();
}

class _BurstState extends State<_Burst> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1000));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (Motion.off(context)) {
      _c.value = 1;
    } else if (_c.isDismissed) {
      _c.forward();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    child: widget.child,
    builder: (context, child) => CustomPaint(painter: _Rays(Curves.easeOut.transform(_c.value)), child: child),
  );
}

class _Rays extends CustomPainter {
  _Rays(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0.3 || t >= 1) return;
    final p = (t - 0.3) / 0.7;
    final centre = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    final paint = Paint()
      ..color = AppColors.good.withValues(alpha: 1 - p)
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 10; i++) {
      final a = i * math.pi / 5;
      final d = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(centre + d * (r + 8 + 20 * p), centre + d * (r + 20 + 30 * p), paint);
    }
  }

  @override
  bool shouldRepaint(_Rays old) => old.t != t;
}
