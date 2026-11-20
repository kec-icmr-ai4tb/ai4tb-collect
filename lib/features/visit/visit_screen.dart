import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/forms/form_definition.dart';
import '../../core/i18n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui/app_scaffold.dart';
import '../../core/ui/message_banner.dart';
import '../../core/ui/motion.dart';
import '../cough/cough_step_controller.dart';
import '../cough/widgets/cough_step_section.dart';
import '../xray/xray_section.dart';
import 'visit_controller.dart';
import 'widgets/question_tile.dart';
import 'widgets/review_view.dart';
import 'widgets/visit_parts.dart';

class VisitScreen extends ConsumerWidget {
  const VisitScreen({super.key, required this.visitId});

  final String visitId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return switch (ref.watch(visitControllerProvider(visitId))) {
      AsyncData(:final value) => _VisitView(visitId: visitId, state: value),
      AsyncError(:final error) => AppScaffold(
        title: Text(l10n.appTitle),
        body: Padding(
          padding: const EdgeInsets.all(AppSizes.gutter),
          child: MessageBanner(
            icon: Icons.error_outline,
            text: error is VisitNotFound ? l10n.visitNotFound : l10n.openFailed('$error'),
          ),
        ),
      ),
      _ => AppScaffold(title: Text(l10n.appTitle), body: const Center(child: CircularProgressIndicator())),
    };
  }
}

class _VisitView extends ConsumerStatefulWidget {
  const _VisitView({required this.visitId, required this.state});

  final String visitId;
  final VisitState state;

  @override
  ConsumerState<_VisitView> createState() => _VisitViewState();
}

class _VisitViewState extends ConsumerState<_VisitView> {
  /// The missing question to show after a tap on the greyed-out Next, and a counter that
  /// replays the glow on every tap.
  String? _glowKey;
  int _glows = 0;

  VisitController get _controller => ref.read(visitControllerProvider(widget.visitId).notifier);

  Future<void> _exit() async {
    if (_recording) return;
    FocusScope.of(context).unfocus();
    await _controller.flush();
    if (mounted) context.go('/');
  }

  Future<void> _next() async {
    final unusual = widget.state.unconfirmedUnusual;
    if (unusual.isNotEmpty) {
      if (await _confirmUnusual(unusual) != true) return;
      _controller.confirmUnusual(unusual);
    }
    if (!mounted) return;
    FocusScope.of(context).unfocus();
    if (await _controller.next()) _scrollToTop();
  }

  Future<void> _back() async {
    if (_recording) return;
    if (widget.state.completed) return _exit();
    FocusScope.of(context).unfocus();
    if (await _controller.back()) {
      _scrollToTop();
    } else {
      await _exit();
    }
  }

  Future<void> _endVisit(Question q) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.endVisitTitle),
        content: Text(l10n.endVisitBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.cancel)),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.bad),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.endVisit),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await _controller.endVisit(q);
    if (mounted) context.go('/');
  }

  Future<void> _finish() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.finishConfirmTitle),
        content: Text(l10n.finishConfirmBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.cancel)),
          FilledButton.icon(
            onPressed: () => Navigator.pop(context, true),
            icon: const Icon(Icons.lock),
            label: Text(l10n.finishVisit),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    if (await _controller.finish()) _scrollToTop();
  }

  Future<void> _edit(int step) async {
    await _controller.editStep(step);
    _scrollToTop();
  }

  bool get _recording =>
      widget.state.currentStep.kind == StepKind.cough && ref.read(coughStepProvider(widget.visitId)).busy;

  Future<bool?> _confirmUnusual(List<Question> questions) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final values = widget.state.values;
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('⚠ ${l10n.checkValuesTitle}'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.checkValuesBody),
              const SizedBox(height: 12),
              for (final q in questions)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(
                    '${q.label.of(lang)}: ${values[q.key]} ${q.unit?.of(lang) ?? ''}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.checkValuesChange)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l10n.checkValuesConfirm)),
        ],
      ),
    );
  }

  /// A new step starts at the top by itself (it is a new list); only the glow is reset.
  void _scrollToTop() => setState(() => _glowKey = null);

  void _showMissing() {
    final status = widget.state.status;
    final first = [...status.invalid, ...status.missing].firstOrNull;
    if (first == null) return;
    setState(() {
      _glowKey = first.key;
      _glows++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final s = widget.state;
    final step = s.currentStep;
    final visible = s.visibility;
    final busy = step.kind == StepKind.cough && ref.watch(coughStepProvider(widget.visitId).select((c) => c.busy));

    // Every question is built; follow-up questions open and close under their parent.
    final questions = [
      for (final (i, q) in step.questions.indexed)
        Reveal(
          key: ValueKey('reveal_${q.key}'),
          visible: visible[q.key] == true,
          child: Rise(
            index: i,
            child: Padding(
              key: ValueKey(q.key),
              padding: const EdgeInsets.only(bottom: 16),
              child: Glow(
                trigger: _glowKey == q.key ? _glows : null,
                child: QuestionTile(
                  question: q,
                  value: s.values[q.key],
                  logic: s.logic,
                  invalid: s.invalid.contains(q.key),
                  onAnswer: _controller.answer,
                  checklist: step.kind == StepKind.cough && q.type == QuestionType.yesNo,
                ),
              ),
            ),
          ),
        ),
    ];

    final List<Widget> content = s.completed
        ? [FinishView(state: s)]
        : switch (step.kind) {
            StepKind.questions => [
              if (step.role == StepRoles.registration && s.visit.studyId != null) StudyIdCard(studyId: s.visit.studyId!),
              ...questions,
            ],
            StepKind.cough => [
              CoughStepSection(visitId: widget.visitId, state: s, checklist: questions, beforeRecord: _controller.flush),
            ],
            StepKind.xray => [...questions, if (s.xrayFileNeeded) XraySection(state: s)],
            StepKind.review => [ReviewView(state: s, onEdit: _edit)],
            StepKind.finish => [FinishView(state: s)],
          };

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_back());
      },
      child: AppScaffold(
        showBack: false,
        title: Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: busy ? null : _exit,
            style: TextButton.styleFrom(foregroundColor: Colors.white),
            icon: const Icon(Icons.save_rounded),
            label: FittedBox(fit: BoxFit.scaleDown, child: Text(l10n.saveAndExit)),
          ),
        ),
        body: Column(
          children: [
            StepHeader(state: s),
            if (s.saveFailed)
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSizes.gutter, 12, AppSizes.gutter, 0),
                child: MessageBanner(
                  icon: Icons.error_outline,
                  text: l10n.saveFailed,
                  actionLabel: l10n.dismiss,
                  onTap: _controller.dismissSaveError,
                ),
              ),
            Expanded(
              child: ClipRect(
                child: PageSlide(
                  index: s.completed ? s.form.steps.length : s.step,
                  child: ListView(
                    key: ValueKey('step-${s.step}-${s.completed}'),
                    padding: const EdgeInsets.all(AppSizes.gutter),
                    children: content,
                  ),
                ),
              ),
            ),
            VisitBottomBar(
              state: s,
              busy: busy,
              onBack: _back,
              onNext: _next,
              onFinish: _finish,
              onEndVisit: _endVisit,
              onHome: _exit,
              onBlockedNext: _showMissing,
            ),
          ],
        ),
      ),
    );
  }
}
