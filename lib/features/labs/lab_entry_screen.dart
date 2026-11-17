import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/context/app_context.dart';
import '../../core/db/audit_repository.dart';
import '../../core/db/db_providers.dart';
import '../../core/db/lab_repository.dart';
import '../../core/forms/form_definition.dart';
import '../../core/forms/form_logic.dart';
import '../../core/forms/form_providers.dart';
import '../../core/i18n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui/app_scaffold.dart';
import '../../core/ui/message_banner.dart';
import '../records/record_parts.dart';
import '../visit/widgets/question_tile.dart';
import '../visit/widgets/review_view.dart';
import '../visit/widgets/visit_parts.dart';
import 'labs_providers.dart';

enum LabEntryKind { test, classification }

/// Enters a new lab test or the final classification, or changes a saved one (with a reason).
class LabEntryScreen extends ConsumerWidget {
  const LabEntryScreen({super.key, required this.studyId, required this.kind, this.testId, this.reason});

  final String studyId;
  final LabEntryKind kind;

  /// The lab test being changed; null for a new one.
  final String? testId;

  /// Why a saved entry is being changed. Needed for changes, not for a first entry.
  final String? reason;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final form = ref.watch(labFormProvider).value;
    final tests = ref.watch(labTestsProvider(studyId));
    final classification = ref.watch(classificationProvider(studyId));

    Widget message(String text) => AppScaffold(
      title: Text(studyId),
      body: Padding(
        padding: const EdgeInsets.all(AppSizes.gutter),
        child: MessageBanner(icon: Icons.info_outline, text: text),
      ),
    );

    if (form == null || !tests.hasValue || !classification.hasValue) {
      return AppScaffold(title: Text(studyId), body: const Center(child: CircularProgressIndicator()));
    }

    final List<int> steps;
    final Map<String, String?>? saved;
    switch (kind) {
      case LabEntryKind.test:
        final step = form.stepWithRole(StepRoles.labTest);
        if (step == null) return message(l10n.labNotFound);
        steps = [step];
        if (testId == null) {
          saved = null;
        } else {
          final row = tests.value!.where((t) => t.id == testId).firstOrNull;
          if (row == null || row.status != LabStatus.kept) return message(l10n.labNotFound);
          saved = decodeAnswers(row.answers);
        }
      case LabEntryKind.classification:
        steps = [
          for (var i = 0; i < form.steps.length; i++)
            if (form.steps[i].role != StepRoles.labTest) i,
        ];
        final row = classification.value;
        saved = row == null ? null : decodeAnswers(row.answers);
    }
    if (saved != null && reason == null) return message(l10n.amendNoReason);

    return _LabEntryView(
      key: ValueKey('$kind$testId'),
      studyId: studyId,
      kind: kind,
      form: form,
      steps: steps,
      saved: saved,
      testId: testId,
      reason: reason,
    );
  }
}

class _LabEntryView extends ConsumerStatefulWidget {
  const _LabEntryView({
    super.key,
    required this.studyId,
    required this.kind,
    required this.form,
    required this.steps,
    required this.saved,
    required this.testId,
    required this.reason,
  });

  final String studyId;
  final LabEntryKind kind;
  final FormDefinition form;
  final List<int> steps;

  /// The answers as saved; null for a first entry.
  final Map<String, String?>? saved;
  final String? testId;
  final String? reason;

  @override
  ConsumerState<_LabEntryView> createState() => _LabEntryViewState();
}

class _LabEntryViewState extends ConsumerState<_LabEntryView> {
  late final Map<String, String?> _draft = {...?widget.saved};
  late final FormLogic _logic = FormLogic(widget.form);
  final Set<String> _invalid = {};
  bool _saving = false;
  String? _error;

  bool get _isNew => widget.saved == null;

  Iterable<Question> get _questions => [for (final i in widget.steps) ...widget.form.steps[i].questions];

  List<StepStatus> get _statuses => [for (final i in widget.steps) _logic.stepStatus(i, _draft, invalid: _invalid)];

  /// What will be saved: shown questions only, empty optional ones as "not answered".
  Map<String, String?> get _finalValues {
    final visible = _logic.visibility(_draft);
    return {
      for (final q in _questions)
        if (visible[q.key] == true)
          q.key: _draft[q.key] ?? (q.required || q.type == QuestionType.computed ? null : AnswerCodes.notAnswered),
    };
  }

  List<({String key, String? before, String? after})> _changes() {
    final before = widget.saved ?? const <String, String?>{};
    final after = _finalValues;
    return [
      for (final c in diffAnswers(before, after)) (key: c.key, before: c.oldValue, after: c.newValue),
    ];
  }

  bool get _dirty => _isNew ? _draft.values.any((v) => v != null) : _changes().isNotEmpty;

  void _answer(Question q, String? value, {bool invalid = false}) {
    setState(() {
      _draft[q.key] = value;
      invalid ? _invalid.add(q.key) : _invalid.remove(q.key);
    });
  }

  Future<void> _leave() async {
    if (_saving) return;
    final l10n = AppLocalizations.of(context);
    if (_dirty) {
      final ok = await confirmDanger(context, title: l10n.amendDiscardTitle, body: l10n.amendDiscardBody, action: l10n.discard);
      if (!ok) return;
    }
    if (mounted) context.pop(false);
  }

