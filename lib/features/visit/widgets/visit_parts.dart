import 'package:material_ui/material_ui.dart';

import '../../../core/forms/form_definition.dart';
import '../../../core/i18n/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../visit_controller.dart';

/// "Step 3 of 11", progress bar, step name and study ID.
class StepHeader extends StatelessWidget {
  const StepHeader({super.key, required this.state});

  final VisitState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final total = state.form.steps.length;
    final shownStep = state.step + 1;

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
                  l10n.stepProgress(shownStep, total),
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
          const SizedBox(height: 8),
          Text(state.currentStep.title.of(lang), style: theme.textTheme.titleLarge),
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
    required this.onFinish,
    required this.onEndVisit,
    required this.onHome,
    this.busy = false,
  });

  final VisitState state;
  final VoidCallback onBack;
  final VoidCallback onNext;
  final VoidCallback onFinish;
  final ValueChanged<Question> onEndVisit;
  final VoidCallback onHome;

  /// A recording is running: nothing else can be pressed.
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;

    if (state.completed) {
      return _Bar(
        child: FilledButton.icon(onPressed: onHome, icon: const Icon(Icons.home), label: Text(l10n.backToHome)),
      );
    }

    final status = state.status;
    final kind = state.currentStep.kind;
    String names(List<Question> qs) => qs.map((q) => q.label.of(lang)).join(', ');
    String stepNames(List<int> steps) => steps.map((i) => state.form.steps[i].title.of(lang)).join(', ');

    final blockedBy = status.blockedBy;
    final needs = state.needs(state.step);
    final message = switch (status) {
      _ when blockedBy != null => blockedBy.blockMessage?.of(lang),
      _ when status.invalid.isNotEmpty => l10n.pleaseCorrect(names(status.invalid)),
      _ when status.missing.isNotEmpty => l10n.stillToAnswer(names(status.missing)),
      _ when needs.contains(StepNeed.coughRecording) => l10n.needCough,
      _ when needs.contains(StepNeed.xrayFile) => l10n.needXray,
      _ when needs.contains(StepNeed.earlierSteps) => l10n.needEarlierSteps(stepNames(state.incompleteSteps)),
      _ => null,
    };

    final enabled = state.canProceed && !busy;
    final Widget forward = switch (kind) {
      StepKind.review => FilledButton.icon(
        onPressed: enabled ? onFinish : null,
        icon: const Icon(Icons.lock),
        label: Text(l10n.finishVisit),
      ),
      _ => FilledButton.icon(
        onPressed: enabled ? onNext : null,
        icon: const Icon(Icons.arrow_forward),
        iconAlignment: IconAlignment.end,
        label: FittedBox(fit: BoxFit.scaleDown, child: Text(state.returnToReview ? l10n.backToReview : l10n.next)),
      ),
    };

    return _Bar(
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
              onPressed: busy ? null : () => onEndVisit(blockedBy),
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
                  onPressed: busy ? null : onBack,
                  icon: const Icon(Icons.arrow_back),
                  label: Text(l10n.back),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(child: forward),
            ],
          ),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.black26)),
      ),
      padding: const EdgeInsets.fromLTRB(AppSizes.gutter, 10, AppSizes.gutter, 12),
      child: child,
    );
  }
}

class StudyIdCard extends StatelessWidget {
  const StudyIdCard({super.key, required this.studyId, this.showHint = true});

  final String studyId;
  final bool showHint;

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
          if (showHint) ...[
            const SizedBox(height: 4),
            Text(l10n.studyIdHint, style: theme.textTheme.bodySmall),
          ],
        ],
      ),
    );
  }
}

/// A small coloured box with an icon and a message (status, tips, warnings).
class InfoBox extends StatelessWidget {
  const InfoBox({super.key, required this.children, this.color = const Color(0xFFF1F4F8), this.border = Colors.black26});

  final List<Widget> children;
  final Color color;
  final Color border;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: border),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
    );
  }
}

/// One line with a leading icon, used in tip lists.
class TipLine extends StatelessWidget {
  const TipLine({super.key, required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 26, color: AppColors.primary),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: Theme.of(context).textTheme.bodyMedium)),
        ],
      ),
    );
  }
}

/// Asks "are you sure?" before something that cannot be undone. Returns true if confirmed.
Future<bool> confirmDanger(
  BuildContext context, {
  required String title,
  required String body,
  required String action,
}) async {
  final l10n = AppLocalizations.of(context);
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(body),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.cancel)),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: AppColors.bad),
          onPressed: () => Navigator.pop(context, true),
          child: Text(action),
        ),
      ],
    ),
  );
  return confirmed == true;
}

/// Lets the worker pick one reason from a list. Returns the chosen code, or null.
Future<String?> pickReason(
  BuildContext context, {
  required String title,
  required List<(String, String)> reasons,
}) {
  final l10n = AppLocalizations.of(context);
  return showDialog<String>(
    context: context,
    builder: (context) => SimpleDialog(
      title: Text(title),
      children: [
        for (final (code, label) in reasons)
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, code),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(label, style: Theme.of(context).textTheme.bodyLarge),
            ),
          ),
        SimpleDialogOption(
          onPressed: () => Navigator.pop(context),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(l10n.cancel, style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700)),
          ),
        ),
      ],
    ),
  );
}
