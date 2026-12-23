import 'dart:io';

import 'package:ai4tb_collect/core/context/app_context.dart';
import 'package:ai4tb_collect/core/db/amend_repository.dart';
import 'package:ai4tb_collect/core/db/app_database.dart';
import 'package:ai4tb_collect/core/db/audit_repository.dart';
import 'package:ai4tb_collect/core/db/lab_repository.dart';
import 'package:ai4tb_collect/core/db/participant_deleter.dart';
import 'package:ai4tb_collect/core/db/records_repository.dart';
import 'package:ai4tb_collect/core/db/test_data_cleaner.dart';
import 'package:ai4tb_collect/core/db/visit_repository.dart';
import 'package:ai4tb_collect/core/storage/media_dirs.dart';
import 'package:drift/drift.dart' show OrderingTerm;
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_db.dart';

const _first = AuditStamp(operatorId: 'LAB1', deviceId: 'device-1', appVersion: '1', reason: EntryReasons.firstEntry);
const _update = AuditStamp(operatorId: 'LAB1', deviceId: 'device-1', appVersion: '1', reason: AmendReasons.newInformation);

const _realContext = AppContext(
  siteCode: 'HUB',
  deviceId: 'device-1',
  deviceModel: 'm',
  androidVersion: '16',
  appVersion: '1',
  operatorId: 'DEV',
  isTest: false,
);

