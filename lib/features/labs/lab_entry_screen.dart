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
import '../../core/labs/lab_cards.dart';
import '../../core/scan/report_parser.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui/app_icons.dart';
import '../../core/ui/app_scaffold.dart';
import '../../core/ui/message_banner.dart';
import '../records/record_parts.dart';
import '../scan/paddle_report_reader.dart';
import '../scan/report_check_screen.dart';
import '../scan/scan_report.dart';
import '../visit/widgets/question_tile.dart';
import '../visit/widgets/review_view.dart';
import '../visit/widgets/visit_parts.dart';
import 'lab_readback_screen.dart';
import 'lab_widgets.dart';
import 'labs_providers.dart';

/// A lab test from its card, the radiologist's X-ray reading, or the final classification.
enum LabEntryKind { test, xray, classification }

/// Enters a result copied from the written report, or changes a saved one (with a reason).
/// Every save goes through the full-screen read-back first.
class LabEntryScreen extends ConsumerWidget {
  const LabEntryScreen({
    super.key,
    required this.studyId,
    required this.kind,
    this.testId,
    this.testType,
    this.reason,
    this.scanNow = false,
  });

  final String studyId;
  final LabEntryKind kind;

  /// The lab entry being changed; null for a new one.
  final String? testId;

  /// A new lab entry: the test's code, from its card.
  final String? testType;

  /// Why a saved entry is being changed. Needed for changes, not for a first entry.
  final String? reason;

  /// Opened with "Scan report": the camera opens at once.
  final bool scanNow;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final form = ref.watch(labFormProvider).value;
    final cards = ref.watch(labCardsProvider).value;
    final tests = ref.watch(labTestsProvider(studyId));
    final classification = ref.watch(classificationProvider(studyId));
    final followUps = ref.watch(followUpsProvider).value;

    Widget message(String text) => AppScaffold(
      title: Text(studyId),
      body: Padding(
        padding: const EdgeInsets.all(AppSizes.gutter),
        child: MessageBanner(icon: Icons.info_outline, text: text),
      ),
    );

    if (form == null || cards == null || !tests.hasValue || !classification.hasValue || followUps == null) {
      return AppScaffold(title: Text(studyId), body: const Center(child: CircularProgressIndicator()));
    }
    final classified = classification.value == null ? const <String, String?>{} : decodeAnswers(classification.value!.answers);

    final int step;
    Map<String, String?>? saved;
    var initial = <String, String?>{};
    switch (kind) {
      case LabEntryKind.test:
        final index = form.stepWithRole(StepRoles.labTest);
        final typeKey = form.questionWithRole(QuestionRoles.labTestType)?.key;
        if (index == null || typeKey == null) return message(l10n.labNotFound);
        step = index;
        if (testId case final id?) {
          final row = tests.value!.where((t) => t.id == id).firstOrNull;
          if (row == null || row.status != LabStatus.kept) return message(l10n.labNotFound);
          saved = decodeAnswers(row.answers);
        } else {
          final type = form.questions[typeKey]!.choice(testType);
          if (type == null || type.isRetired) return message(l10n.labNotFound);
          initial = {typeKey: type.value};
        }
      case LabEntryKind.xray:
        final index = cards.xrayStep == null ? -1 : form.steps.indexOf(cards.xrayStep!);
        if (index < 0) return message(l10n.labNotFound);
        step = index;
        saved = _savedOf(form.steps[step], classified);
      case LabEntryKind.classification:
        final index = form.steps.indexWhere(
          (s) => s.questions.any((q) => q.role == QuestionRoles.finalClassification),
        );
        if (index < 0) return message(l10n.labNotFound);
        step = index;
        saved = _savedOf(form.steps[step], classified);
    }
    if (saved != null && reason == null) return message(l10n.amendNoReason);

