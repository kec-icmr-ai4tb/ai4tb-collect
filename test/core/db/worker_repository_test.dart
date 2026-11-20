import 'package:ai4tb_collect/core/auth/roles.dart';
import 'package:ai4tb_collect/core/db/app_database.dart';
import 'package:ai4tb_collect/core/db/audit_repository.dart';
import 'package:ai4tb_collect/core/db/settings_store.dart';
import 'package:ai4tb_collect/core/db/worker_repository.dart';
import 'package:drift/drift.dart' show OrderingTerm;
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_db.dart';

const _code = 'ABCD-EFGH-JKMN';

const _setup = SetupAnswers(
  language: 'ta',
  siteCode: 'OTY',
  deviceId: 'OTY-01',
  firstSerial: 101,
  lastSerial: 200,
  adminName: ' Thiyagu ',
  adminPin: '123456',
  recoveryCode: _code,
);

void main() {
  late AppDatabase db;
  late DateTime now;
  late WorkerRepository repo;

  setUp(() {
    db = memoryDatabase();
    now = DateTime.utc(2026, 11, 19, 9);
    repo = WorkerRepository(db, hasher: fastHasher, clock: () => now);
  });
  tearDown(() => db.close());

  Future<List<String>> actions() async =>
      (await (db.select(db.auditLog)..orderBy([(t) => OrderingTerm.asc(t.at)])).get()).map((e) => e.action).toList();

  Future<WorkerRow> setUpPhone() => repo.completeSetup(_setup, deviceIdBefore: 'uuid-1', appVersion: '1.0.0+1');

  test('setup registers the phone, creates the admin, stores the recovery code and starts in test mode', () async {
    expect(await repo.anyWorkers(), isFalse);
    final admin = await setUpPhone();

    expect(admin.id, 'W-01');
    expect(admin.displayName, 'Thiyagu');
    expect(admin.role, WorkerRoles.admin);
    expect(admin.pinHash, isNot(contains('123456')));
    final s = SettingsStore(db);
    expect(await s.get(SettingKeys.siteCode), 'OTY');
    expect(await s.get(SettingKeys.deviceId), 'OTY-01');
    expect(await s.get(SettingKeys.studyIdFirst), '101');
    expect(await s.get(SettingKeys.studyIdLast), '200');
    expect(await s.get(SettingKeys.deviceRegistered), 'true');
    expect(await s.get(SettingKeys.testMode), 'true');
    expect(await s.get(SettingKeys.language), 'ta');
    expect(await s.get(SettingKeys.recoveryHash), isNot(contains('ABCD')));
    expect(await actions(), [AuditActions.deviceRegistered, AuditActions.workerAdded, AuditActions.testModeOn]);
    final registered = await (db.select(db.auditLog)..where((t) => t.action.equals(AuditActions.deviceRegistered))).getSingle();
    expect(registered.oldValue, 'uuid-1');
    expect(registered.isTest, isFalse);

    await expectLater(setUpPhone(), throwsStateError);
  });

  test('a correct PIN signs in and is logged; switching person is logged as such', () async {
    final admin = await setUpPhone();
    final worker = await repo.addWorker(name: 'Kavitha S', role: WorkerRoles.worker, pin: '4321', by: adminStamp.as(admin.id, isAdmin: true));
    expect(worker.id, 'W-02');

    expect(await repo.checkPin('W-01', '123456', adminStamp), isA<PinOk>());
    expect(await repo.checkPin('W-02', '4321', workerStamp, previous: 'W-01'), isA<PinOk>());
    final log = await (db.select(db.auditLog)..where((t) => t.action.isIn([AuditActions.login, AuditActions.switchedPerson]))).get();
    expect(log.map((e) => (e.action, e.operatorId, e.oldValue)), [
      (AuditActions.login, 'W-01', null),
      (AuditActions.switchedPerson, 'W-02', 'W-01'),
    ]);
  });

  test('five wrong PINs lock the person out for 30 s, then the wait doubles; a correct PIN resets it', () async {
    await setUpPhone();
    for (var left = 4; left >= 1; left--) {
      expect(await repo.checkPin('W-01', '000000', adminStamp), isA<PinWrong>().having((r) => r.triesLeft, 'tries left', left));
    }
    final fifth = await repo.checkPin('W-01', '000000', adminStamp);
    expect(fifth, isA<PinLocked>().having((r) => r.until, 'until', now.add(const Duration(seconds: 30))));

    expect(await repo.checkPin('W-01', '123456', adminStamp), isA<PinLocked>(), reason: 'locked even with the right PIN');
    now = now.add(const Duration(seconds: 31));
    expect(await repo.checkPin('W-01', '000000', adminStamp), isA<PinLocked>().having((r) => r.until, 'until', now.add(const Duration(minutes: 1))));
    now = now.add(const Duration(minutes: 2));
    expect(await repo.checkPin('W-01', '123456', adminStamp), isA<PinOk>());
    final w = await repo.worker('W-01');
    expect(w!.failedAttempts, 0);
    expect(w.lockedUntil, isNull);

    final log = await actions();
    expect(log.where((a) => a == AuditActions.loginFailed), hasLength(6));
    expect(log.where((a) => a == AuditActions.lockedOut), hasLength(2));
  });

  test('only the admin adds people, resets PINs and deactivates; PINs must have the right length', () async {
    await setUpPhone();
    const admin = AuditStamp(operatorId: 'W-01', deviceId: 'd', appVersion: '1', reason: null, isAdmin: true);
    await expectLater(repo.addWorker(name: 'X', role: WorkerRoles.worker, pin: '1111', by: workerStamp), throwsA(isA<NotAllowed>()));
    await expectLater(repo.addWorker(name: 'X', role: WorkerRoles.worker, pin: '123456', by: admin), throwsArgumentError);
    await expectLater(repo.addWorker(name: 'X', role: WorkerRoles.admin, pin: '1234', by: admin), throwsArgumentError);

    final w = await repo.addWorker(name: 'Kavitha', role: WorkerRoles.worker, pin: '1111', by: admin);
    await expectLater(repo.resetPin(w.id, '2222', workerStamp), throwsA(isA<NotAllowed>()));
    await expectLater(repo.deactivate(w.id, workerStamp), throwsA(isA<NotAllowed>()));

    for (var i = 0; i < 5; i++) {
      await repo.checkPin(w.id, '9999', workerStamp);
    }
    expect(await repo.checkPin(w.id, '1111', workerStamp), isA<PinLocked>());
    await repo.resetPin(w.id, '2222', admin);
    expect(await repo.checkPin(w.id, '2222', workerStamp), isA<PinOk>(), reason: 'a reset lifts the lockout');

    await expectLater(repo.deactivate('W-01', admin), throwsStateError, reason: 'not yourself');
    await repo.deactivate(w.id, admin);
    expect(await repo.checkPin(w.id, '2222', workerStamp), isA<PinWrong>());
    expect((await repo.worker(w.id))!.active, isFalse, reason: 'kept, never deleted');

    final second = await repo.addWorker(name: 'Second admin', role: WorkerRoles.admin, pin: '654321', by: admin);
    await repo.deactivate(second.id, admin);
    final other = admin.as(second.id, isAdmin: true);
    await expectLater(repo.deactivate('W-01', other), throwsStateError, reason: 'the last admin stays');
  });

  test('changing your own PIN needs the current one', () async {
    await setUpPhone();
    final me = adminStamp.as('W-01', isAdmin: true);
    expect(await repo.changeOwnPin('999999', '222222', me), isA<PinWrong>());
    expect(await repo.changeOwnPin('123456', '222222', me), isA<PinOk>());
    expect(await repo.checkPin('W-01', '222222', me), isA<PinOk>());
    expect(await actions(), contains(AuditActions.pinChanged));
  });

  test('the recovery code sets a new admin PIN and is then replaced', () async {
    await setUpPhone();
    expect(await repo.checkRecoveryCode('W-01', 'WRON-GCOD-EXXX', adminStamp), isA<PinWrong>());
    expect(await repo.recover(adminId: 'W-01', typed: 'WRON-GCOD-EXXX', newPin: '777777', device: adminStamp), isNull);

    final newCode = await repo.recover(adminId: 'W-01', typed: 'abcd efgh jkmn', newPin: '777777', device: adminStamp);
    expect(newCode, isNot(_code));
    expect(await repo.checkPin('W-01', '777777', adminStamp), isA<PinOk>());
    expect(await repo.checkRecoveryCode('W-01', _code, adminStamp), isA<PinWrong>(), reason: 'the used code stops working');
    expect(await repo.checkRecoveryCode('W-01', newCode!, adminStamp), isA<PinOk>());
    expect(await actions(), containsAll([AuditActions.recoveryCodeUsed, AuditActions.pinChanged]));

    for (var i = 0; i < 4; i++) {
      await repo.checkRecoveryCode('W-01', 'WRON-GCOD-EXXX', adminStamp);
    }
    expect(await repo.checkRecoveryCode('W-01', newCode, adminStamp), isA<PinLocked>(), reason: 'wrong codes lock out too');
  });
}
