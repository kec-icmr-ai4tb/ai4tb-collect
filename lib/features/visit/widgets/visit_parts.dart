import 'package:material_ui/material_ui.dart';

import '../../../core/forms/form_definition.dart';
import '../../../core/i18n/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../visit_controller.dart';

/// "Step 3 of 7", progress bar, step name and study ID.
class StepHeader extends StatelessWidget {
  const StepHeader({super.key, required this.state});

  final VisitState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final total = state.form.steps.length;
    final shownStep = state.stepsDone ? total : state.step + 1;

    return Container(
      width: double.infinity,
      color: const Color(0xFFF1F4F8),
      padding: const EdgeInsets.fromLTRB(AppSizes.gutter, 10, AppSizes.gutter, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  state.stepsDone ? l10n.stepsDoneTitle(total) : l10n.stepProgress(shownStep, total),
                  style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              if (state.visit.studyId case final studyId?)
                Text(
                  studyId,
                  style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700, color: AppColors.primary),
                ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(value: shownStep / total, minHeight: 8),
          ),
          if (state.currentStep case final step?) ...[
            const SizedBox(height: 8),
            Text(step.title.of(lang), style: theme.textTheme.titleLarge),
          ],
        ],
      ),
    );
  }
}

/// Back / Next, plus a line saying what is still missing.
class VisitBottomBar extends StatelessWidget {
  const VisitBottomBar({
    super.key,
    required this.state,
    required this.onBack,
    required this.onNext,
    required this.onEndVisit,
  });

  final VisitState state;
  final VoidCallback onBack;
  final VoidCallback onNext;
  final ValueChanged<Question> onEndVisit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final status = state.stepsDone ? null : state.status;
    String names(List<Question> qs) => qs.map((q) => q.label.of(lang)).join(', ');

    final blockedBy = status?.blockedBy;
    final message = switch (status) {
      null => null,
      _ when blockedBy != null => blockedBy.blockMessage?.of(lang),
      _ when status.invalid.isNotEmpty => l10n.pleaseCorrect(names(status.invalid)),
      _ when status.missing.isNotEmpty => l10n.stillToAnswer(names(status.missing)),
      _ => null,
    };

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.black26)),
      ),
      padding: const EdgeInsets.fromLTRB(AppSizes.gutter, 10, AppSizes.gutter, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (message != null) ...[
            Text(
              message,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: blockedBy != null ? AppColors.bad : Colors.black87,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
          ],
          if (blockedBy != null) ...[
            OutlinedButton.icon(
              onPressed: () => onEndVisit(blockedBy),
              icon: const Icon(Icons.cancel_outlined),
              label: Text(l10n.endVisit),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.bad,
                side: const BorderSide(color: AppColors.bad, width: 2),
              ),
            ),
            const SizedBox(height: 8),
          ],
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onBack,
                  icon: const Icon(Icons.arrow_back),
                  label: Text(l10n.back),
                ),
              ),
              if (status != null) ...[
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: status.canProceed ? onNext : null,
                    icon: const Icon(Icons.arrow_forward),
                    iconAlignment: IconAlignment.end,
                    label: Text(l10n.next),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class StudyIdCard extends StatelessWidget {
  const StudyIdCard({super.key, required this.studyId});

  final String studyId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F0F8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primary, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.studyIdLabel, style: theme.textTheme.bodyMedium),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              studyId,
              style: const TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.w800,
                letterSpacing: 1,
                color: AppColors.primary,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(l10n.studyIdHint, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}

class StepsDoneView extends StatelessWidget {
  const StepsDoneView({super.key, required this.total, required this.onHome});

  final int total;
  final VoidCallback onHome;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(AppSizes.gutter),
      children: [
        const SizedBox(height: 24),
        const Icon(Icons.check_circle, color: AppColors.good, size: 72),
        const SizedBox(height: 12),
        Text('✓ ${l10n.stepsDoneTitle(total)}', textAlign: TextAlign.center, style: theme.textTheme.titleLarge),
        const SizedBox(height: 12),
        Text(l10n.stepsDoneBody, textAlign: TextAlign.center, style: theme.textTheme.bodyMedium),
        const SizedBox(height: 32),
        FilledButton.icon(onPressed: onHome, icon: const Icon(Icons.home), label: Text(l10n.backToHome)),
      ],
    );
  }
}
