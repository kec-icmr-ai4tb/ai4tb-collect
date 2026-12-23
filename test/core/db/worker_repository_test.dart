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
  adminPin: '0000',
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
    expect(admin.pinHash, isNot('0000'));
    final s = SettingsStore(db);
    expect(await s.get(SettingKeys.siteCode), 'OTY');
    expect(await s.get(SettingKeys.deviceId), 'OTY-01');
    expect(await s.get(SettingKeys.studyIdFirst), '101');
    expect(await s.get(SettingKeys.studyIdLast), '200');
    expect(await s.get(SettingKeys.deviceRegistered), 'true');
    expect(await s.get(SettingKeys.defaultPinSet), 'true');
    expect(await s.get(SettingKeys.testMode), 'true');
    expect(await s.get(SettingKeys.language), 'ta');
    expect(await s.get(SettingKeys.recoveryHash), isNot(contains('ABCD')));
    expect(await actions(), [AuditActions.deviceRegistered, AuditActions.workerAdded, AuditActions.testModeOn]);
    final registered = await (db.select(db.auditLog)..where((t) => t.action.equals(AuditActions.deviceRegistered))).getSingle();
    expect(registered.oldValue, 'uuid-1');
    expect(registered.isTest, isFalse);

    await expectLater(setUpPhone(), throwsStateError);
  });

  test('the app user is the person made in setup; a correct PIN unlocks and is logged', () async {
    expect(await repo.appUser(), isNull);
    await setUpPhone();
    await db.into(db.workers).insert(
      WorkersCompanion.insert(
        id: 'W-02',
        displayName: 'Added before the app had one user',
        role: WorkerRoles.worker,
        pinHash: 'h',
        pinSalt: 's',
        pinIterations: 1,
        createdAt: now,
        createdBy: 'W-01',
      ),
    );
    expect((await repo.appUser())!.id, 'W-01');

    expect(await repo.checkPin('W-01', '0000', adminStamp), isA<PinOk>());
    final log = await (db.select(db.auditLog)..where((t) => t.action.equals(AuditActions.login))).get();
    expect(log.map((e) => (e.operatorId, e.isTest)), [('W-01', false)]);
  });

  test('five wrong PINs lock the person out for 30 s, then the wait doubles; a correct PIN resets it', () async {
    await setUpPhone();
    for (var left = 4; left >= 1; left--) {
      expect(await repo.checkPin('W-01', '9999', adminStamp), isA<PinWrong>().having((r) => r.triesLeft, 'tries left', left));
    }
    final fifth = await repo.checkPin('W-01', '9999', adminStamp);
    expect(fifth, isA<PinLocked>().having((r) => r.until, 'until', now.add(const Duration(seconds: 30))));

    expect(await repo.checkPin('W-01', '0000', adminStamp), isA<PinLocked>(), reason: 'locked even with the right PIN');
    now = now.add(const Duration(seconds: 31));
    expect(await repo.checkPin('W-01', '9999', adminStamp), isA<PinLocked>().having((r) => r.until, 'until', now.add(const Duration(minutes: 1))));
    now = now.add(const Duration(minutes: 2));
    expect(await repo.checkPin('W-01', '0000', adminStamp), isA<PinOk>());
    final w = await repo.worker('W-01');
    expect(w!.failedAttempts, 0);
    expect(w.lockedUntil, isNull);

    final log = await actions();
    expect(log.where((a) => a == AuditActions.loginFailed), hasLength(6));
    expect(log.where((a) => a == AuditActions.lockedOut), hasLength(2));
  });

  test('a phone set up before the 4-digit PIN gets the PIN 0000 once, unlocked and logged', () async {
    await setUpPhone();
    expect(await repo.changeOwnPin('0000', '5555', adminStamp.as('W-01', isAdmin: true)), isA<PinOk>());
    await SettingsStore(db).remove(SettingKeys.defaultPinSet);
    for (var i = 0; i < 5; i++) {
      await repo.checkPin('W-01', '9999', adminStamp);
    }

    await repo.setDefaultPinOnce(deviceId: 'OTY-01', appVersion: '1.0.0+1');
    expect(await repo.checkPin('W-01', '0000', adminStamp), isA<PinOk>(), reason: 'the lockout is lifted too');
    final changed = await (db.select(db.auditLog)..where((t) => t.note.equals('default_pin'))).getSingle();
    expect(changed.action, AuditActions.pinChanged);

    expect(await repo.changeOwnPin('0000', '5555', adminStamp.as('W-01', isAdmin: true)), isA<PinOk>());
    await repo.setDefaultPinOnce(deviceId: 'OTY-01', appVersion: '1.0.0+1');
    expect(await repo.checkPin('W-01', '5555', adminStamp), isA<PinOk>(), reason: 'it runs only once');
  });

  test('changing the PIN needs the current one and the right length', () async {
    await setUpPhone();
    final me = adminStamp.as('W-01', isAdmin: true);
    await expectLater(repo.changeOwnPin('0000', '123456', me), throwsArgumentError);
    expect(await repo.changeOwnPin('9999', '2222', me), isA<PinWrong>());
    expect(await repo.changeOwnPin('0000', '2222', me), isA<PinOk>());
    expect(await repo.checkPin('W-01', '2222', me), isA<PinOk>());
    expect(await actions(), contains(AuditActions.pinChanged));
  });

  test('the recovery code sets a new admin PIN and is then replaced', () async {
    await setUpPhone();
    expect(await repo.checkRecoveryCode('W-01', 'WRON-GCOD-EXXX', adminStamp), isA<PinWrong>());
    expect(await repo.recover(adminId: 'W-01', typed: 'WRON-GCOD-EXXX', newPin: '7777', device: adminStamp), isNull);

    final newCode = await repo.recover(adminId: 'W-01', typed: 'abcd efgh jkmn', newPin: '7777', device: adminStamp);
    expect(newCode, isNot(_code));
    expect(await repo.checkPin('W-01', '7777', adminStamp), isA<PinOk>());
    expect(await repo.checkRecoveryCode('W-01', _code, adminStamp), isA<PinWrong>(), reason: 'the used code stops working');
    expect(await repo.checkRecoveryCode('W-01', newCode!, adminStamp), isA<PinOk>());
    expect(await actions(), containsAll([AuditActions.recoveryCodeUsed, AuditActions.pinChanged]));

    for (var i = 0; i < 4; i++) {
      await repo.checkRecoveryCode('W-01', 'WRON-GCOD-EXXX', adminStamp);
    }
    expect(await repo.checkRecoveryCode('W-01', newCode, adminStamp), isA<PinLocked>(), reason: 'wrong codes lock out too');
  });
}
