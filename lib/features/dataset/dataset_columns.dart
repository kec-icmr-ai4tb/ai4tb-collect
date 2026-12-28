import 'package:material_ui/material_ui.dart';

import '../../core/forms/form_definition.dart';
import '../../core/i18n/app_localizations.dart';
import '../../core/ui/app_icons.dart';
import '../records/record_parts.dart';
import '../visit/widgets/question_tile.dart';
import 'dataset_summary.dart';

enum ColumnKind { question, text, dateTime, number, coughStatus, quality, labStatus, excludedReason, tests }

/// One column of the dataset table: a form question, or a column the app adds (cough, X-ray, lab, visit details).
class DatasetColumn {
  DatasetColumn.question(Question this.question) : key = question.key, kind = ColumnKind.question, unit = null, codes = null;

  const DatasetColumn.app(this.key, this.kind, {this.unit, this.codes}) : question = null;

  final String key;
  final Question? question;
  final ColumnKind kind;
  final String? unit;

  /// [ColumnKind.tests]: the question whose choices name the codes in the cell.
  final Question? codes;

  String label(AppLocalizations l10n, String lang) => question?.label.of(lang) ?? _appLabel(l10n);

  bool get numeric => kind == ColumnKind.number || (question?.type.isNumeric ?? false);

  /// Width before the phone's text size is applied.
  double get width => switch (kind) {
    ColumnKind.number => 130,
    ColumnKind.dateTime => 170,
    ColumnKind.text => 140,
    _ when numeric => 130,
    _ when question?.type == QuestionType.text => 220,
    _ => 170,
  };

  String _appLabel(AppLocalizations l10n) => switch (key) {
    ManifestColumns.datasetId => l10n.colDatasetId,
    ManifestColumns.siteCode => l10n.colSite,
    ManifestColumns.started => l10n.colStarted,
    ManifestColumns.finished => l10n.colFinished,
    ManifestColumns.operator => l10n.colWorker,
    ManifestColumns.device => l10n.colPhone,
    ManifestColumns.formVersion => l10n.colFormVersion,
    ManifestColumns.appVersion => l10n.colAppVersion,
    ManifestColumns.amendments => l10n.colChanges,
    ManifestColumns.excludedReason => l10n.colExcludedReason,
    ManifestColumns.coughStatus => l10n.colCoughStatus,
    ManifestColumns.coughQuality => l10n.colCoughQuality,
    ManifestColumns.coughCount => l10n.colCoughCount,
    ManifestColumns.coughDuration => l10n.colCoughDuration,
    ManifestColumns.coughPeak => l10n.colCoughPeak,
    ManifestColumns.noise => l10n.colNoise,
    ManifestColumns.audioSource => l10n.colAudioSource,
    ManifestColumns.recordings => l10n.colRecordings,
    ManifestColumns.xrayFiles => l10n.colXrayFiles,
    ManifestColumns.labTests => l10n.colLabTests,
    ManifestColumns.testsAddedLater => l10n.colTestsAddedLater,
    ManifestColumns.testsWaiting => l10n.colTestsWaiting,
    ManifestColumns.labStatus => l10n.colLabStatus,
    _ => key,
  };
}

/// A set of columns shown together (the phone shows one group at a time).
class ColumnGroup {
  const ColumnGroup({required this.id, required this.icon, required this.columns, this.title, this.fixedTitle});

  final String id;
  final IconData icon;

  /// Title from a form step (EN/TA).
  final LocalizedText? title;

  /// Title from the translation files.
  final String Function(AppLocalizations l10n)? fixedTitle;
  final List<DatasetColumn> columns;

  String label(AppLocalizations l10n, String lang) => title?.of(lang) ?? fixedTitle!(l10n);
}

const _coughColumns = [
  DatasetColumn.app(ManifestColumns.coughStatus, ColumnKind.coughStatus),
  DatasetColumn.app(ManifestColumns.coughQuality, ColumnKind.quality),
  DatasetColumn.app(ManifestColumns.coughCount, ColumnKind.number),
  DatasetColumn.app(ManifestColumns.coughDuration, ColumnKind.number, unit: 's'),
  DatasetColumn.app(ManifestColumns.coughPeak, ColumnKind.number, unit: 'dBFS'),
  DatasetColumn.app(ManifestColumns.noise, ColumnKind.number, unit: 'dBFS'),
  DatasetColumn.app(ManifestColumns.audioSource, ColumnKind.text),
  DatasetColumn.app(ManifestColumns.recordings, ColumnKind.number),
];

const _xrayFiles = DatasetColumn.app(ManifestColumns.xrayFiles, ColumnKind.number);
const _labTests = DatasetColumn.app(ManifestColumns.labTests, ColumnKind.number);
const _labStatus = DatasetColumn.app(ManifestColumns.labStatus, ColumnKind.labStatus);

