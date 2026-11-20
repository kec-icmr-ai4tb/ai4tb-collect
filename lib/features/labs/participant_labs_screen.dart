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
import '../../core/theme/app_theme.dart';
import '../../core/ui/app_icons.dart';
import '../../core/ui/app_scaffold.dart';
import '../../core/ui/message_banner.dart';
import '../records/history_tile.dart';
import '../records/record_parts.dart';
import '../records/records_providers.dart';
import '../visit/widgets/review_view.dart';
import '../visit/widgets/visit_parts.dart';
import 'labs_providers.dart';

/// One participant's lab tests and final classification, with their change history.
class ParticipantLabsScreen extends ConsumerWidget {
  const ParticipantLabsScreen({super.key, required this.studyId});

  final String studyId;

  List<(String, String)> _reasons(AppLocalizations l10n, List<String> codes) => [
    for (final c in codes) (c, changeReasonText(l10n, c)),
  ];

  Future<void> _open(BuildContext context, WidgetRef ref, String path, {bool askReason = false}) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    var target = path;
    if (askReason) {
      final reason = await pickReason(context, title: l10n.labAmendReasonTitle, reasons: _reasons(l10n, AmendReasons.forLabs));
      if (reason == null || !context.mounted) return;
      target = '$path?reason=$reason';
    }
    messenger.hideCurrentSnackBar();
    final saved = await context.push<bool>(target);
    if (saved == true) messenger.showSnackBar(SnackBar(content: Text(l10n.labSaved)));
  }

  Future<void> _setAside(BuildContext context, WidgetRef ref, LabResultRow row) async {
    final l10n = AppLocalizations.of(context);
    final reason = await pickReason(
      context,
      title: l10n.labSetAsideReasonTitle,
      reasons: _reasons(l10n, LabSetAsideReasons.all),
    );
    if (reason == null || !context.mounted) return;
    final ok = await confirmDanger(
      context,
      title: l10n.labSetAsideTitle('${row.testNumber}'),
      body: l10n.labSetAsideBody,
      action: l10n.xraySetAside,
    );
    if (!ok) return;
    final stamp = AuditStamp.of(await ref.read(appContextProvider.future), reason);
    await ref.read(labRepositoryProvider).setAsideTest(row.id, stamp);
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

    if (followUps == null || tests == null || !classification.hasValue || visitForm == null || labForm == null) {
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
    final testStep = labForm.stepWithRole(StepRoles.labTest);
    final finalSteps = [
      for (var i = 0; i < labForm.steps.length; i++)
        if (labForm.steps[i].role != StepRoles.labTest) i,
    ];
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
              if (row == null)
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
          Text(l10n.labClassificationTitle, style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          if (row == null) ...[
            InfoBox(
              color: const Color(0xFFFFF4E0),
              border: AppColors.warning,
              children: [Text('⚠ ${l10n.labNoClassification}', style: theme.textTheme.bodyMedium)],
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: () => _open(context, ref, '/labs/$studyId/final'),
              icon: const Icon(Icons.fact_check_outlined),
              label: Text(l10n.labEnterClassification),
            ),
          ] else
            _AnswersCard(
              title: classificationText(l10n, lang, labForm, row) ?? l10n.labClassificationTitle,
              form: labForm,
              steps: finalSteps,
              values: decodeAnswers(row.answers),
              footer: l10n.labEnteredBy(formatTime(row.updatedAt), row.updatedBy),
              actions: [
                TextButton.icon(
                  onPressed: () => _open(context, ref, '/labs/$studyId/final', askReason: true),
                  icon: const Icon(Icons.edit),
                  label: Text(l10n.amend),
                ),
              ],
            ),
          const SizedBox(height: 24),
          Text(l10n.labTestsTitle, style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          if (tests.isEmpty) Text(l10n.labTestsEmpty, style: theme.textTheme.bodyMedium),
          if (testStep != null)
            for (final t in tests)
              _AnswersCard(
                key: ValueKey(t.id),
                title: labTestName(l10n, lang, labForm, t),
                icon: labTestIcon(labForm, t),
                form: labForm,
                steps: [testStep],
                values: decodeAnswers(t.answers),
                setAside: t.status == LabStatus.rejected ? changeReasonText(l10n, t.statusReason) : null,
                footer: l10n.labEnteredBy(formatTime(t.createdAt), t.createdBy),
                actions: [
                  if (t.status == LabStatus.kept) ...[
                    TextButton.icon(
                      onPressed: () => _setAside(context, ref, t),
                      icon: const Icon(Icons.block),
                      label: Text(l10n.xraySetAside),
                      style: TextButton.styleFrom(foregroundColor: AppColors.bad),
                    ),
                    TextButton.icon(
                      onPressed: () => _open(context, ref, '/labs/$studyId/test/${t.id}', askReason: true),
                      icon: const Icon(Icons.edit),
                      label: Text(l10n.amend),
                    ),
                  ],
                ],
              ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => _open(context, ref, '/labs/$studyId/test/new'),
            icon: const Icon(Icons.add),
            label: Text(l10n.labAddTest),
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

/// Saved answers of one or more lab form steps, read-only.
class _AnswersCard extends StatelessWidget {
  const _AnswersCard({
    super.key,
    required this.title,
    required this.form,
    required this.steps,
    required this.values,
    required this.footer,
    required this.actions,
    this.setAside,
    this.icon,
  });

  final String title;
  final IconData? icon;
  final FormDefinition form;
  final List<int> steps;
  final Map<String, String?> values;
  final String footer;
  final List<Widget> actions;

  /// The reason, when this entry was set aside.
  final String? setAside;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final visible = FormLogic(form).visibility(values);
    final aside = setAside != null;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        side: BorderSide(color: aside ? AppColors.lineStrong : AppColors.line),
        borderRadius: BorderRadius.circular(AppRadii.card),
      ),
      color: aside ? AppColors.ground : null,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (icon != null) ...[
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(color: AppColors.labsSoft, borderRadius: BorderRadius.circular(10)),
                    child: Icon(icon, color: AppColors.labs, size: 22),
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: Text(title, style: theme.textTheme.titleMedium?.copyWith(decoration: aside ? TextDecoration.lineThrough : null)),
                ),
              ],
            ),
            if (aside)
              Text(
                '⊘ ${l10n.xraySetAsideLabel(setAside!)}',
                style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.bad, fontWeight: FontWeight.w700),
              ),
            for (final i in steps) ...[
              if (steps.length > 1)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(form.steps[i].title.of(lang), style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
                ),
              for (final q in form.steps[i].questions)
                if (visible[q.key] == true)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(q.label.of(lang), style: theme.textTheme.bodySmall),
                        if (resultKeys.contains(q.key) && isAnswered(values[q.key]))
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: ResultChip(value: values[q.key]!, label: displayAnswer(l10n, lang, q, values[q.key]) ?? '–'),
                          )
                        else
                          Text(
                            displayAnswer(l10n, lang, q, values[q.key]) ?? '–',
                            style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                          ),
                      ],
                    ),
                  ),
            ],
            const SizedBox(height: 6),
            Text(footer, style: theme.textTheme.bodySmall),
            if (actions.isNotEmpty) Wrap(alignment: WrapAlignment.end, children: actions),
          ],
        ),
      ),
    );
  }
}

