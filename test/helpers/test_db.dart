import 'package:ai4tb_collect/core/auth/pin_hasher.dart';
import 'package:ai4tb_collect/core/auth/roles.dart';
import 'package:ai4tb_collect/core/context/app_context.dart';
import 'package:ai4tb_collect/core/db/app_database.dart';
import 'package:ai4tb_collect/core/db/audit_repository.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';

AppDatabase memoryDatabase() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  return AppDatabase(NativeDatabase.memory());
}

/// Few rounds, so tests that hash PINs stay fast (the phone uses [PinHasher.defaultIterations]).
const fastHasher = PinHasher(iterations: 1000);

const testAppContext = AppContext(
  siteCode: 'HUB',
  deviceId: 'device-1',
  deviceModel: 'Test Phone',
  androidVersion: '16 (API 36)',
  appVersion: '1.0.0+1',
  operatorId: 'DEV',
  operatorName: 'Dev Admin',
  role: WorkerRoles.admin,
  isTest: true,
);

const adminStamp = AuditStamp(operatorId: 'W-01', deviceId: 'device-1', appVersion: '1.0.0+1', reason: null, isAdmin: true);

const workerStamp = AuditStamp(operatorId: 'W-02', deviceId: 'device-1', appVersion: '1.0.0+1', reason: null);

/// Signed in for widget tests: matches [testAppContext].
final testAdmin = WorkerRow(
  id: 'DEV',
  displayName: 'Dev Admin',
  role: WorkerRoles.admin,
  pinHash: '',
  pinSalt: '',
  pinIterations: 1,
  active: true,
  createdAt: DateTime.utc(2026, 11, 1),
  createdBy: 'DEV',
  failedAttempts: 0,
);
