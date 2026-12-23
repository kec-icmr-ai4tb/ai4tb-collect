import 'dart:io';

import 'package:ai4tb_collect/core/context/app_context.dart';
import 'package:ai4tb_collect/core/db/amend_repository.dart';
import 'package:ai4tb_collect/core/db/app_database.dart';
import 'package:ai4tb_collect/core/db/audio_repository.dart';
import 'package:ai4tb_collect/core/db/audit_repository.dart';
import 'package:ai4tb_collect/core/db/records_repository.dart';
import 'package:ai4tb_collect/core/db/test_data_cleaner.dart';
import 'package:ai4tb_collect/core/db/visit_repository.dart';
import 'package:ai4tb_collect/core/db/xray_repository.dart';
import 'package:ai4tb_collect/core/storage/media_dirs.dart';
import 'package:drift/drift.dart' show OrderingTerm, Value;
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/rows.dart';
import '../../helpers/test_db.dart';

const _stamp = AuditStamp(operatorId: 'NURSE1', deviceId: 'device-1', appVersion: '1.0.0+1', reason: AmendReasons.entryMistake, isAdmin: true);

const _realContext = AppContext(
  siteCode: 'HUB',
  deviceId: 'device-1',
  deviceModel: 'm',
  androidVersion: '16',
  appVersion: '1',
  operatorId: 'DEV',
  isTest: false,
);

XrayFilesCompanion _xray(VisitRow v, String id) => XrayFilesCompanion.insert(
  id: id,
  visitId: v.id,
  studyId: v.studyId!,
  fileNumber: 1,
  fileName: '${v.studyId}_xray_1.png',
  extension: 'png',
  sourceType: 'digital_file',
  sizeBytes: 10,
  sha256: 'y' * 64,
  mayContainIdentifiers: true,
  status: XrayStatus.kept,
  statusReason: const Value(null),
  addedAt: DateTime.utc(2026, 11, 17),
  formVersion: 'v',
  operatorId: 'DEV',
  isTest: v.isTest,
);

