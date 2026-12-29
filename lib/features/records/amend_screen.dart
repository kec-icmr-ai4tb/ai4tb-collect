import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/context/app_context.dart';
import '../../core/db/amend_repository.dart';
import '../../core/db/audit_repository.dart';
import '../../core/db/db_providers.dart';
import '../../core/db/visit_repository.dart';
import '../../core/forms/form_definition.dart';
import '../../core/forms/form_providers.dart';
import '../../core/i18n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui/app_scaffold.dart';
import '../../core/ui/message_banner.dart';
import '../cough/cough_step_controller.dart';
import '../cough/widgets/cough_step_section.dart';
import '../visit/visit_controller.dart';
import '../visit/widgets/question_tile.dart';
import '../visit/widgets/review_view.dart';
import '../visit/widgets/visit_parts.dart';
import '../xray/xray_section.dart';
import 'amend_session.dart';
import 'record_parts.dart';

/// Changes one section of a finished visit. Answers are a draft until "Save changes";
/// recordings and X-ray files made here are saved (and logged) straight away.
class AmendScreen extends ConsumerWidget {
  const AmendScreen({super.key, required this.visitId, required this.step});

  final String visitId;
  final int step;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final reason = ref.watch(amendReasonProvider(visitId));
    final base = ref.watch(visitControllerProvider(visitId)).value;

    Widget message(String text) => AppScaffold(
      title: Text(l10n.amend),
      body: Padding(
        padding: const EdgeInsets.all(AppSizes.gutter),
        child: MessageBanner(icon: Icons.info_outline, text: text),
      ),
    );

    if (base == null) {
      return AppScaffold(title: Text(l10n.amend), body: const Center(child: CircularProgressIndicator()));
    }
    if (reason == null || !base.completed || step < 0 || step >= base.form.steps.length) {
      return message(l10n.amendNoReason);
    }
    return _AmendView(base: base, step: step, reason: reason);
  }
}

class _AmendView extends ConsumerStatefulWidget {
  const _AmendView({required this.base, required this.step, required this.reason});

  /// The visit as saved (recordings and files stay live).
  final VisitState base;
  final int step;
  final String reason;

  @override
  ConsumerState<_AmendView> createState() => _AmendViewState();
}

class _AmendViewState extends ConsumerState<_AmendView> {
  late final Map<String, String?> _draft = {...widget.base.values};
  final Set<String> _invalid = {};
  bool _saving = false;
  String? _error;

  FormStep get _formStep => widget.base.form.steps[widget.step];
  String get _visitId => widget.base.visit.id;

  /// The visit as it would be with the draft answers, shown on this step.
  VisitState get _state => widget.base.copyWith(
    visit: widget.base.visit.copyWith(currentStep: widget.step),
    values: _draft,
    invalid: _invalid,
  );

  /// The draft with empty optional questions stored as "not answered", as in the visit.
  Map<String, String?> get _finalValues => {
    ..._draft,
    for (final q in widget.base.logic.unansweredOptional(widget.step, _draft)) q.key: AnswerCodes.notAnswered,
  };

  List<AnswerChange> _changes() {
    final form = widget.base.form;
    final before = widget.base.values;
    final after = _finalValues;
    final keys = {
      for (final q in _formStep.questions) q.key,
      for (final q in form.questions.values)
        if (q.type == QuestionType.computed) q.key,
    };
    return [
      for (final key in keys)
        if (before[key] != after[key])
          AnswerChange(
            key: key,
            oldValue: before[key],
            newValue: after[key],
            isIdentifier: form.questions[key]!.store == AnswerStore.identifiers,
            isCohort: form.questions[key]!.role == QuestionRoles.cohort,
            mustBeUnique: form.questions[key]!.role == QuestionRoles.hospitalId,
          ),
    ];
  }

  void _answer(Question q, String? value, {bool invalid = false}) {
    setState(() {
      final before = {..._draft};
      _draft[q.key] = value;
      _draft.addAll(widget.base.logic.derived(before, _draft, savedWith: widget.base.savedWith));
      invalid ? _invalid.add(q.key) : _invalid.remove(q.key);
    });
  }

  bool get _recording => _formStep.kind == StepKind.cough && ref.read(coughStepProvider(_visitId)).busy;

  Future<void> _leave() async {
    if (_recording || _saving) return;
    final l10n = AppLocalizations.of(context);
    if (_changes().isNotEmpty) {
      final ok = await confirmDanger(context, title: l10n.amendDiscardTitle, body: l10n.amendDiscardBody, action: l10n.discard);
      if (!ok) return;
    }
    if (mounted) context.pop(false);
  }

