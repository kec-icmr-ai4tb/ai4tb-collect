import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/db/audio_repository.dart';
import '../../../core/forms/form_definition.dart';
import '../../../core/i18n/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../cough/widgets/cough_step_section.dart';
import '../visit_controller.dart';
import 'question_tile.dart';
import 'visit_parts.dart';

/// How a stored answer reads on screen, or null if there is no answer.
String? displayAnswer(AppLocalizations l10n, String lang, Question q, String? value) {
  if (value == null || value.isEmpty) return null;
  if (value == AnswerCodes.notAnswered) return l10n.notAnsweredValue;
  if (q.type.isChoice) {
    final choice = q.choices.where((c) => c.value == value).firstOrNull;
    return choice == null ? value : choiceLabel(l10n, choice, lang);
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
          _StepCard(
            state: state,
            index: i,
            shown: shown[i],
            incomplete: incomplete.contains(i),
            editLabel: editLabel ?? l10n.edit,
            onEdit: onEdit == null ? null : () => onEdit(i),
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
    final missing = {for (final q in state.logic.stepStatus(index, state.values, invalid: state.invalid).missing) q.key};

    final rows = <Widget>[];
    if (!shown) {
      rows.add(Text(step.skipMessage?.of(lang) ?? '–', style: theme.textTheme.bodyMedium));
    } else {
      for (final q in step.questions) {
        if (visible[q.key] != true) continue;
        final text = displayAnswer(l10n, lang, q, state.values[q.key]);
        rows.add(_AnswerRow(label: q.label.of(lang), value: text, missing: missing.contains(q.key)));
      }
      if (step.kind == StepKind.cough) rows.addAll(_coughRows(context));
      if (step.kind == StepKind.xray && state.xrayFileNeeded) {
        final count = state.keptXrays.length;
        rows.add(_StatusText(text: count == 0 ? l10n.reviewNoXray : '✓ ${l10n.reviewXrayFiles('$count')}', bad: count == 0));
      }
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        side: BorderSide(color: incomplete ? AppColors.bad : Colors.black26, width: incomplete ? 2 : 1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 4, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${index + 1}. ${step.title.of(lang)}',
                    style: theme.textTheme.titleMedium?.copyWith(color: incomplete ? AppColors.bad : null),
                  ),
                ),
                if (shown && onEdit != null)
                  TextButton.icon(onPressed: onEdit, icon: const Icon(Icons.edit), label: Text(editLabel)),
              ],
            ),
            if (!shown) const SizedBox(height: 8),
            ...rows,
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

/// Step 11: the visit is finished and locked.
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
        const SizedBox(height: 12),
        const Icon(Icons.check_circle, color: AppColors.good, size: 80),
        const SizedBox(height: 8),
        Text('✓ ${l10n.finishedTitle}', textAlign: TextAlign.center, style: theme.textTheme.titleLarge),
        const SizedBox(height: 20),
        if (state.visit.studyId case final studyId?) StudyIdCard(studyId: studyId, showHint: false),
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
