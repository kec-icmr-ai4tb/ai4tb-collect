import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/context/app_context.dart';
import '../../core/db/app_database.dart';
import '../../core/db/audit_repository.dart';
import '../../core/db/db_providers.dart';
import '../../core/db/lab_repository.dart';
import '../../core/forms/form_definition.dart';
import '../../core/forms/form_logic.dart';
import '../../core/forms/form_providers.dart';
import '../../core/i18n/app_localizations.dart';
import '../../core/labs/lab_cards.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui/app_icons.dart';
import '../../core/ui/app_scaffold.dart';
import '../../core/ui/message_banner.dart';
import '../records/history_tile.dart';
import '../records/record_parts.dart';
import '../records/records_providers.dart';
import '../scan/paddle_report_reader.dart';
import '../visit/widgets/question_tile.dart';
import '../visit/widgets/review_view.dart';
import '../visit/widgets/visit_parts.dart';
import 'lab_widgets.dart';
import 'labs_providers.dart';

/// One participant's tests, one card each (Waiting for report / Entered / Not done), the final
/// diagnosis with its warnings, and the change history.
class ParticipantLabsScreen extends ConsumerWidget {
  const ParticipantLabsScreen({super.key, required this.studyId});

  final String studyId;

  List<(String, String)> _reasons(AppLocalizations l10n, List<String> codes) => [
    for (final c in codes) (c, changeReasonText(l10n, c)),
  ];

