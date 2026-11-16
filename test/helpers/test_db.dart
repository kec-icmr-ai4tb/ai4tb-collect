import 'package:ai4tb_collect/core/context/app_context.dart';
import 'package:ai4tb_collect/core/db/app_database.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';

AppDatabase memoryDatabase() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  return AppDatabase(NativeDatabase.memory());
}

const testAppContext = AppContext(
  siteCode: 'HUB',
  deviceId: 'device-1',
  deviceModel: 'Test Phone',
  androidVersion: '16 (API 36)',
  appVersion: '1.0.0+1',
  operatorId: 'DEV',
  isTest: true,
);