void main() {
  late AppDatabase db;
  late VisitRepository visits;
  late LabRepository labs;

  setUp(() {
    db = memoryDatabase();
    visits = VisitRepository(db);
    labs = LabRepository(db);
  });

  tearDown(() => db.close());

  Future<VisitRow> finishedVisit({AppContext context = testAppContext}) async {
    final v = await visits.createVisit(context: context, formId: 'visit', formVersion: 'v');
    await visits.assignStudyId(v.id, cohort: 'B');
    await visits.completeVisit(v.id, finishStep: 10);
    return (await visits.visit(v.id))!;
  }

  Future<List<AuditRow>> log() => (db.select(db.auditLog)..orderBy([(t) => OrderingTerm.asc(t.at)])).get();

  Future<LabResultRow> addCbnaat(String studyId, {String result = 'pending'}) => labs.addTest(
    studyId: studyId,
    formId: 'labs',
    formVersion: '1.0.0-draft',
    values: {'lab_test_type': 'cbnaat', 'lab_result': result, 'lab_notes': null},
    summaryKey: 'lab_test_type',
    stamp: _first,
  );

  test('lab tests are numbered per participant and logged when added', () async {
    final v = await finishedVisit();
    final t1 = await addCbnaat(v.studyId!);
    final t2 = await addCbnaat(v.studyId!);
    expect([t1.testNumber, t2.testNumber], [1, 2]);
    expect(decodeAnswers(t1.answers), {'lab_test_type': 'cbnaat', 'lab_result': 'pending'});
    expect(t1.isTest, isTrue);
    expect(t1.createdBy, 'LAB1');

    final entries = await log();
    expect(entries.map((e) => (e.action, e.target, e.newValue, e.note, e.reason)), [
      (AuditActions.labAdded, 'lab_test_type', 'cbnaat', '1', EntryReasons.firstEntry),
      (AuditActions.labAdded, 'lab_test_type', 'cbnaat', '2', EntryReasons.firstEntry),
    ]);
    expect(entries.first.studyId, v.studyId);
  });

  test('changing a lab test logs each changed answer, old and new; setting it aside keeps the row', () async {
    final v = await finishedVisit();
    final t = await addCbnaat(v.studyId!);
    await labs.updateTest(
      id: t.id,
      formVersion: '1.0.1-draft',
      values: {'lab_test_type': 'cbnaat', 'lab_result': 'mtb_detected', 'lab_rif_resistance': 'not_detected'},
      stamp: _update,
    );
    final changed = (await labs.test(t.id))!;
    expect(decodeAnswers(changed.answers)['lab_result'], 'mtb_detected');
    expect(changed.formVersion, '1.0.1-draft');

    final amended = (await log()).where((e) => e.action == AuditActions.labAmended).toList();
    expect(
      amended.map((e) => (e.target, e.oldValue, e.newValue, e.note)),
      unorderedEquals([('lab_result', 'pending', 'mtb_detected', '1'), ('lab_rif_resistance', null, 'not_detected', '1')]),
    );
    expect(amended.every((e) => e.reason == AmendReasons.newInformation), isTrue);

    const aside = AuditStamp(operatorId: 'LAB1', deviceId: 'd', appVersion: '1', reason: LabSetAsideReasons.wrongParticipant);
    await labs.setAsideTest(t.id, aside);
    final row = (await labs.test(t.id))!;
    expect(row.status, LabStatus.rejected);
    expect(row.statusReason, LabSetAsideReasons.wrongParticipant);
    expect((await log()).last.action, AuditActions.labSetAside);
    await expectLater(
      labs.updateTest(id: t.id, formVersion: 'v', values: const {}, stamp: _update),
      throwsA(isA<NotAmendable>()),
    );
  });

  test('lab results can only be added after the visit is finished', () async {
    final v = await visits.createVisit(context: testAppContext, formId: 'visit', formVersion: 'v');
    final studyId = await visits.assignStudyId(v.id);
    await expectLater(addCbnaat(studyId), throwsA(isA<NotAmendable>()));
    expect(await db.select(db.labResults).get(), isEmpty);
    expect(await log(), isEmpty);
  });

  test('the final classification ends "pending"; changing it later is logged', () async {
    final a = await finishedVisit();
    final b = await finishedVisit();
    expect(await labs.watchPendingCount().first, 2);

    await labs.saveClassification(
      studyId: a.studyId!,
      formId: 'labs',
      formVersion: 'v',
      values: {'xray_read': 'abnormal_tb', 'final_classification': 'confirmed_ptb'},
      summaryKey: 'final_classification',
      stamp: _first,
    );
    expect(await labs.watchPendingCount().first, 1);
    final summaries = await labs.followUps();
    expect(summaries.singleWhere((f) => f.participant.studyId == a.studyId).classified, isTrue);
    expect(summaries.singleWhere((f) => f.participant.studyId == b.studyId).classified, isFalse);

    await labs.saveClassification(
      studyId: a.studyId!,
      formId: 'labs',
      formVersion: 'v',
      values: {'xray_read': 'abnormal_tb', 'final_classification': 'clinical_tb'},
      summaryKey: 'final_classification',
      stamp: _update,
    );
    final entries = await log();
    expect(entries.map((e) => (e.action, e.target, e.oldValue, e.newValue)), [
      (AuditActions.classificationAdded, 'final_classification', null, 'confirmed_ptb'),
      (AuditActions.classificationAmended, 'final_classification', 'confirmed_ptb', 'clinical_tb'),
    ]);

    await AmendRepository(db).exclude(
      b.studyId!,
      const AuditStamp(operatorId: 'DEV', deviceId: 'd', appVersion: '1', reason: 'duplicate', isAdmin: true),
    );
    expect(await labs.watchPendingCount().first, 0, reason: 'excluded participants are not waiting for results');

    final records = await RecordsRepository(db).all();
    expect(records.singleWhere((r) => r.visit.id == a.id).classified, isTrue);
    expect(records.singleWhere((r) => r.visit.id == a.id).labPending, isFalse);
  });

  group('Stage 7: X-ray reading, final diagnosis and tests added later', () {
    Future<void> classify(String studyId, Map<String, String?> values, String summaryKey, AuditStamp stamp) =>
        labs.saveClassification(
          studyId: studyId,
          formId: 'labs',
          formVersion: '1.2.0-draft',
          values: values,
          summaryKey: summaryKey,
          stamp: stamp,
        );

    test('the X-ray reading and the final diagnosis are saved separately into one row', () async {
      final v = await finishedVisit();
      const finalKey = 'final_classification';

      await classify(v.studyId!, {'xray_read': 'abnormal_tb', 'xray_read_date': '2026-12-01'}, 'xray_read', _first);
      expect(hasFinalAnswer(await labs.classification(v.studyId!), finalKey), isFalse);
      expect(await labs.watchPendingCount(finalKey: finalKey).first, 1, reason: 'an X-ray reading alone is not final');

      await classify(v.studyId!, {finalKey: 'not_tb'}, finalKey, _first);
      final row = await labs.classification(v.studyId!);
      expect(decodeAnswers(row!.answers), {
        'xray_read': 'abnormal_tb',
        'xray_read_date': '2026-12-01',
        finalKey: 'not_tb',
      });
      expect(hasFinalAnswer(row, finalKey), isTrue);
      expect(await labs.watchPendingCount(finalKey: finalKey).first, 0);

      await classify(v.studyId!, {finalKey: 'clinical_tb'}, finalKey, _update);
      expect(decodeAnswers((await labs.classification(v.studyId!))!.answers)['xray_read'], 'abnormal_tb');
      expect((await log()).map((e) => (e.action, e.target, e.oldValue, e.newValue)), [
        (AuditActions.classificationAdded, 'xray_read', null, 'abnormal_tb'),
        (AuditActions.classificationAdded, finalKey, null, 'not_tb'),
        (AuditActions.classificationAmended, finalKey, 'not_tb', 'clinical_tb'),
      ]);
    });

    test('a test added later is logged; one added by mistake is set aside, not deleted', () async {
      final v = await finishedVisit();
      await visits.saveAnswer(visitId: v.id, key: 'tests_planned', value: 'cbnaat;chest_xray', formVersion: 'v');

      final culture = await labs.addTestLater(
        studyId: v.studyId!,
        testCode: 'culture',
        formVersion: '1.2.0-draft',
        stamp: _first,
      );
      final truenat = await labs.addTestLater(
        studyId: v.studyId!,
        testCode: 'truenat',
        formVersion: '1.2.0-draft',
        stamp: _first,
      );
      expect(culture.isTest, isTrue);
      expect(culture.addedBy, 'LAB1');

      await labs.setAsideAddedTest(
        truenat.id,
        const AuditStamp(operatorId: 'LAB1', deviceId: 'device-1', appVersion: '1', reason: 'added_by_mistake'),
      );
      expect((await labs.addedTests(v.studyId!)).map((a) => (a.testCode, a.status)), [
        ('culture', LabStatus.kept),
        ('truenat', LabStatus.rejected),
      ]);

      final summary = (await labs.followUps(plannedKey: 'tests_planned')).single;
      expect(summary.planned, 'cbnaat;chest_xray');
      expect(summary.added.map((a) => a.testCode), ['culture'], reason: 'set-aside tests are left out');

      expect((await log()).map((e) => (e.action, e.target, e.reason)), [
        (AuditActions.labTestAddedLater, 'culture', EntryReasons.firstEntry),
        (AuditActions.labTestAddedLater, 'truenat', EntryReasons.firstEntry),
        (AuditActions.labTestAddedSetAside, 'truenat', 'added_by_mistake'),
      ]);
    });

    test('a test can only be added after the visit is finished', () async {
      final v = await visits.createVisit(context: testAppContext, formId: 'visit', formVersion: 'v');
      await visits.assignStudyId(v.id, cohort: 'B');
      await expectLater(
        labs.addTestLater(studyId: (await visits.visit(v.id))!.studyId!, testCode: 'culture', formVersion: 'v', stamp: _first),
        throwsA(anything),
      );
      expect(await db.select(db.labTestsAdded).get(), isEmpty);
    });
  });

  test('deleting test data removes test lab entries, never real ones', () async {
    final test = await finishedVisit();
    final real = await finishedVisit(context: _realContext);
    for (final v in [test, real]) {
      await addCbnaat(v.studyId!);
      await labs.saveClassification(
        studyId: v.studyId!,
        formId: 'labs',
        formVersion: 'v',
        values: {'final_classification': 'not_tb'},
        summaryKey: 'final_classification',
        stamp: _first,
      );
      await labs.addTestLater(studyId: v.studyId!, testCode: 'culture', formVersion: 'v', stamp: _first);
    }
    final root = Directory.systemTemp.createTempSync('ai4tb_labs');
    addTearDown(() => root.deleteSync(recursive: true));
    await TestDataCleaner(db, MediaDirs.under(root.path)).deleteAllTestData(adminStamp);

    expect((await db.select(db.labResults).get()).map((r) => r.studyId), [real.studyId]);
    expect((await db.select(db.finalClassifications).get()).map((r) => r.studyId), [real.studyId]);
    expect((await db.select(db.labTestsAdded).get()).map((r) => r.studyId), [real.studyId]);
    expect((await log()).every((e) => !e.isTest), isTrue);
  });

  test('deleting one participant removes their lab entries and history, not anyone else\'s', () async {
    final gone = await finishedVisit(context: _realContext);
    final kept = await finishedVisit(context: _realContext);
    for (final v in [gone, kept]) {
      await addCbnaat(v.studyId!);
      await labs.saveClassification(
        studyId: v.studyId!,
        formId: 'labs',
        formVersion: 'v',
        values: {'final_classification': 'not_tb'},
        summaryKey: 'final_classification',
        stamp: _first,
      );
      await labs.addTestLater(studyId: v.studyId!, testCode: 'culture', formVersion: 'v', stamp: _first);
    }
    final root = Directory.systemTemp.createTempSync('ai4tb_labs');
    addTearDown(() => root.deleteSync(recursive: true));
    const stamp = AuditStamp(operatorId: 'W-01', deviceId: 'd', appVersion: '1', reason: DeleteReasons.enteredByMistake);
    await ParticipantDeleter(db, MediaDirs.under(root.path)).delete(gone.studyId!, stamp);

    expect((await db.select(db.labResults).get()).map((r) => r.studyId), [kept.studyId]);
    expect((await db.select(db.finalClassifications).get()).map((r) => r.studyId), [kept.studyId]);
    expect((await db.select(db.labTestsAdded).get()).map((r) => r.studyId), [kept.studyId]);
    expect((await log()).where((e) => e.studyId == gone.studyId), isEmpty);
    expect(
      (await log()).where((e) => e.action == AuditActions.participantDeleted).map((e) => e.target),
      [gone.studyId],
    );
  });
}