  Future<void> _save() async {
    final canSave = _statuses.every((s) => s.canProceed);
    if (!canSave || (!_isNew && _changes().isEmpty)) return;
    FocusScope.of(context).unfocus();
    if (await _confirm() != true || !mounted) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final stamp = AuditStamp.of(await ref.read(appContextProvider.future), widget.reason ?? EntryReasons.firstEntry);
      final repo = ref.read(labRepositoryProvider);
      final form = widget.form;
      final values = _finalValues;
      switch (widget.kind) {
        case LabEntryKind.test:
          if (widget.testId case final id?) {
            await repo.updateTest(id: id, formVersion: form.version, values: values, stamp: stamp);
          } else {
            await repo.addTest(
              studyId: widget.studyId,
              formId: form.formId,
              formVersion: form.version,
              values: values,
              summaryKey: form.questionWithRole(QuestionRoles.labTestType)?.key ?? '',
              stamp: stamp,
            );
          }
        case LabEntryKind.classification:
          await repo.saveClassification(
            studyId: widget.studyId,
            formId: form.formId,
            formVersion: form.version,
            values: values,
            summaryKey: form.questionWithRole(QuestionRoles.finalClassification)?.key ?? '',
            stamp: stamp,
          );
      }
      if (mounted) context.pop(true);
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<bool?> _confirm() {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final form = widget.form;
    final unusual = [for (final s in _statuses) ...s.unusual];
    String value(String key, String? v) => displayAnswer(l10n, lang, form.questions[key]!, v) ?? l10n.historyEmptyValue;

    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(_isNew ? l10n.labSaveNewTitle : l10n.amendConfirmTitle),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!_isNew)
                for (final c in _changes())
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text(
                      l10n.historyAnswer(form.questions[c.key]!.label.of(lang), value(c.key, c.before), value(c.key, c.after)),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
              for (final q in unusual)
                Text(
                  '${q.label.of(lang)}: ${l10n.unusualValue}',
                  style: const TextStyle(color: AppColors.warning, fontWeight: FontWeight.w600),
                ),
              const SizedBox(height: 8),
              Text(_isNew ? l10n.labSaveNewBody : l10n.amendConfirmBody),
              if (widget.reason case final reason?) Text(l10n.amendReasonLine(changeReasonText(l10n, reason))),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l10n.labSave)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final form = widget.form;
    final visible = _logic.visibility(_draft);
    final statuses = _statuses;
    final missing = [for (final s in statuses) ...s.missing];
    final invalid = [for (final s in statuses) ...s.invalid];
    final canSave = statuses.every((s) => s.canProceed);
    final changed = _isNew || _changes().isNotEmpty;

    String names(List<Question> qs) => qs.map((q) => q.label.of(lang)).join(', ');
    final message = invalid.isNotEmpty
        ? l10n.pleaseCorrect(names(invalid))
        : (missing.isNotEmpty ? l10n.stillToAnswer(names(missing)) : null);

    final heading = switch (widget.kind) {
      LabEntryKind.test when _isNew => l10n.labNewTest,
      LabEntryKind.test => l10n.labChangeTest,
      LabEntryKind.classification => l10n.labClassificationTitle,
    };

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_leave());
      },
      child: AppScaffold(
        title: Text(widget.studyId),
        body: Column(
          children: [
            Container(
              width: double.infinity,
              color: widget.reason == null ? const Color(0xFFF1F4F8) : const Color(0xFFFFF4E0),
              padding: const EdgeInsets.fromLTRB(AppSizes.gutter, 10, AppSizes.gutter, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(heading, style: theme.textTheme.titleLarge),
                  if (widget.reason case final reason?)
                    Text(
                      l10n.amendReasonLine(changeReasonText(l10n, reason)),
                      style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700, color: AppColors.warning),
                    ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppSizes.gutter),
                children: [
                  if (_error case final error?)
                    MessageBanner(
                      icon: Icons.error_outline,
                      text: l10n.saveError(error),
                      actionLabel: l10n.dismiss,
                      onTap: () => setState(() => _error = null),
                    ),
                  for (final i in widget.steps) ...[
                    if (widget.steps.length > 1) ...[
                      Text(form.steps[i].title.of(lang), style: theme.textTheme.titleLarge),
                      const SizedBox(height: 12),
                    ],
                    for (final q in form.steps[i].questions)
                      if (visible[q.key] == true)
                        Padding(
                          key: ValueKey(q.key),
                          padding: const EdgeInsets.only(bottom: 28),
                          child: QuestionTile(
                            question: q,
                            value: _draft[q.key],
                            logic: _logic,
                            invalid: _invalid.contains(q.key),
                            onAnswer: _answer,
                          ),
                        ),
                  ],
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
                      style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                  ],
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _saving ? null : _leave,
                          icon: const Icon(Icons.close),
                          label: Text(l10n.cancel),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: changed
                            ? FilledButton.icon(
                                onPressed: _saving || !canSave ? null : _save,
                                icon: const Icon(Icons.save),
                                label: FittedBox(fit: BoxFit.scaleDown, child: Text(l10n.labSave)),
                              )
                            : FilledButton.icon(
                                onPressed: () => context.pop(false),
                                icon: const Icon(Icons.check),
                                label: Text(l10n.amendDone),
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
