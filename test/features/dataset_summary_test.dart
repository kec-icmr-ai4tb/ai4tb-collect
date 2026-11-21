import 'dart:convert';
import 'dart:io';

import 'package:ai4tb_collect/core/db/amend_repository.dart';
import 'package:ai4tb_collect/core/db/app_database.dart';
import 'package:ai4tb_collect/core/db/audit_repository.dart';
import 'package:ai4tb_collect/core/db/lab_repository.dart';
import 'package:ai4tb_collect/core/db/visit_repository.dart';
import 'package:ai4tb_collect/core/export/dataset_exporter.dart';
import 'package:ai4tb_collect/core/forms/form_definition.dart';
import 'package:ai4tb_collect/core/forms/form_providers.dart';
import 'package:ai4tb_collect/core/i18n/app_localizations_en.dart';
import 'package:ai4tb_collect/core/storage/media_dirs.dart';
import 'package:ai4tb_collect/features/dataset/dataset_columns.dart';
import 'package:ai4tb_collect/features/dataset/dataset_summary.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_db.dart';

final _visitForm = FormDefinition.parse(File(visitFormAsset).readAsStringSync());
final _labForm = FormDefinition.parse(File(labFormAsset).readAsStringSync());
final _l10n = AppLocalizationsEn();

const _stamp = AuditStamp(operatorId: 'DEV', deviceId: 'device-1', appVersion: '1', reason: EntryReasons.firstEntry, isAdmin: true);

