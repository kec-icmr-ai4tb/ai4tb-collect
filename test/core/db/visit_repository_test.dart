import 'package:ai4tb_collect/core/context/app_context.dart';
import 'package:ai4tb_collect/core/db/app_database.dart';
import 'package:ai4tb_collect/core/db/settings_store.dart';
import 'package:ai4tb_collect/core/db/visit_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_db.dart';

void main() {
  late AppDatabase db;
  late VisitRepository repo;

  setUp(() {
    db = memoryDatabase();
    repo = VisitRepository(db);
  });

  tearDown(() => db.close());

  Future<VisitRow> newVisit([AppContext context = testAppContext]) =>
      repo.createVisit(context: context, formId: 'visit', formVersion: '1.0.0-draft');

  test('a new visit carries its context', () async {
    final visit = await newVisit();
    expect(visit.status, VisitStatus.inProgress);
    expect(visit.currentStep, 0);
    expect(visit.studyId, isNull);
    expect(visit.deviceId, 'device-1');
    expect(visit.formVersion, '1.0.0-draft');
    expect(visit.isTest, isTrue);
  });

  group('study IDs', () {
    test('practice data gets TEST- IDs, numbered in order', () async {
      final a = await repo.assignStudyId((await newVisit()).id, cohort: 'A');
      final b = await repo.assignStudyId((await newVisit()).id);
      expect(a, 'TEST-HUB-0001');
      expect(b, 'TEST-HUB-0002');
      expect((await repo.participant(a))!.cohort, 'A');
    });

    test('asking twice for the same visit gives the same ID', () async {
      final visit = await newVisit();
      final first = await repo.assignStudyId(visit.id);
      expect(await repo.assignStudyId(visit.id), first);
      expect((await repo.visit(visit.id))!.studyId, first);
    });

    test('a number is never reused, even if the counter is behind', () async {
      await repo.assignStudyId((await newVisit()).id);
      await repo.assignStudyId((await newVisit()).id);
      await SettingsStore(db).set(SettingKeys.nextSerial('TEST-HUB'), '1');
      expect(await repo.assignStudyId((await newVisit()).id), 'TEST-HUB-0003');
    });

    test('registered phones get IDs without the TEST- prefix', () async {
      const real = AppContext(
        siteCode: 'OTY',
        deviceId: 'd',
        deviceModel: 'm',
        androidVersion: 'a',
        appVersion: 'v',
        operatorId: 'o',
        isTest: false,
      );
      expect(await repo.assignStudyId((await newVisit(real)).id), 'OTY-0001');
      expect(await repo.assignStudyId((await newVisit()).id), 'TEST-HUB-0001');
    });
  });

  group('answers', () {
    test('saving again updates the same answer and keeps the form version', () async {
      final visit = await newVisit();
      await repo.saveAnswer(visitId: visit.id, key: 'fever', value: 'yes', formVersion: '1.0.0-draft');
      await repo.saveAnswer(visitId: visit.id, key: 'fever', value: 'dont_know', formVersion: '1.0.0-draft');
      expect(await repo.answers(visit.id), {'fever': 'dont_know'});
      final rows = await db.select(db.answers).get();
      expect(rows, hasLength(1));
      expect(rows.single.formVersion, '1.0.0-draft');
    });

    test('"no", "dont_know" and "not_answered" are stored as different values', () async {
      final visit = await newVisit();
      await repo.saveAnswer(visitId: visit.id, key: 'a', value: 'no', formVersion: '1');
      await repo.saveAnswer(visitId: visit.id, key: 'b', value: 'dont_know', formVersion: '1');
      await repo.saveAnswer(visitId: visit.id, key: 'c', value: 'not_answered', formVersion: '1');
      expect(await repo.answers(visit.id), {'a': 'no', 'b': 'dont_know', 'c': 'not_answered'});
    });

    test('identifiers go to the protected table, never to answers', () async {
      final visit = await newVisit();
      final studyId = await repo.assignStudyId(visit.id);
      await repo.saveIdentifier(visitId: visit.id, studyId: studyId, key: 'contact_phone', value: '9876543210');
      expect(await repo.identifiers(studyId), {'contact_phone': '9876543210'});
      expect(await db.select(db.answers).get(), isEmpty);
      await repo.saveIdentifier(visitId: visit.id, studyId: studyId, key: 'contact_phone', value: null);
      expect(await repo.identifiers(studyId), isEmpty);
    });
  });

  test('the current step is saved so the visit can be resumed', () async {
    final visit = await newVisit();
    await repo.setCurrentStep(visit.id, 4);
    expect((await repo.visit(visit.id))!.currentStep, 4);
  });

  test('an ended visit is kept but leaves the incomplete list', () async {
    final keep = await newVisit();
    final end = await newVisit();
    await repo.saveAnswer(visitId: end.id, key: 'consent_written', value: 'no', formVersion: '1');
    await repo.endVisit(end.id, 'consent_written=no');

    final incomplete = await repo.watchIncomplete().first;
    expect(incomplete.map((v) => v.id), [keep.id]);
    final ended = await repo.visit(end.id);
    expect(ended!.status, VisitStatus.ended);
    expect(ended.endReason, 'consent_written=no');
    expect(await repo.answers(end.id), {'consent_written': 'no'});
  });

  test('consent is recorded once per visit', () async {
    final visit = await newVisit();
    await repo.recordConsent(visitId: visit.id, formVersion: '1', operatorId: 'DEV');
    await repo.recordConsent(visitId: visit.id, formVersion: '1', operatorId: 'DEV');
    expect(await db.select(db.consentRecords).get(), hasLength(1));
  });

  test("today's participant count", () async {
    final clockRepo = VisitRepository(db, clock: () => DateTime.utc(2026, 11, 16, 9));
    final visit = await clockRepo.createVisit(context: testAppContext, formId: 'visit', formVersion: '1');
    await clockRepo.assignStudyId(visit.id);
    expect(await repo.watchParticipantsSince(DateTime.utc(2026, 11, 16)).first, 1);
    expect(await repo.watchParticipantsSince(DateTime.utc(2026, 11, 17)).first, 0);
  });
}