  Future<void> _open(BuildContext context, String path, {bool askReason = false}) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    var target = path;
    if (askReason) {
      final reason = await pickReason(context, title: l10n.labAmendReasonTitle, reasons: _reasons(l10n, AmendReasons.forLabs));
      if (reason == null || !context.mounted) return;
      target = '$path${path.contains('?') ? '&' : '?'}reason=$reason';
    }
    messenger.hideCurrentSnackBar();
    final saved = await context.push<bool>(target);
    if (saved == true) messenger.showSnackBar(SnackBar(content: Text(l10n.labSaved)));
  }

  Future<String?> _setAsideReason(BuildContext context, String title) async {
    final l10n = AppLocalizations.of(context);
    final reason = await pickReason(context, title: l10n.labSetAsideReasonTitle, reasons: _reasons(l10n, LabSetAsideReasons.all));
    if (reason == null || !context.mounted) return null;
    final ok = await confirmDanger(context, title: title, body: l10n.labSetAsideBody, action: l10n.xraySetAside);
    return ok ? reason : null;
  }

  Future<void> _setAside(BuildContext context, WidgetRef ref, LabResultRow row) async {
    final reason = await _setAsideReason(context, AppLocalizations.of(context).labSetAsideTitle('${row.testNumber}'));
    if (reason == null) return;
    final stamp = AuditStamp.of(await ref.read(appContextProvider.future), reason);
    await ref.read(labRepositoryProvider).setAsideTest(row.id, stamp);
  }

  Future<void> _setAsideAdded(BuildContext context, WidgetRef ref, AddedTestRow row, String name) async {
    final reason = await _setAsideReason(context, AppLocalizations.of(context).labRemoveAddedTitle(name));
    if (reason == null) return;
    final stamp = AuditStamp.of(await ref.read(appContextProvider.future), reason);
    await ref.read(labRepositoryProvider).setAsideAddedTest(row.id, stamp);
  }

  Future<void> _addTest(BuildContext context, WidgetRef ref, LabCards cards, List<Choice> choices) async {
    final l10n = AppLocalizations.of(context);
    final picked = await showDialog<Choice>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.labAddTestTitle),
        content: SizedBox(
          width: 420,
          child: SingleChildScrollView(
            child: PictureChoices(choices: choices, isChosen: (_) => false, onTap: (c) => Navigator.pop(context, c)),
          ),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel))],
      ),
    );
    if (picked == null || !context.mounted) return;
    final form = await ref.read(visitFormProvider.future);
    final stamp = AuditStamp.of(await ref.read(appContextProvider.future), null);
    await ref.read(labRepositoryProvider).addTestLater(studyId: studyId, testCode: picked.value, formVersion: form.version, stamp: stamp);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final followUps = ref.watch(followUpsProvider).value;
    final participant = ref.watch(participantProvider(studyId)).value;
    final tests = ref.watch(labTestsProvider(studyId)).value;
    final classification = ref.watch(classificationProvider(studyId));
    final visitForm = ref.watch(visitFormProvider).value;
    final labForm = ref.watch(labFormProvider).value;
    final cards = ref.watch(labCardsProvider).value;
    final scannable = ref.watch(scannableTestsProvider).value ?? const {};

    if (followUps == null || tests == null || !classification.hasValue || visitForm == null || labForm == null || cards == null) {
      return AppScaffold(title: Text(studyId), body: const Center(child: CircularProgressIndicator()));
    }
    final item = followUps.where((f) => f.participant.studyId == studyId).firstOrNull;
    if (item == null) {
      return AppScaffold(
        title: Text(studyId),
        body: Padding(
          padding: const EdgeInsets.all(AppSizes.gutter),
          child: MessageBanner(icon: Icons.info_outline, text: l10n.labNeedsFinishedVisit),
        ),
      );
    }

    final visit = item.visit;
    final history = ref.watch(historyProvider((visitId: visit.id, studyId: studyId))).value;
    final labHistory = history?.where((a) => AuditActions.labActions.contains(a.action)).toList();
    final row = classification.value;
    final classified = row == null ? const <String, String?>{} : decodeAnswers(row.answers);
    final overview = cards.build(planned: item.planned, added: item.added, tests: tests, classification: classified);
    final finalKey = labForm.questionWithRole(QuestionRoles.finalClassification)?.key;
    final hasFinal = hasFinalAnswer(row, finalKey);
    final finalStep = labForm.steps.where((s) => s.questions.any((q) => q.key == finalKey)).firstOrNull;
    final setAside = <String, List<LabResultRow>>{};
    for (final t in tests) {
      if (t.status != LabStatus.rejected) continue;
      final code = cards.cardCodeOf(decodeAnswers(t.answers));
      if (code != null) (setAside[code] ??= []).add(t);
    }
    final addable = cards.addableTests(overview.cards.map((c) => c.testCode));
    final excluded = participant?.excluded ?? false;

    return AppScaffold(
      title: Text(studyId),
      body: ListView(
        padding: const EdgeInsets.all(AppSizes.gutter),
        children: [
          StudyIdCard(studyId: studyId, showHint: false),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              if (overview.waiting.isNotEmpty) RecordBadge.reportsWaiting(l10n, overview.waiting.length),
              if (!hasFinal)
                RecordBadge.labPending(l10n)
              else
                RecordBadge.classified(classificationText(l10n, lang, labForm, row) ?? '–'),
              if (excluded) RecordBadge.excluded(l10n),
              if (item.participant.isTest) RecordBadge.test(l10n),
            ],
          ),
          const SizedBox(height: 8),
          if (visit.completedAt case final at?) Text(l10n.finishedAt(formatTime(at)), style: theme.textTheme.bodySmall),
          TextButton.icon(
            onPressed: () => context.push('/records/${visit.id}'),
            icon: const Icon(Icons.folder_open),
            label: Text(l10n.labOpenRecord),
            style: TextButton.styleFrom(alignment: Alignment.centerLeft, padding: EdgeInsets.zero),
          ),
          const SizedBox(height: 12),
          Text(l10n.labTestsTitle, style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          if (overview.cards.isEmpty) Text(l10n.labNoTestsChosen, style: theme.textTheme.bodyMedium),
          for (final card in overview.cards)
            _TestCard(
              key: ValueKey('card_${card.testCode}'),
              card: card,
              labForm: labForm,
              cards: cards,
              setAside: setAside[card.testCode] ?? const [],
              onEnter: () => _open(
                context,
                card.isXray
                    ? '/labs/$studyId/xray'
                    : (card.latest == null
                          ? '/labs/$studyId/test/new?type=${card.testCode}'
                          : '/labs/$studyId/test/${card.latest!.id}?reason=${AmendReasons.newInformation}'),
              ),
              onScan: card.latest == null && scannable.contains(card.testCode)
                  ? () => _open(context, '/labs/$studyId/test/new?type=${card.testCode}&scan=1')
                  : null,
              onAnother: () => _open(context, '/labs/$studyId/test/new?type=${card.testCode}'),
              onChange: (entry) =>
                  _open(context, entry == null ? '/labs/$studyId/xray' : '/labs/$studyId/test/${entry.id}', askReason: true),
              onSetAside: (entry) => _setAside(context, ref, entry),
              onRemoveAdded: card.added == null || card.planned || card.entries.isNotEmpty
                  ? null
                  : () => _setAsideAdded(context, ref, card.added!, labCardName(l10n, lang, card)),
            ),
          if (addable.isNotEmpty)
            OutlinedButton.icon(
              key: const ValueKey('lab_add_unplanned'),
              onPressed: () => _addTest(context, ref, cards, addable),
              icon: const Icon(Icons.add),
              label: Text(l10n.labAddUnplanned),
            ),
          const SizedBox(height: 24),
          Text(l10n.labClassificationTitle, style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          for (final w in overview.warnings) LabWarningBox(text: labWarningText(l10n, lang, w)),
          if (!hasFinal) ...[
            InfoBox(
              color: const Color(0xFFFFF4E0),
              border: AppColors.warning,
              children: [Text('⚠ ${l10n.labNoClassification}', style: theme.textTheme.bodyMedium)],
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              key: const ValueKey('lab_enter_final'),
              onPressed: () => _open(context, '/labs/$studyId/final'),
              icon: const Icon(Icons.fact_check_outlined),
              label: Text(l10n.labEnterClassification),
            ),
          ] else if (finalStep != null)
            _AnswersBox(
              form: labForm,
              questions: finalStep.questions,
              values: classified,
              footer: l10n.labEnteredBy(formatTime(row!.updatedAt), row.updatedBy),
              actions: [
                TextButton.icon(
                  onPressed: () => _open(context, '/labs/$studyId/final', askReason: true),
                  icon: const Icon(Icons.edit),
                  label: Text(l10n.amend),
                ),
              ],
            ),
          const SizedBox(height: 24),
          Text(l10n.historyTitle, style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          if (labHistory == null)
            const Center(child: CircularProgressIndicator())
          else if (labHistory.isEmpty)
            Text(l10n.labHistoryEmpty, style: theme.textTheme.bodyMedium)
          else
            for (final a in labHistory) HistoryTile(key: ValueKey(a.id), entry: a, visitForm: visitForm, labForm: labForm),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _TestCard extends StatelessWidget {
  const _TestCard({
    super.key,
    required this.card,
    required this.labForm,
    required this.cards,
    required this.setAside,
    required this.onEnter,
    required this.onScan,
    required this.onAnother,
    required this.onChange,
    required this.onSetAside,
    required this.onRemoveAdded,
  });

  final LabCard card;
  final FormDefinition labForm;
  final LabCards cards;
  final List<LabResultRow> setAside;
  final VoidCallback onEnter;

  /// Null when this report cannot be scanned (the X-ray reading, or an older phone).
  final VoidCallback? onScan;
  final VoidCallback onAnother;

  /// Change a lab entry, or (null) the X-ray reading.
  final ValueChanged<LabResultRow?> onChange;
  final ValueChanged<LabResultRow> onSetAside;
  final VoidCallback? onRemoveAdded;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final offered = !(card.choice?.isRetired ?? false);
    final waiting = card.status == LabCardStatus.waiting;
    final largeText = MediaQuery.textScalerOf(context).scale(10) > 13;
    final typeKey = labForm.questionWithRole(QuestionRoles.labTestType)?.key;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        side: BorderSide(color: waiting ? AppColors.warning : AppColors.line, width: waiting ? 2 : 1),
        borderRadius: BorderRadius.circular(AppRadii.card),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(color: AppColors.labsSoft, borderRadius: BorderRadius.circular(10)),
                  child: Icon(labCardIcon(card), color: AppColors.labs, size: 24),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(labCardName(l10n, lang, card), style: theme.textTheme.titleMedium),
                      if (card.added != null && !card.planned) Text(l10n.labAddedLater, style: theme.textTheme.bodySmall),
                      if (largeText) CardStatusChip(status: card.status),
                    ],
                  ),
                ),
                if (!largeText) CardStatusChip(status: card.status),
              ],
            ),
            if (card.xrayValues case final values? when !waiting)
              _AnswersBox(
                form: labForm,
                questions: cards.xrayStep!.questions,
                values: values,
                actions: [
                  TextButton.icon(onPressed: () => onChange(null), icon: const Icon(Icons.edit), label: Text(l10n.amend)),
                ],
              ),
            for (final entry in card.entries)
              _AnswersBox(
                key: ValueKey(entry.id),
                form: labForm,
                questions: [
                  for (final q in labForm.steps[labForm.stepWithRole(StepRoles.labTest)!].questions)
                    if (q.key != typeKey || (labForm.questions[typeKey]?.choice(decodeAnswers(entry.answers)[typeKey])?.isRetired ?? false)) q,
                ],
                values: decodeAnswers(entry.answers),
                title: card.entries.length > 1 ? l10n.labResultNumber('${entry.testNumber}') : null,
                footer: l10n.labEnteredBy(formatTime(entry.updatedAt), entry.createdBy),
                actions: [
                  TextButton.icon(
                    onPressed: () => onSetAside(entry),
                    icon: const Icon(Icons.block),
                    label: Text(l10n.xraySetAside),
                    style: TextButton.styleFrom(foregroundColor: AppColors.bad),
                  ),
                  TextButton.icon(onPressed: () => onChange(entry), icon: const Icon(Icons.edit), label: Text(l10n.amend)),
                ],
              ),
            for (final t in setAside)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  '⊘ ${labTestName(l10n, lang, labForm, t)} · ${l10n.xraySetAsideLabel(changeReasonText(l10n, t.statusReason))}',
                  style: theme.textTheme.bodySmall?.copyWith(decoration: TextDecoration.lineThrough),
                ),
              ),
            const SizedBox(height: 8),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: 8,
              runSpacing: 4,
              children: [
                if (onRemoveAdded != null)
                  TextButton(
                    onPressed: onRemoveAdded,
                    style: TextButton.styleFrom(foregroundColor: AppColors.bad),
                    child: Text(l10n.labRemoveAdded),
                  ),
                if (waiting && offered && onScan != null)
                  OutlinedButton.icon(
                    key: ValueKey('scan_${card.testCode}'),
                    onPressed: onScan,
                    icon: const Icon(Icons.document_scanner_rounded),
                    label: Text(l10n.labScanReport),
                  ),
                if (waiting && offered)
                  FilledButton.icon(
                    key: ValueKey('enter_${card.testCode}'),
                    onPressed: onEnter,
                    icon: Icon(AppIcons.named('report_waiting')),
                    label: Text(l10n.labEnterReport),
                  ),
                if (!waiting && offered && !card.isXray)
                  OutlinedButton.icon(
                    key: ValueKey('another_${card.testCode}'),
                    onPressed: onAnother,
                    icon: const Icon(Icons.add),
                    label: Text(l10n.labAddAnother),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Saved answers, read-only: results as coloured chips, old answers still shown.
class _AnswersBox extends StatelessWidget {
  const _AnswersBox({
    super.key,
    required this.form,
    required this.questions,
    required this.values,
    this.actions = const [],
    this.footer,
    this.title,
  });

  final FormDefinition form;
  final List<Question> questions;
  final Map<String, String?> values;
  final List<Widget> actions;
  final String? footer;
  final String? title;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final visible = FormLogic(form).visibility(values, historical: true);
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.fromLTRB(12, 8, 4, 4),
      decoration: BoxDecoration(color: AppColors.ground, borderRadius: BorderRadius.circular(AppRadii.field)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null) Text(title!, style: theme.textTheme.titleSmall),
          for (final q in questions)
            if (visible[q.key] == true && values[q.key] != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(q.label.of(lang), style: theme.textTheme.bodySmall),
                    if (resultKeys.contains(q.key) && isAnswered(values[q.key]))
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: ResultChip(
                          value: values[q.key]!,
                          label: displayAnswer(l10n, lang, q, values[q.key], values) ?? '–',
                        ),
                      )
                    else
                      Text(
                        displayAnswer(l10n, lang, q, values[q.key], values) ?? '–',
                        style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                      ),
                  ],
                ),
              ),
          if (footer != null) ...[const SizedBox(height: 6), Text(footer!, style: theme.textTheme.bodySmall)],
          if (actions.isNotEmpty) Wrap(alignment: WrapAlignment.end, children: actions),
        ],
      ),
    );
  }
}