void main() {
  late AppDatabase db;
  late VisitRepository visits;
  late AmendRepository amend;

  setUp(() {
    db = memoryDatabase();
    visits = VisitRepository(db);
    amend = AmendRepository(db);
  });

  tearDown(() => db.close());

  Future<VisitRow> finishedVisit({AppContext context = testAppContext}) async {
    final v = await visits.createVisit(context: context, formId: 'visit', formVersion: '1.1.0-draft');
    final studyId = await visits.assignStudyId(v.id, cohort: 'A');
    await visits.saveAnswer(visitId: v.id, key: 'cohort', value: 'A', formVersion: '1.1.0-draft');
    await visits.saveAnswer(visitId: v.id, key: 'age_years', value: '45', formVersion: '1.1.0-draft');
    await visits.saveIdentifier(visitId: v.id, studyId: studyId, key: 'contact_phone', value: '9876543210');
    await visits.completeVisit(v.id, finishStep: 10);
    return (await visits.visit(v.id))!;
  }

  Future<List<AuditRow>> log() => db.select(db.auditLog).get();

  group('amending a finished visit', () {
    test('changes the answer and logs old, new, who, when and why', () async {
      final v = await finishedVisit();
      await amend.amendAnswers(
        visitId: v.id,
        formVersion: '1.2.0-draft',
        changes: const [AnswerChange(key: 'age_years', oldValue: '45', newValue: '54')],
        stamp: _stamp,
      );

      final answer = await (db.select(db.answers)..where((t) => t.key.equals('age_years'))).getSingle();
      expect(answer.value, '54');
      expect(answer.formVersion, '1.2.0-draft');

      final entry = (await log()).single;
      expect(entry.action, AuditActions.answerAmended);
      expect(entry.studyId, v.studyId);
      expect(entry.visitId, v.id);
      expect(entry.target, 'age_years');
      expect(entry.oldValue, '45');
      expect(entry.newValue, '54');
      expect(entry.reason, AmendReasons.entryMistake);
      expect(entry.operatorId, 'NURSE1');
      expect(entry.deviceId, 'device-1');
      expect(entry.formVersion, '1.2.0-draft');
      expect(entry.isTest, isTrue);
      expect((await visits.visit(v.id))!.status, VisitStatus.completed);
    });

    test('identifiers change in the protected table only; their values are never logged', () async {
      final v = await finishedVisit();
      await amend.amendAnswers(
        visitId: v.id,
        formVersion: 'v',
        changes: const [
          AnswerChange(key: 'contact_phone', oldValue: '9876543210', newValue: '9123456780', isIdentifier: true),
          AnswerChange(key: 'hospital_reg_no', oldValue: null, newValue: 'OPD-77', isIdentifier: true),
        ],
        stamp: _stamp,
      );

      expect(await visits.identifiers(v.studyId!), {'contact_phone': '9123456780', 'hospital_reg_no': 'OPD-77'});
      final answers = await visits.answers(v.id);
      expect(answers.containsKey('contact_phone'), isFalse);
      expect(answers.containsKey('hospital_reg_no'), isFalse);

      final entries = await log();
      expect(entries, hasLength(2));
      for (final e in entries) {
        expect(e.action, AuditActions.identifierAmended);
        expect(e.oldValue, isNull);
        expect(e.newValue, isNull);
      }
      expect(entries.map((e) => e.note), containsAll(['changed', 'added']));
      final everything = entries.map((e) => [e.target, e.oldValue, e.newValue, e.note].join('|')).join();
      expect(everything, isNot(contains('9876543210')));
      expect(everything, isNot(contains('9123456780')));
      expect(everything, isNot(contains('OPD-77')));
    });

    test('a hospital ID already used by another participant at the site is refused; nothing changes', () async {
      final first = await finishedVisit();
      await visits.saveIdentifier(visitId: first.id, studyId: first.studyId!, key: 'hospital_reg_no', value: 'OPD-1');
      final second = await finishedVisit();
      Future<void> change(String value) => amend.amendAnswers(
        visitId: second.id,
        formVersion: 'v',
        changes: [
          AnswerChange(key: 'age_years', oldValue: '45', newValue: '46'),
          AnswerChange(key: 'hospital_reg_no', oldValue: null, newValue: value, isIdentifier: true, mustBeUnique: true),
        ],
        stamp: _stamp,
      );

      await expectLater(change('opd-1'), throwsA(isA<AlreadyRegistered>().having((e) => e.studyId, 'studyId', first.studyId)));
      expect((await visits.answers(second.id))['age_years'], '45');
      expect(await log(), isEmpty);

      await change('OPD-2');
      expect((await visits.identifiers(second.studyId!))['hospital_reg_no'], 'OPD-2');
      final everything = (await log()).map((e) => [e.target, e.oldValue, e.newValue, e.note].join('|')).join();
      expect(everything, isNot(contains('OPD-2')));
    });

    test('changing the study group also updates the participant', () async {
      final v = await finishedVisit();
      await amend.amendAnswers(
        visitId: v.id,
        formVersion: 'v',
        changes: const [AnswerChange(key: 'cohort', oldValue: 'A', newValue: 'B', isCohort: true)],
        stamp: _stamp,
      );
      expect((await visits.participant(v.studyId!))!.cohort, 'B');
    });

    test('unchanged answers are not logged', () async {
      final v = await finishedVisit();
      await amend.amendAnswers(
        visitId: v.id,
        formVersion: 'v',
        changes: const [AnswerChange(key: 'age_years', oldValue: '45', newValue: '45')],
        stamp: _stamp,
      );
      expect(await log(), isEmpty);
    });

    test('a visit that is still open cannot be amended, and nothing is written', () async {
      final v = await visits.createVisit(context: testAppContext, formId: 'visit', formVersion: 'v');
      await visits.assignStudyId(v.id);
      await expectLater(
        amend.amendAnswers(
          visitId: v.id,
          formVersion: 'v',
          changes: const [AnswerChange(key: 'age_years', oldValue: null, newValue: '30')],
          stamp: _stamp,
        ),
        throwsA(isA<NotAmendable>()),
      );
      expect(await visits.answers(v.id), isEmpty);
      expect(await log(), isEmpty);
    });
  });

  group('excluding', () {
    test('excluding marks the participant and logs it; nothing is deleted; including again is logged too', () async {
      final v = await finishedVisit();
      const why = AuditStamp(operatorId: 'DEV', deviceId: 'd', appVersion: '1', reason: ExcludeReasons.consentWithdrawn, isAdmin: true);
      await amend.exclude(v.studyId!, why);

      var p = (await visits.participant(v.studyId!))!;
      expect(p.excluded, isTrue);
      expect(p.excludedReason, ExcludeReasons.consentWithdrawn);
      expect(p.excludedAt, isNotNull);
      expect(p.excludedBy, 'DEV');
      expect(await visits.answers(v.id), isNotEmpty);
      expect(await visits.visit(v.id), isNotNull);

      await amend.exclude(v.studyId!, why);
      expect(await log(), hasLength(1), reason: 'excluding twice changes nothing');

      const back = AuditStamp(operatorId: 'DEV', deviceId: 'd', appVersion: '1', reason: IncludeReasons.excludedByMistake, isAdmin: true);
      await amend.include(v.studyId!, back);
      p = (await visits.participant(v.studyId!))!;
      expect(p.excluded, isFalse);
      expect(p.excludedReason, isNull);

      final entries = await (db.select(db.auditLog)..orderBy([(t) => OrderingTerm.asc(t.at)])).get();
      expect(entries.map((e) => e.action), [AuditActions.participantExcluded, AuditActions.participantIncluded]);
      expect(entries.last.note, ExcludeReasons.consentWithdrawn);
      expect(entries.last.reason, IncludeReasons.excludedByMistake);
    });
  });

  group('recordings and X-rays added after finishing', () {
    test('every status change is logged when a stamp is given, and none without', () async {
      final v = await finishedVisit();
      final audio = AudioRepository(db);
      await audio.addCough(attemptRow(v, 'c1', AttemptType.solicited));
      await audio.accept('c1');
      expect(await log(), isEmpty);

      await audio.addCough(attemptRow(v, 'c2', AttemptType.solicited, n: 2), audit: _stamp);
      await audio.accept('c2', audit: _stamp);

      final entries = await log();
      expect(entries.map((e) => (e.action, e.target, e.oldValue, e.newValue)), [
        (AuditActions.recordingAdded, '${v.studyId}_solicited_a2.wav', null, AttemptStatus.pending),
        (AuditActions.recordingStatus, '${v.studyId}_solicited_a1.wav', AttemptStatus.accepted, AttemptStatus.rejected),
        (AuditActions.recordingStatus, '${v.studyId}_solicited_a2.wav', AttemptStatus.pending, AttemptStatus.accepted),
      ]);
      expect(entries[1].note, RejectReasons.replaced);
      expect(entries.every((e) => e.reason == AmendReasons.entryMistake), isTrue);
    });

    test('X-ray files added or set aside are logged', () async {
      final v = await finishedVisit();
      final xray = XrayRepository(db);
      await xray.add(_xray(v, 'x1'), audit: _stamp);
      await xray.reject('x1', XrayRejectReasons.unreadable, audit: _stamp);
      final entries = await log();
      expect(entries.map((e) => e.action), [AuditActions.xrayAdded, AuditActions.xraySetAside]);
      expect(entries.last.note, XrayRejectReasons.unreadable);
      expect(entries.last.oldValue, XrayStatus.kept);
    });
  });

  test('deleting test data removes test log entries, but never real ones', () async {
    final test = await finishedVisit();
    final real = await finishedVisit(context: _realContext);
    for (final v in [test, real]) {
      await amend.amendAnswers(
        visitId: v.id,
        formVersion: 'v',
        changes: const [AnswerChange(key: 'age_years', oldValue: '45', newValue: '46')],
        stamp: _stamp,
      );
    }
    await amend.exclude(test.studyId!, _stamp);

    final root = Directory.systemTemp.createTempSync('ai4tb_audit');
    addTearDown(() => root.deleteSync(recursive: true));
    await TestDataCleaner(db, MediaDirs.under(root.path)).deleteAllTestData(adminStamp);

    final left = await log();
    expect(left.map((e) => e.action), unorderedEquals([AuditActions.answerAmended, AuditActions.testDataDeleted]));
    expect(left.firstWhere((e) => e.action == AuditActions.answerAmended).visitId, real.id);
    expect(left.every((e) => !e.isTest), isTrue);
  });

  test('the records list shows each visit with its cough, X-rays, changes and exclusion', () async {
    final done = await finishedVisit();
    final open = await visits.createVisit(context: testAppContext, formId: 'visit', formVersion: 'v');
    final audio = AudioRepository(db);
    await audio.addCough(attemptRow(done, 'c1', AttemptType.solicited));
    await audio.accept('c1', flaggedReason: 'weak_cough');
    await XrayRepository(db).add(_xray(done, 'x1'));
    await amend.amendAnswers(
      visitId: done.id,
      formVersion: 'v',
      changes: const [AnswerChange(key: 'age_years', oldValue: '45', newValue: '46')],
      stamp: _stamp,
    );
    await amend.exclude(done.studyId!, _stamp);

    final records = await RecordsRepository(db).all();
    expect(records, hasLength(2));
    final summary = records.singleWhere((r) => r.visit.id == done.id);
    expect(summary.participant!.cohort, 'A');
    expect(summary.cough!.status, AttemptStatus.acceptedFlagged);
    expect(summary.xrayCount, 1);
    expect(summary.amendments, 1);
    expect(summary.excluded, isTrue);

    final unfinished = records.singleWhere((r) => r.visit.id == open.id);
    expect(unfinished.participant, isNull);
    expect(unfinished.cough, isNull);
    expect(unfinished.excluded, isFalse);
  });
}