  Future<void> _save() async {
    final changes = _changes();
    if (changes.isEmpty || !_state.status.canProceed) return;
    FocusScope.of(context).unfocus();
    if (await _confirm(changes) != true || !mounted) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final stamp = AuditStamp.of(await ref.read(appContextProvider.future), widget.reason);
      await ref
          .read(amendRepositoryProvider)
          .amendAnswers(visitId: _visitId, formVersion: widget.base.form.version, changes: changes, stamp: stamp);
      await ref.read(visitControllerProvider(_visitId).notifier).reload();
      if (mounted) context.pop(true);
    } on AlreadyRegistered catch (e) {
      if (mounted) setState(() => _error = AppLocalizations.of(context).hospitalIdUsedBy(e.studyId));
    } catch (e) {
      if (mounted) setState(() => _error = AppLocalizations.of(context).openFailed('$e'));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<bool?> _confirm(List<AnswerChange> changes) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final form = widget.base.form;
    final after = widget.base.copyWith(values: _finalValues);
    final wasIncomplete = widget.base.incompleteSteps.toSet();
    final newlyIncomplete = [for (final i in after.incompleteSteps) if (!wasIncomplete.contains(i)) form.steps[i].title.of(lang)];
    final unusual = _state.status.unusual;
    String value(Question q, String? v) => displayAnswer(l10n, lang, q, v) ?? l10n.historyEmptyValue;

    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.amendConfirmTitle),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final c in changes)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(
                    l10n.historyAnswer(
                      form.questions[c.key]!.label.of(lang),
                      value(form.questions[c.key]!, c.oldValue),
                      value(form.questions[c.key]!, c.newValue),
                    ),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              for (final q in unusual)
                Text(
                  '${q.label.of(lang)}: ${l10n.unusualValue}',
                  style: const TextStyle(color: AppColors.warning, fontWeight: FontWeight.w600),
                ),
              if (newlyIncomplete.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  '⚠ ${l10n.amendOtherSteps(newlyIncomplete.join(', '))}',
                  style: const TextStyle(color: AppColors.bad, fontWeight: FontWeight.w600),
                ),
              ],
              const SizedBox(height: 8),
              Text(l10n.amendConfirmBody),
              Text(l10n.amendReasonLine(changeReasonText(l10n, widget.reason))),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l10n.amendSave)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final s = _state;
    final step = _formStep;
    final busy = step.kind == StepKind.cough && ref.watch(coughStepProvider(_visitId).select((c) => c.busy));
    final siteTests = ref.watch(siteTestsProvider(s.visit.siteCode)).value;
    final changes = _changes();
    final status = s.status;
    final visible = s.visibility;

    final questions = [
      for (final q in step.questions)
        if (visible[q.key] == true)
          Padding(
            key: ValueKey(q.key),
            padding: const EdgeInsets.only(bottom: 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                QuestionTile(
                  question: q,
                  value: _draft[q.key],
                  values: _draft,
                  site: s.visit.siteCode,
                  allowed: q.role == QuestionRoles.testsPlanned ? siteTests : null,
                  logic: s.logic,
                  invalid: _invalid.contains(q.key),
                  onAnswer: _answer,
                ),
                CheckNotes(checks: s.contradictionsAt(q)),
              ],
            ),
          ),
    ];

    final content = switch (step.kind) {
      StepKind.cough => [CoughStepSection(visitId: _visitId, state: s, checklist: questions, beforeRecord: () async {})],
      StepKind.xray => [...questions, if (s.xrayFileNeeded) XraySection(state: s)],
      _ => questions,
    };

    String names(List<Question> qs) => qs.map((q) => q.label.of(lang)).join(', ');
    final needs = s.needs(widget.step);
    final message = switch (status) {
      _ when status.blockedBy != null => status.blockedBy!.blockMessage?.of(lang),
      _ when status.invalid.isNotEmpty => l10n.pleaseCorrect(names(status.invalid)),
      _ when status.missing.isNotEmpty => l10n.stillToAnswer(names(status.missing)),
      _ when needs.contains(StepNeed.coughRecording) => l10n.needCough,
      _ when needs.contains(StepNeed.xrayFile) => l10n.needXray,
      _ => null,
    };

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_leave());
      },
      child: AppScaffold(
        title: Text(l10n.amendTitle(s.visit.studyId ?? '')),
        body: Column(
          children: [
            Container(
              width: double.infinity,
              color: const Color(0xFFFFF4E0),
              padding: const EdgeInsets.fromLTRB(AppSizes.gutter, 10, AppSizes.gutter, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${widget.step + 1}. ${step.title.of(lang)}', style: theme.textTheme.titleLarge),
                  Text(
                    l10n.amendReasonLine(changeReasonText(l10n, widget.reason)),
                    style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700, color: AppColors.warning),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.all(AppSizes.gutter),
                children: [
                  if (_error case final error?)
                    MessageBanner(
                      icon: Icons.error_outline,
                      text: error,
                      actionLabel: l10n.dismiss,
                      onTap: () => setState(() => _error = null),
                    ),
                  Text(l10n.amendIntro, style: theme.textTheme.bodyMedium),
                  const SizedBox(height: 16),
                  ...content,
                ],
              ),
            ),
            Container(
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
                        color: status.blockedBy != null ? AppColors.bad : Colors.black87,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: busy || _saving ? null : _leave,
                          icon: const Icon(Icons.close),
                          label: Text(l10n.cancel),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: changes.isEmpty
                            ? FilledButton.icon(
                                onPressed: busy ? null : () => context.pop(false),
                                icon: const Icon(Icons.check),
                                label: Text(l10n.amendDone),
                              )
                            : FilledButton.icon(
                                onPressed: busy || _saving || !status.canProceed ? null : _save,
                                icon: const Icon(Icons.save),
                                label: FittedBox(fit: BoxFit.scaleDown, child: Text(l10n.amendSave)),
                              ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
