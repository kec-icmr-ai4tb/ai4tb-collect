import 'dart:io';

import 'package:ai4tb_collect/core/auth/roles.dart';
import 'package:ai4tb_collect/core/context/app_context.dart';
import 'package:ai4tb_collect/core/db/amend_repository.dart';
import 'package:ai4tb_collect/core/db/app_database.dart';
import 'package:ai4tb_collect/core/db/audit_repository.dart';
import 'package:ai4tb_collect/core/db/phone_settings_repository.dart';
import 'package:ai4tb_collect/core/db/settings_store.dart';
import 'package:ai4tb_collect/core/db/test_data_cleaner.dart';
import 'package:ai4tb_collect/core/db/visit_repository.dart';
import 'package:ai4tb_collect/core/export/dataset_exporter.dart';
import 'package:ai4tb_collect/core/forms/form_definition.dart';
import 'package:ai4tb_collect/core/forms/form_providers.dart';
import 'package:ai4tb_collect/core/storage/media_dirs.dart';
import 'package:drift/drift.dart' show OrderingTerm;
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_db.dart';

const _real = AppContext(
  siteCode: 'HUB',
  deviceId: 'HUB-01',
  deviceModel: 'Test Phone',
  androidVersion: '16',
  appVersion: '1.0.0+1',
  operatorId: 'W-02',
  role: WorkerRoles.worker,
  registered: true,
  isTest: false,
);