void main() {
  late AppDatabase db;
  late Directory root;
  late VisitRepository visits;

  setUp(() {
    db = memoryDatabase();
    root = Directory.systemTemp.createTempSync('ai4tb_dataset');
    visits = VisitRepository(db);
  });

  tearDown(() async {
    await db.close();
    root.deleteSync(recursive: true);
  });

  DatasetExporter exporter() =>
      DatasetExporter(db: db, dirs: MediaDirs.under(root.path), visitForm: _visitForm, labForm: _labForm);

  Future<VisitRow> visit(Map<String, String> answers, {bool finish = true}) async {
    final v = await visits.createVisit(context: testAppContext, formId: 'visit', formVersion: _visitForm.version);
    final studyId = await visits.assignStudyId(v.id, cohort: answers['cohort']);
    for (final e in {'consent_written': 'yes', ...answers}.entries) {
      await visits.saveAnswer(visitId: v.id, key: e.key, value: e.value, formVersion: _visitForm.version);
    }
    await visits.saveIdentifier(visitId: v.id, studyId: studyId, key: 'hospital_reg_no', value: 'OPD-SECRET-77');
    if (finish) await visits.completeVisit(v.id, finishStep: 10);
    return (await visits.visit(v.id))!;
  }

  /// Three finished visits (A, B, C) and one unfinished; B has a final classification. Returns C.
  Future<VisitRow> sample() async {
    await visit({'cohort': 'A', 'age_years': '45', 'sex': 'male', 'consent_audio_storage': 'yes', 'fever': 'dont_know'});
    final b = await visit({'cohort': 'B', 'age_years': '17', 'sex': 'female', 'consent_audio_storage': 'no', 'fever': 'no'});
    final c = await visit({'cohort': 'A', 'age_years': '62', 'sex': 'female', 'consent_audio_storage': 'yes'});
    await visit({'cohort': 'D', 'age_years': '30', 'sex': 'male'}, finish: false);
    await LabRepository(db).saveClassification(
      studyId: b.studyId!,
      formId: 'labs',
      formVersion: _labForm.version,
      values: {'xray_read': 'not_read', 'final_classification': 'not_tb'},
      summaryKey: 'final_classification',
      stamp: _stamp,
    );
    return c;
  }

  test('the table has exactly the columns and values of manifest.csv, and no identifiers', () async {
    await sample();
    final table = await exporter().table(test: true);
    final manifest = [for (final e in exporter().dictionary()) if (e.file == ExportFiles.manifest) e.column];
    expect(table.columns, manifest);
    expect(ManifestColumns.all.where((c) => !table.columns.contains(c)), isEmpty);
    expect(table.rows, hasLength(3));
    expect(table.unfinished, 1);
    expect(jsonEncode(table.rows), isNot(contains('OPD-SECRET-77')));
    expect(table.rows.first['fever'], 'dont_know');
    expect(table.rows.first['cough_days'], AnswerCodes.notApplicable);
    expect(await exporter().table(test: false), isA<DatasetTable>().having((t) => t.rows, 'rows', isEmpty));
  });

  test('the summary counts groups, sex, age bands, classification and weeks, without excluded participants', () async {
    final c = await sample();
    await AmendRepository(db).exclude(
      c.studyId!,
      const AuditStamp(operatorId: 'DEV', deviceId: 'device-1', appVersion: '1', reason: ExcludeReasons.duplicate, isAdmin: true),
    );

    final table = await exporter().table(test: true);
    final s = DatasetSummary.of(table, visitForm: _visitForm, labForm: _labForm, now: DateTime.now());
    Map<String, int> counts(List<TallyItem> items) => {for (final i in items) i.key: i.count};

    expect(s.finished, 3);
    expect(s.excluded, 1);
    expect(s.inDataset, 2);
    expect(counts(s.cohort), {'A': 1, 'B': 1, 'C': 0, 'D': 0});
    expect(counts(s.sex), {'male': 1, 'female': 1, 'other': 0});
    expect(counts(s.age), {'0–17': 1, '18–29': 0, '30–44': 0, '45–59': 1, '60+': 0});
    expect(counts(s.classification), {'confirmed_ptb': 0, 'clinical_tb': 0, 'not_tb': 1, 'indeterminate': 0, 'pending': 1});
    expect(s.classified, 1);
    expect(s.noAudioConsent, 1);
    expect(s.coughUsable, 0);
    expect(s.weeks, hasLength(8));
    expect(s.weeks.last.count, 2);
    expect(s.weeks.map((w) => w.start.weekday).toSet(), {DateTime.monday});
  });

  test('cells keep No, Don\'t know, Not answered and not asked apart', () {
    final fever = DatasetColumn.question(_visitForm.questions['fever']!);
    expect(cellText(_l10n, 'en', fever, 'no').text, 'No');
    expect(cellText(_l10n, 'en', fever, 'dont_know').text, "Don't know");
    expect(cellText(_l10n, 'en', fever, AnswerCodes.notAnswered).tone, CellTone.notAnswered);
    expect(cellText(_l10n, 'en', fever, AnswerCodes.notApplicable).tone, CellTone.notAsked);
    final age = DatasetColumn.question(_visitForm.questions['age_years']!);
    expect(cellText(_l10n, 'en', age, '45').text, '45 years');
    expect(cellText(_l10n, 'ta', DatasetColumn.question(_visitForm.questions['sex']!), 'male').text, 'ஆண்');
  });

  test('sorting puts numbers in order and empty cells last in both directions', () {
    final age = DatasetColumn.question(_visitForm.questions['age_years']!);
    final values = ['9', null, '45', AnswerCodes.notAnswered, '100'];
    expect([...values]..sort((a, b) => compareCells(age, a, b)), ['9', '45', '100', null, AnswerCodes.notAnswered]);
    expect(
      [...values]..sort((a, b) => compareCells(age, a, b, ascending: false)),
      ['100', '45', '9', null, AnswerCodes.notAnswered],
    );
  });

  test('column groups follow the form steps and never show identifier questions', () {
    final groups = datasetGroups(_visitForm, _labForm);
    final keys = {for (final g in groups) for (final c in g.columns) c.key};
    for (final q in _visitForm.questions.values) {
      expect(keys.contains(q.key), q.store == AnswerStore.answers, reason: q.key);
    }
    expect(groups.first.id, 'main');
    expect(groups.map((g) => g.id), containsAllInOrder(['eligibility', 'symptoms', 'cough_recording', 'xray', 'labs', 'details']));
    expect(groups.map((g) => g.id), isNot(contains('registration')));
  });
}