/// Lab answers shown as coloured result chips.
const resultKeys = {'lab_result', 'lab_culture_result', 'lab_rif_resistance', 'lab_smear_grade', 'xray_read'};

/// The icon of the lab test's type (cartridge test, microscope, culture tube), from the lab form.
IconData? labTestIcon(FormDefinition form, LabResultRow test) {
  final type = decodeAnswers(test.answers)['lab_test_type'];
  final choice = form.questions['lab_test_type']?.choices.where((c) => c.value == type).firstOrNull;
  return choice?.icon == null ? null : AppIcons.named(choice!.icon!);
}

/// A lab result as a chip: colour, icon and words together (never colour alone).
class ResultChip extends StatelessWidget {
  const ResultChip({super.key, required this.value, required this.label});

  final String value;
  final String label;

  static const _found = {'mtb_detected', 'positive_mtb', 'positive_ntm', 'detected', 'scanty', '1plus', '2plus', '3plus', 'abnormal_tb'};
  static const _notFound = {'mtb_not_detected', 'negative', 'not_detected', 'no_mtb', 'normal'};

  @override
  Widget build(BuildContext context) {
    final (fg, bg, icon) = _found.contains(value)
        ? (AppColors.bad, AppColors.badSoft, Icons.add_circle_rounded)
        : _notFound.contains(value)
        ? (AppColors.good, AppColors.goodSoft, Icons.remove_circle_rounded)
        : (AppColors.warning, AppColors.warningSoft, Icons.hourglass_top_rounded);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppRadii.chip), border: Border.all(color: fg)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 20, color: fg),
          const SizedBox(width: 6),
          Flexible(child: Text(label, style: Theme.of(context).textTheme.labelLarge?.copyWith(color: fg))),
        ],
      ),
    );
  }
}