void main() {
  late AppDatabase db;
  late PhoneSettingsRepository phone;
  late VisitRepository visits;

  setUp(() {
    db = memoryDatabase();
    phone = PhoneSettingsRepository(db);
    visits = VisitRepository(db);
  });
  tearDown(() => db.close());

  Future<String> newId(AppContext context) async {
    final v = await visits.createVisit(context: context, formId: 'visit', formVersion: 'v');
    return visits.assignStudyId(v.id);
  }

  test('real study IDs come from the phone\'s range and stop at its end; test IDs keep their own numbers', () async {
    await phone.changeRange(501, 502, adminStamp);
    expect((await phone.load()).nextStudyId, 'HUB-0501');
    expect(await newId(_real), 'HUB-0501');
    expect(await newId(testAppContext), 'TEST-HUB-0001');
    expect(await newId(_real), 'HUB-0502');
    expect((await phone.load()).nextStudyId, isNull);
    await expectLater(newId(_real), throwsA(isA<StudyIdRangeFull>()));

    await phone.changeRange(501, 600, adminStamp);
    expect(await newId(_real), 'HUB-0503', reason: 'numbers already used are never given again');
  });

  test('only the admin changes the set-up; each change is logged old → new', () async {
    await SettingsStore(db).set(SettingKeys.siteCode, 'HUB');
    await expectLater(phone.changeSite('OTY', workerStamp), throwsA(isA<NotAllowed>()));
    await expectLater(phone.setTestMode(false, workerStamp), throwsA(isA<NotAllowed>()));
    await expectLater(phone.changeSite('XYZ', adminStamp), throwsA(isA<InvalidSetting>()));
    await expectLater(phone.changeRange(10, 5, adminStamp), throwsA(isA<InvalidSetting>()));
    await expectLater(phone.changeDeviceId('a b', adminStamp), throwsA(isA<InvalidSetting>()));

    await phone.changeSite('OTY', adminStamp);
    await phone.changeDeviceId('OTY-02', adminStamp);
    await phone.setTestMode(false, adminStamp);
    await phone.setTestMode(false, adminStamp);

    final s = await phone.load();
    expect((s.siteCode, s.deviceId, s.testMode), ('OTY', 'OTY-02', false));
    final log = await (db.select(db.auditLog)..orderBy([(t) => OrderingTerm.asc(t.at)])).get();
    expect(log.map((e) => (e.action, e.target, e.oldValue, e.newValue)), [
      (AuditActions.settingChanged, SettingKeys.siteCode, 'HUB', 'OTY'),
      (AuditActions.settingChanged, SettingKeys.deviceId, null, 'OTY-02'),
      (AuditActions.testModeOff, null, null, null),
    ]);
    expect(log.every((e) => e.operatorId == 'W-01' && !e.isTest), isTrue);
  });

  test('a worker cannot exclude, export or delete all test data, even if a screen let them try', () async {
    final v = await visits.createVisit(context: testAppContext, formId: 'visit', formVersion: 'v');
    final studyId = await visits.assignStudyId(v.id);
    const reason = AuditStamp(operatorId: 'W-02', deviceId: 'd', appVersion: '1', reason: ExcludeReasons.duplicate);
    await expectLater(AmendRepository(db).exclude(studyId, reason), throwsA(isA<NotAllowed>()));

    final root = Directory.systemTemp.createTempSync('ai4tb_roles');
    addTearDown(() => root.deleteSync(recursive: true));
    final dirs = MediaDirs.under(root.path);
    await expectLater(TestDataCleaner(db, dirs).deleteAllTestData(workerStamp), throwsA(isA<NotAllowed>()));
    final exporter = DatasetExporter(
      db: db,
      dirs: dirs,
      visitForm: FormDefinition.parse(File(visitFormAsset).readAsStringSync()),
      labForm: FormDefinition.parse(File(labFormAsset).readAsStringSync()),
    );
    await expectLater(exporter.export(test: true, includeXray: false, context: _real), throwsA(isA<NotAllowed>()));
    expect((await visits.participant(studyId))!.excluded, isFalse);
    expect(await db.select(db.visits).get(), hasLength(1));
  });

  test('every answer remembers who saved it', () async {
    final v = await visits.createVisit(context: testAppContext, formId: 'visit', formVersion: 'v');
    await visits.saveAnswer(visitId: v.id, key: 'age_years', value: '40', formVersion: 'v', savedBy: 'W-02');
    await visits.saveAnswer(visitId: v.id, key: 'age_years', value: '41', formVersion: 'v', savedBy: 'W-01');
    final row = await db.select(db.answers).getSingle();
    expect((row.value, row.savedBy), ('41', 'W-01'));
  });

  group('hospitals (one phone at every hub)', () {
    final form = FormDefinition.parse(File(visitFormAsset).readAsStringSync());

    test('tests done at each hospital: form defaults until the admin chooses; the change is logged', () async {
      expect(await phone.siteTests('HUB'), isNull);
      expect(siteTestCodes(form, 'HUB', null), {'cbnaat', 'afb_smear', 'culture', 'chest_xray'});
      expect(siteTestCodes(form, 'OTY', null), {'cbnaat', 'truenat', 'afb_smear', 'culture', 'chest_xray'});

      await expectLater(phone.changeSiteTests('HUB', ['cbnaat'], workerStamp), throwsA(isA<NotAllowed>()));
      await phone.changeSiteTests('HUB', ['cbnaat', 'chest_xray'], adminStamp);
      expect(await phone.siteTests('HUB'), {'cbnaat', 'chest_xray'});
      expect(siteTestCodes(form, 'HUB', await phone.siteTests('HUB')), {'cbnaat', 'chest_xray'});
      expect(await phone.siteTests('OTY'), isNull);
      final entry = await db.select(db.auditLog).getSingle();
      expect((entry.target, entry.oldValue, entry.newValue), ('site_tests_HUB', null, 'cbnaat;chest_xray'));
    });

    test('"Working at" can be changed by any staff member, and each change is logged', () async {
      await phone.changeWorkingSite('OTY', workerStamp);
      expect((await phone.load()).siteCode, 'OTY');
      await expectLater(phone.changeWorkingSite('XYZ', workerStamp), throwsA(isA<InvalidSetting>()));
      final entry = await db.select(db.auditLog).getSingle();
      expect((entry.operatorId, entry.target, entry.newValue), ('W-02', SettingKeys.siteCode, 'OTY'));
    });
  });
}