/// The column groups, built from both forms: a "Main" group first, then one group per visit step,
/// then lab results and visit details. Identifier questions are never in the table.
List<ColumnGroup> datasetGroups(FormDefinition visitForm, FormDefinition labForm) {
  DatasetColumn? byRole(FormDefinition form, String role) => switch (form.questionWithRole(role)) {
    final q? => DatasetColumn.question(q),
    null => null,
  };
  final followUp = [
    for (final s in labForm.steps)
      if (s.role != StepRoles.labTest)
        for (final q in s.questions) DatasetColumn.question(q),
  ];

  final groups = <ColumnGroup>[
    ColumnGroup(
      id: 'main',
      icon: AppIcons.named('records'),
      fixedTitle: (l10n) => l10n.datasetGroupMain,
      columns: [
        const DatasetColumn.app(ManifestColumns.datasetId, ColumnKind.text),
        ?byRole(visitForm, QuestionRoles.cohort),
        ?byRole(visitForm, QuestionRoles.sex),
        ?byRole(visitForm, QuestionRoles.age),
        _coughColumns.first,
        _xrayFiles,
        _labStatus,
        ?byRole(labForm, QuestionRoles.finalClassification),
      ],
    ),
  ];
  for (final step in visitForm.steps) {
    final columns = [
      for (final q in step.questions)
        if (q.store == AnswerStore.answers) DatasetColumn.question(q),
      if (step.kind == StepKind.cough) ..._coughColumns,
      if (step.kind == StepKind.xray) _xrayFiles,
    ];
    if (columns.isEmpty) continue;
    groups.add(ColumnGroup(id: step.key, icon: AppIcons.named(step.icon ?? ''), title: step.title, columns: columns));
  }
  groups.add(
    ColumnGroup(
      id: 'labs',
      icon: AppIcons.named('labs'),
      fixedTitle: (l10n) => l10n.datasetGroupLabs,
      columns: [
        _labTests,
        if (visitForm.questionWithRole(QuestionRoles.testsPlanned) case final tests?) ...[
          DatasetColumn.app(ManifestColumns.testsAddedLater, ColumnKind.tests, codes: tests),
          DatasetColumn.app(ManifestColumns.testsWaiting, ColumnKind.tests, codes: tests),
        ],
        _labStatus,
        ...followUp,
      ],
    ),
  );
  groups.add(
    ColumnGroup(
      id: 'details',
      icon: AppIcons.named('info'),
      fixedTitle: (l10n) => l10n.datasetGroupDetails,
      columns: const [
        DatasetColumn.app(ManifestColumns.siteCode, ColumnKind.text),
        DatasetColumn.app(ManifestColumns.started, ColumnKind.dateTime),
        DatasetColumn.app(ManifestColumns.finished, ColumnKind.dateTime),
        DatasetColumn.app(ManifestColumns.operator, ColumnKind.text),
        DatasetColumn.app(ManifestColumns.device, ColumnKind.text),
        DatasetColumn.app(ManifestColumns.formVersion, ColumnKind.text),
        DatasetColumn.app(ManifestColumns.appVersion, ColumnKind.text),
        DatasetColumn.app(ManifestColumns.amendments, ColumnKind.number),
        DatasetColumn.app(ManifestColumns.excludedReason, ColumnKind.excludedReason),
      ],
    ),
  );
  return groups;
}

/// How a cell looks: normal text, an empty/"not asked" dash, or "Not answered".
enum CellTone { normal, notAsked, notAnswered }

class CellText {
  const CellText(this.text, {this.tone = CellTone.normal, this.icon});

  final String text;
  final CellTone tone;
  final IconData? icon;
}

CellText cellText(AppLocalizations l10n, String lang, DatasetColumn column, String? value) {
  if (value == null || value.isEmpty || value == AnswerCodes.notApplicable) {
    return const CellText('—', tone: CellTone.notAsked);
  }
  if (value == AnswerCodes.notAnswered) return CellText(l10n.notAnsweredValue, tone: CellTone.notAnswered);
  if (value == AnswerCodes.notAsked) return CellText(l10n.notAskedValue, tone: CellTone.notAsked);
  final q = column.question ?? column.codes;
  if (q != null && (q.type == QuestionType.multiChoice || column.kind == ColumnKind.tests)) {
    return CellText([
      for (final code in splitCodes(value))
        if (q.choice(code) case final c?) choiceLabel(l10n, c, lang) else code,
    ].join(', '));
  }
  if (q != null) {
    if (q.type.isChoice) {
      final choice = q.choices.where((c) => c.value == value).firstOrNull;
      final icon = switch (value) {
        AnswerCodes.yes || AnswerCodes.no || AnswerCodes.dontKnow when choice?.label == null => AppIcons.named(value),
        _ => null,
      };
      return CellText(choice == null ? value : choiceLabel(l10n, choice, lang), icon: icon);
    }
    if (q.type == QuestionType.date) return CellText(displayDate(value));
    final unit = q.unit?.of(lang);
    return CellText(unit == null ? value : '$value $unit');
  }
  return CellText(switch (column.kind) {
    ColumnKind.dateTime => DateTime.tryParse(value) == null ? value : formatTime(DateTime.parse(value)),
    ColumnKind.number => column.unit == null ? value : '$value ${column.unit}',
    ColumnKind.coughStatus => switch (value) {
      'accepted' => l10n.valueCoughGood,
      'accepted_flagged' => l10n.valueCoughFlagged,
      _ => l10n.valueCoughNone,
    },
    ColumnKind.quality => switch (value) {
      'good' => l10n.qualityGood,
      'check' => l10n.qualityCheck,
      'retry' => l10n.qualityRetry,
      _ => value,
    },
    ColumnKind.labStatus => value == TallyKeys.pending ? l10n.valueLabPending : l10n.valueLabClassified,
    ColumnKind.excludedReason => changeReasonText(l10n, value),
    _ => value,
  });
}

/// Sorts by the stored value: numbers as numbers; empty, "not asked" and "not answered" cells always last.
int compareCells(DatasetColumn column, String? a, String? b, {bool ascending = true}) {
  bool blank(String? v) => v == null || v.isEmpty || AnswerCodes.reserved.contains(v);
  if (blank(a) || blank(b)) return blank(a) == blank(b) ? 0 : (blank(a) ? 1 : -1);
  final sign = ascending ? 1 : -1;
  if (column.numeric) {
    final x = num.tryParse(a!);
    final y = num.tryParse(b!);
    if (x != null && y != null) return sign * x.compareTo(y);
  }
  return sign * a!.compareTo(b!);
}