    final item = followUps.where((f) => f.participant.studyId == studyId).firstOrNull;
    return _LabEntryView(
      key: ValueKey('$kind$testId$testType'),
      studyId: studyId,
      kind: kind,
      form: form,
      cards: cards,
      step: step,
      saved: saved,
      initial: initial,
      testId: testId,
      reason: reason,
      scanNow: scanNow,
      followUp: item,
      classified: classified,
    );
  }

  /// This step's saved answers, or null when the step has not been entered yet.
  static Map<String, String?>? _savedOf(FormStep step, Map<String, String?> values) {
    final mine = {
      for (final q in step.questions)
        if (values[q.key] != null) q.key: values[q.key],
    };
    return mine.isEmpty ? null : mine;
  }
}

class _LabEntryView extends ConsumerStatefulWidget {
  const _LabEntryView({
    super.key,
    required this.studyId,
    required this.kind,
    required this.form,
    required this.cards,
    required this.step,
    required this.saved,
    required this.initial,
    required this.testId,
    required this.reason,
    required this.scanNow,
    required this.followUp,
    required this.classified,
  });

  final String studyId;
  final LabEntryKind kind;
  final FormDefinition form;
  final LabCards cards;
  final int step;

  /// The answers as saved; null for a first entry.
  final Map<String, String?>? saved;
  final Map<String, String?> initial;
  final String? testId;
  final String? reason;
  final bool scanNow;
  final FollowUpSummary? followUp;

  /// The X-ray reading and final classification as saved.
  final Map<String, String?> classified;

  @override
  ConsumerState<_LabEntryView> createState() => _LabEntryViewState();
}

class _LabEntryViewState extends ConsumerState<_LabEntryView> {
  late final FormLogic _logic = FormLogic(widget.form);
  late final Map<String, String?> _draft = {
    ...widget.initial,
    if (widget.saved == null)
      for (final q in _questions) q.key: ?_logic.initialValue(q),
    ...?widget.saved,
  };

  /// The draft as the screen opened (with the defaults), to know whether anything was changed.
  late final Map<String, String?> _start;
  final Set<String> _invalid = {};
  bool _saving = false;
  bool _reading = false;
  String? _error;
  String? _scanError;

  /// What the last scan read, per question; empty when typed by hand.
  Map<String, FieldReading> _scanned = const {};

  bool get _isNew => widget.saved == null;
  FormStep get _step => widget.form.steps[widget.step];
  List<Question> get _questions => _step.questions;
  String? get _typeKey => widget.form.questionWithRole(QuestionRoles.labTestType)?.key;

  StepStatus get _status => _logic.stepStatus(widget.step, _draft, invalid: _invalid);

  /// The result question shown now (e.g. the culture result for a culture).
  Question? get _resultQuestion {
    final visible = _logic.visibility(_draft);
    return _questions.where((q) => q.role == QuestionRoles.result && visible[q.key] == true).firstOrNull;
  }

  Choice? get _notDoneChoice => _resultQuestion?.choices.where((c) => c.notDone && !c.isRetired).firstOrNull;

  /// What will be saved: the shown answers, plus any saved answer to a question no longer asked
  /// (kept as it was). Empty optional answers are stored as "not answered".
  Map<String, String?> get _finalValues {
    final visible = _logic.visibility(_draft);
    final saved = widget.saved ?? const <String, String?>{};
    return {
      for (final q in _questions)
        if (visible[q.key] == true)
          q.key: _draft[q.key] ?? (q.required || q.type == QuestionType.computed ? null : AnswerCodes.notAnswered)
        else if (q.isRetired && saved[q.key] != null)
          q.key: saved[q.key],
    };
  }

  List<AnswerChangeLine> _changes() {
    final before = widget.saved ?? const <String, String?>{};
    return [for (final c in diffAnswers(before, _finalValues)) (key: c.key, before: c.oldValue, after: c.newValue)];
  }

