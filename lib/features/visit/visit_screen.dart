import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/forms/form_definition.dart';
import '../../core/i18n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui/app_scaffold.dart';
import '../../core/ui/message_banner.dart';
import 'visit_controller.dart';
import 'widgets/question_tile.dart';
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
  final _scroll = ScrollController();

  VisitController get _controller => ref.read(visitControllerProvider(widget.visitId).notifier);

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _exit() async {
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

  void _scrollToTop() {
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final s = widget.state;
    final step = s.currentStep;
    final visible = s.visibility;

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
            onPressed: _exit,
            style: TextButton.styleFrom(foregroundColor: Colors.white),
            icon: const Icon(Icons.save),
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
              child: step == null
                  ? StepsDoneView(total: s.form.steps.length, onHome: _exit)
                  : ListView(
                      controller: _scroll,
                      padding: const EdgeInsets.all(AppSizes.gutter),
                      children: [
                        if (step.role == StepRoles.registration && s.visit.studyId != null)
                          StudyIdCard(studyId: s.visit.studyId!),
                        for (final q in step.questions)
                          if (visible[q.key] == true)
                            Padding(
                              key: ValueKey(q.key),
                              padding: const EdgeInsets.only(bottom: 28),
                              child: QuestionTile(
                                question: q,
                                value: s.values[q.key],
                                logic: s.logic,
                                invalid: s.invalid.contains(q.key),
                                onAnswer: _controller.answer,
                              ),
                            ),
                      ],
                    ),
            ),
            VisitBottomBar(state: s, onBack: _back, onNext: _next, onEndVisit: _endVisit),
          ],
        ),
      ),
    );
  }
}
