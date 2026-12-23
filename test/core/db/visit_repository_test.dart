import 'package:drift/drift.dart' hide isNull;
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

    test('the lowest free number is used, skipping numbers kept unused', () async {
      for (var i = 0; i < 3; i++) {
        await repo.assignStudyId((await newVisit()).id);
      }
      await (db.delete(db.visits)..where((t) => t.studyId.isIn(['TEST-HUB-0001', 'TEST-HUB-0002']))).go();
      await (db.delete(db.participants)..where((t) => t.serial.isIn([1, 2]))).go();
      await SettingsStore(db).set(SettingKeys.keptUnusedSerials('TEST-HUB'), '1');
      expect(await repo.assignStudyId((await newVisit()).id), 'TEST-HUB-0002');
      expect(await repo.assignStudyId((await newVisit()).id), 'TEST-HUB-0004');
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

    test('the dataset ID is one series across all hubs; each hub has its own study IDs', () async {
      AppContext at(String site, {bool test = false}) => AppContext(
        siteCode: site,
        deviceId: 'd',
        deviceModel: 'm',
        androidVersion: 'a',
        appVersion: 'v',
        operatorId: 'o',
        isTest: test,
      );
      final made = <(String, String?)>[];
      for (final context in [at('HUB'), at('OTY'), at('HUB'), at('CHN'), at('HUB', test: true)]) {
        final id = await repo.assignStudyId((await newVisit(context)).id);
        made.add((id, (await repo.participant(id))!.datasetId));
      }
      expect(made, [
        ('HUB-0001', 'AI4TB-0001'),
        ('OTY-0001', 'AI4TB-0002'),
        ('HUB-0002', 'AI4TB-0003'),
        ('CHN-0001', 'AI4TB-0004'),
        ('TEST-HUB-0001', 'TEST-AI4TB-0001'),
      ]);

      final oty = (await repo.participant('OTY-0001'))!;
      await (db.delete(db.visits)..where((t) => t.studyId.equals(oty.studyId))).go();
      await (db.delete(db.participants)..where((t) => t.studyId.equals(oty.studyId))).go();
      final next = await repo.assignStudyId((await newVisit(at('CHN'))).id);
      expect((next, (await repo.participant(next))!.datasetId), ('CHN-0002', 'AI4TB-0002'), reason: 'the gap is filled');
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

  group('hospital patient ID (registration)', () {
    const key = 'hospital_reg_no';
    AppContext at(String site, {bool isTest = true}) => AppContext(
      siteCode: site,
      deviceId: 'd',
      deviceModel: 'm',
      androidVersion: 'a',
      appVersion: 'v',
      operatorId: 'o',
      isTest: isTest,
    );

    Future<String> register(AppContext context, String hospitalId) async =>
        repo.register((await newVisit(context)).id, identifiers: {key: hospitalId}, uniqueKey: key);

    test('the study ID is made and the hospital ID saved together; only in the identifiers table', () async {
      final visit = await newVisit();
      final studyId = await repo.register(visit.id, identifiers: {key: 'OPD-123'}, uniqueKey: key, cohort: 'A');
      expect(studyId, 'TEST-HUB-0001');
      expect((await repo.visit(visit.id))!.studyId, studyId);
      expect(await repo.identifiers(studyId), {key: 'OPD-123'});
      expect((await repo.participant(studyId))!.cohort, 'A');
      expect(await db.select(db.answers).get(), isEmpty);
    });

    test('the same ID at the same site is refused; nothing is saved and no number is used up', () async {
      await register(at('HUB'), 'OPD-123');
      final second = await newVisit(at('HUB'));
      await expectLater(
        repo.register(second.id, identifiers: {key: ' opd-123 '}, uniqueKey: key),
        throwsA(isA<AlreadyRegistered>().having((e) => e.studyId, 'studyId', 'TEST-HUB-0001')),
      );
      expect((await repo.visit(second.id))!.studyId, isNull);
      expect(await db.select(db.participants).get(), hasLength(1));
      expect(await register(at('HUB'), 'OPD-124'), 'TEST-HUB-0002');
    });

    test('the same ID at another site, or in real vs test data, is allowed', () async {
      await register(at('HUB'), 'OPD-123');
      expect(await register(at('OTY'), 'OPD-123'), 'TEST-OTY-0001');
      expect(await register(at('HUB', isTest: false), 'OPD-123'), 'HUB-0001');
      await expectLater(register(at('HUB', isTest: false), 'opd-123'), throwsA(isA<AlreadyRegistered>()));
    });

    test('old values typed in small letters still count, and excluded or unfinished participants block too', () async {
      final visit = await newVisit();
      final studyId = await repo.assignStudyId(visit.id);
      await repo.saveIdentifier(visitId: visit.id, studyId: studyId, key: key, value: 'opd-9');
      await (db.update(db.participants)..where((t) => t.studyId.equals(studyId))).write(
        const ParticipantsCompanion(excluded: Value(true)),
      );
      await expectLater(register(at('HUB'), 'OPD-9'), throwsA(isA<AlreadyRegistered>()));
    });

    test('registering the same visit again (going back to fix the ID) keeps its study ID', () async {
      final visit = await newVisit();
      final first = await repo.register(visit.id, identifiers: {key: 'A1'}, uniqueKey: key);
      expect(await repo.register(visit.id, identifiers: {key: 'A1'}, uniqueKey: key), first);
      expect(await repo.register(visit.id, identifiers: {key: 'A2'}, uniqueKey: key), first);
      expect(await repo.identifiers(first), {key: 'A2'});
    });

    test('whole-ID search: spaces and capitals ignored, parts never match', () async {
      final a = await register(at('HUB'), 'OPD-123');
      final b = await register(at('OTY'), 'OPD-123');
      expect(await repo.findByIdentifier(key, ' opd-123'), [a, b]);
      expect(await repo.findByIdentifier(key, 'OPD-123', siteCode: 'OTY'), [b]);
      expect(await repo.findByIdentifier(key, 'OPD-12'), isEmpty);
      expect(await repo.findByIdentifier(key, '123'), isEmpty);
    });
  });
}