  bool get _dirty => _isNew ? _draft.entries.any((e) => _start[e.key] != e.value) : _changes().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _start = {..._draft};
    if (widget.scanNow) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        final tests = await ref.read(scannableTestsProvider.future);
        if (mounted && tests.contains(_scanTest)) await _scan(ReportSource.camera);
      });
    }
  }

  /// The test a scan is for. Only a new entry can be scanned; a saved one is changed by hand.
  String? get _scanTest => _isNew && widget.kind == LabEntryKind.test ? widget.initial[_typeKey] : null;

  /// Fills in the answers the user compared with the paper. What the scan could not read stays empty,
  /// so a default (sputum, today) never stands in for it.
  Future<void> _scan(ReportSource source) async {
    setState(() => _scanError = null);
    try {
      final hospitalId = await ref.read(hospitalIdProvider(widget.studyId).future);
      if (!mounted) return;
      final scan = await scanReport(
        context,
        ref,
        testCode: _scanTest!,
        source: source,
        hospitalId: hospitalId,
        onReading: (reading) => setState(() => _reading = reading),
      );
      if (scan == null || !mounted) return;
      setState(() {
        _scanned = scan.readings;
        for (final key in _scanned.keys) {
          _draft[key] = scan.answers[key];
          _invalid.remove(key);
        }
      });
      if (_status.canProceed) await _save();
    } catch (e) {
      if (mounted) setState(() => _scanError = '$e');
    }
  }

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

  LabOverview _overviewAfter(Map<String, String?> values) {
    final f = widget.followUp;
    final classification = widget.kind == LabEntryKind.test ? widget.classified : {...widget.classified, ...values};
    return widget.cards.build(
      planned: f?.planned,
      added: f?.added ?? const [],
      tests: f?.tests ?? const [],
      classification: classification,
    );
  }

  Future<void> _save() async {
    if (!_status.canProceed || (!_isNew && _changes().isEmpty)) return;
    FocusScope.of(context).unfocus();
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final form = widget.form;
    final values = _finalValues;
    final hospitalId = await ref.read(hospitalIdProvider(widget.studyId).future);
    if (!mounted) return;

    final visible = _logic.visibility(values);
    String words(Question q, String? v) => displayAnswer(l10n, lang, q, v, values) ?? l10n.historyEmptyValue;
    final lines = <ReadbackLine>[
      for (final q in _questions)
        if (visible[q.key] == true && q.key != _typeKey && values[q.key] != null)
          (
            label: q.label.of(lang),
            value: words(q, values[q.key]),
            code: resultKeys.contains(q.key) ? values[q.key] : null,
          ),
    ];
    final warnings = widget.kind == LabEntryKind.classification
        ? [for (final w in _overviewAfter(values).warnings) labWarningText(l10n, lang, w)]
        : const <String>[];
    final ok = await LabReadbackScreen.show(
      context,
      LabReadbackScreen(
        title: _title(l10n, lang),
        icon: _icon,
        studyId: widget.studyId,
        hospitalId: hospitalId,
        lines: lines,
        changes: _isNew
            ? const []
            : [
                for (final c in _changes())
                  l10n.historyAnswer(
                    form.questions[c.key]!.label.of(lang),
                    words(form.questions[c.key]!, c.before),
                    words(form.questions[c.key]!, c.after),
                  ),
              ],
        reasonLine: widget.reason == null ? null : l10n.amendReasonLine(changeReasonText(l10n, widget.reason!)),
        warnings: warnings,
      ),
    );
    if (!ok || !mounted) return;

    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final stamp = AuditStamp.of(await ref.read(appContextProvider.future), widget.reason ?? EntryReasons.firstEntry);
      final repo = ref.read(labRepositoryProvider);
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
              summaryKey: _typeKey ?? '',
              stamp: stamp,
            );
          }
        case LabEntryKind.xray || LabEntryKind.classification:
          await repo.saveClassification(
            studyId: widget.studyId,
            formId: form.formId,
            formVersion: form.version,
            values: {
              for (final q in _questions) q.key: values[q.key],
            },
            summaryKey: (_resultQuestion ?? _questions.first).key,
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

  String _title(AppLocalizations l10n, String lang) {
    if (widget.kind == LabEntryKind.classification) return l10n.labClassificationTitle;
    if (widget.kind == LabEntryKind.xray) return _step.title.of(lang);
    final code = widget.cards.cardCodeOf(_draft);
    final choice = code == null ? null : widget.cards.testChoice(code);
    return choice == null ? l10n.labNewTest : choiceLabel(l10n, choice, lang);
  }

  IconData get _icon {
    if (widget.kind == LabEntryKind.classification) return AppIcons.named(_step.icon ?? 'verified');
    if (widget.kind == LabEntryKind.xray) return AppIcons.named(_step.icon ?? 'step_xray');
    final code = widget.cards.cardCodeOf(_draft);
    return AppIcons.named((code == null ? null : widget.cards.testChoice(code))?.icon ?? 'labs');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final visible = _logic.visibility(_draft);
    final status = _status;
    final changed = _isNew || _changes().isNotEmpty;
    final notDone = _notDoneChoice;
    final result = _resultQuestion;
    final canScan = ref.watch(scannableTestsProvider).value?.contains(_scanTest) ?? false;
    if (canScan) ref.watch(reportTextReaderProvider);

    String names(List<Question> qs) => qs.map((q) => q.label.of(lang)).join(', ');
    final message = status.invalid.isNotEmpty
        ? l10n.pleaseCorrect(names(status.invalid))
        : (status.missing.isNotEmpty ? l10n.stillToAnswer(names(status.missing)) : null);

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
              color: widget.reason == null ? AppColors.labsSoft : const Color(0xFFFFF4E0),
              padding: const EdgeInsets.fromLTRB(AppSizes.gutter, 10, AppSizes.gutter, 12),
              child: Row(
                children: [
                  Icon(_icon, color: AppColors.labs, size: 32),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_title(l10n, lang), style: theme.textTheme.titleLarge),
                        if (widget.kind != LabEntryKind.classification)
                          Text(l10n.labCopyFromReport, style: theme.textTheme.bodySmall),
                        if (widget.reason case final reason?)
                          Text(
                            l10n.amendReasonLine(changeReasonText(l10n, reason)),
                            style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700, color: AppColors.warning),
                          ),
                      ],
                    ),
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
                  if (_scanError case final error?)
                    MessageBanner(
                      icon: Icons.error_outline_rounded,
                      text: l10n.scanFailed(error),
                      actionLabel: l10n.dismiss,
                      onTap: () => setState(() => _scanError = null),
                    ),
                  if (canScan) ReportScanBox(reading: _reading, onScan: _saving ? null : _scan),
                  for (final q in _questions)
                    if (visible[q.key] == true && q.key != _typeKey)
                      Padding(
                        key: ValueKey(q.key),
                        padding: const EdgeInsets.only(bottom: 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (_scanned[q.key] case final reading?) ScanMark(reading: reading, value: _draft[q.key]),
                            QuestionTile(
                              question: q,
                              value: _draft[q.key],
                              values: _draft,
                              logic: _logic,
                              invalid: _invalid.contains(q.key),
                              onAnswer: _answer,
                            ),
                          ],
                        ),
                      ),
                  if (notDone != null && result != null)
                    OutlinedButton.icon(
                      key: const ValueKey('lab_not_done'),
                      onPressed: () => _answer(result, notDone.value),
                      icon: Icon(
                        _draft[result.key] == notDone.value ? Icons.check_circle_rounded : AppIcons.named('not_done'),
                      ),
                      label: Text(choiceLabel(l10n, notDone, lang, _draft)),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(64),
                        foregroundColor: _draft[result.key] == notDone.value ? Colors.white : AppColors.inkSoft,
                        backgroundColor: _draft[result.key] == notDone.value ? AppColors.inkSoft : null,
                        side: const BorderSide(color: AppColors.inkSoft, width: 2),
                      ),
                    ),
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
                                key: const ValueKey('lab_check_save'),
                                onPressed: _saving || _reading || !status.canProceed ? null : _save,
                                icon: const Icon(Icons.fact_check_rounded),
                                label: FittedBox(fit: BoxFit.scaleDown, child: Text(l10n.labCheckAndSave)),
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

typedef AnswerChangeLine = ({String key, String? before, String? after});
