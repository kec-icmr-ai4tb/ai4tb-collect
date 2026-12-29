import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/db/db_providers.dart';
import '../../../core/forms/form_definition.dart';
import '../../../core/i18n/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/ui/app_icons.dart';
import '../../../core/ui/motion.dart';
import '../visit_controller.dart';

/// The step icons joined by a line (done steps green with a tick, the current one
/// pulsing, the rest grey; skipped steps faded), then "Step 3 of 11 · Symptoms".
class StepHeader extends StatelessWidget {
  const StepHeader({super.key, required this.state});

  final VisitState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final steps = state.form.steps;
    final shown = state.stepVisibility;
    final current = state.completed ? steps.length : state.step;

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.line)),
      ),
      padding: const EdgeInsets.fromLTRB(AppSizes.gutter, 12, AppSizes.gutter, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Row(
                children: [
                  for (var i = 0; i < steps.length; i++) ...[
                    if (i > 0)
                      Container(
                        width: 8,
                        height: 3,
                        color: i <= current && state.isStepComplete(i - 1) ? AppColors.good : AppColors.line,
                      ),
                    _StepDot(
                      icon: AppIcons.named(steps[i].icon ?? 'info'),
                      done: i < current && state.isStepComplete(i),
                      current: i == current,
                      skipped: !shown[i],
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.stepProgress(state.step + 1, steps.length),
                  style: theme.textTheme.titleSmall?.copyWith(color: AppColors.primary),
                ),
              ),
              if (state.visit.studyId case final studyId?)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: AppColors.primarySoft, borderRadius: BorderRadius.circular(AppRadii.chip)),
                  child: Text(
                    studyId,
                    style: theme.textTheme.labelMedium?.copyWith(color: AppColors.primaryDark, fontWeight: FontWeight.w800),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 2),
          Text(state.currentStep.title.of(lang), style: theme.textTheme.titleLarge),
        ],
      ),
    );
  }
}

class _StepDot extends StatelessWidget {
  const _StepDot({required this.icon, required this.done, required this.current, required this.skipped});

  final IconData icon;
  final bool done;
  final bool current;
  final bool skipped;

  @override
  Widget build(BuildContext context) {
    final (fill, fg) = switch ((done, current)) {
      (true, _) => (AppColors.good, Colors.white),
      (_, true) => (AppColors.primary, Colors.white),
      _ => (AppColors.ground, AppColors.inkSoft),
    };
    final dot = Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        color: fill,
        shape: BoxShape.circle,
        border: Border.all(color: done || current ? fill : AppColors.lineStrong, width: 1.5),
      ),
      child: Icon(done ? Icons.check_rounded : icon, size: 18, color: fg),
    );
    return Opacity(
      opacity: skipped ? 0.35 : 1,
      child: current ? Breathe(color: AppColors.primary, child: dot) : dot,
    );
  }
}

/// Back / Next, plus a line saying what is still missing. Tapping Next while it is
/// greyed out calls [onBlockedNext] (the screen then shows the first missing answer).
class VisitBottomBar extends StatelessWidget {
  const VisitBottomBar({
    super.key,
    required this.state,
    required this.onBack,
    required this.onNext,
    required this.onFinish,
    required this.onEndVisit,
    required this.onHome,
    this.onBlockedNext,
    this.busy = false,
  });

  final VisitState state;
  final VoidCallback onBack;
  final VoidCallback onNext;
  final VoidCallback onFinish;
  final ValueChanged<Question> onEndVisit;
  final VoidCallback onHome;
  final VoidCallback? onBlockedNext;

  /// A recording is running: nothing else can be pressed.
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;

    if (state.completed) {
      return _Bar(
        child: FilledButton.icon(onPressed: onHome, icon: const Icon(Icons.home_rounded), label: Text(l10n.backToHome)),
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
        icon: const Icon(Icons.lock_rounded),
        label: Text(l10n.finishVisit),
      ),
      _ => FilledButton.icon(
        onPressed: enabled ? onNext : null,
        icon: const Icon(Icons.arrow_forward_rounded),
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
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  blockedBy != null ? Icons.block_rounded : Icons.error_outline_rounded,
                  size: 20,
                  color: blockedBy != null ? AppColors.bad : AppColors.warning,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    message,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: blockedBy != null ? AppColors.bad : AppColors.ink,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
          ],
          if (blockedBy != null) ...[
            OutlinedButton.icon(
              onPressed: busy ? null : () => onEndVisit(blockedBy),
              icon: const Icon(Icons.cancel_rounded),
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
                  icon: const Icon(Icons.arrow_back_rounded),
                  label: Text(l10n.back),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onTap: enabled || busy ? null : onBlockedNext,
                  child: forward,
                ),
              ),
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
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      padding: const EdgeInsets.fromLTRB(AppSizes.gutter, 10, AppSizes.gutter, 12),
      child: child,
    );
  }
}

class StudyIdCard extends ConsumerWidget {
  const StudyIdCard({super.key, required this.studyId, this.showHint = true, this.hospitalId});

  final String studyId;
  final bool showHint;

  /// Shown smaller under the study ID (Finish screen, on the phone only).
  final String? hospitalId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final datasetId = ref.watch(datasetIdProvider(studyId)).value;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.primaryWash,
        borderRadius: BorderRadius.circular(AppRadii.card),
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
              style: const TextStyle(fontSize: 38, fontWeight: FontWeight.w800, letterSpacing: 1, color: AppColors.primary),
            ),
          ),
          if (datasetId != null)
            Text(
              l10n.datasetIdLine(datasetId),
              key: const ValueKey('dataset_id'),
              style: theme.textTheme.titleMedium?.copyWith(color: AppColors.ink),
            ),
          if (hospitalId != null)
            Text(l10n.hospitalIdLine(hospitalId!), style: theme.textTheme.titleMedium?.copyWith(color: AppColors.ink)),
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
  const InfoBox({super.key, required this.children, this.color = AppColors.primaryWash, this.border = AppColors.line});

  final List<Widget> children;
  final Color color;
  final Color border;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppRadii.field + 2),
        border: Border.all(color: border),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
    );
  }
}

/// "Please check": answers that contradict each other. Never blocks.
class CheckNotes extends StatelessWidget {
  const CheckNotes({super.key, required this.checks});

  final List<FormCheck> checks;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final lang = Localizations.localeOf(context).languageCode;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final c in checks)
          Padding(
            key: ValueKey('check_${c.key}'),
            padding: const EdgeInsets.only(top: 10),
            child: Semantics(
              liveRegion: true,
              child: InfoBox(
                color: AppColors.warningSoft,
                border: AppColors.warning,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.warning_amber_rounded, color: AppColors.warning),
                      const SizedBox(width: 8),
                      Expanded(child: Text(l10n.contradictionTitle, style: text.titleSmall)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(c.message.of(lang), style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                  Text(l10n.contradictionHint, style: text.bodySmall),
                ],
              ),
            ),
          ),
      ],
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
