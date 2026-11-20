import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:uuid/uuid.dart';

import '../auth/auth_controller.dart';
import '../auth/roles.dart';
import '../db/db_providers.dart';
import '../db/settings_store.dart';

/// Used until the setup wizard has chosen a site.
const defaultSiteCode = 'HUB';

/// The phone itself: the same whoever is signed in.
class DeviceFacts {
  const DeviceFacts({required this.deviceModel, required this.androidVersion, required this.appVersion});

  final String deviceModel;
  final String androidVersion;
  final String appVersion;
}

final deviceFactsProvider = FutureProvider<DeviceFacts>((ref) async {
  var deviceModel = 'unknown';
  var androidVersion = 'unknown';
  if (Platform.isAndroid) {
    final info = await DeviceInfoPlugin().androidInfo;
    deviceModel = '${info.manufacturer} ${info.model}';
    androidVersion = '${info.version.release} (API ${info.version.sdkInt})';
  }
  final package = await PackageInfo.fromPlatform();
  return DeviceFacts(deviceModel: deviceModel, androidVersion: androidVersion, appVersion: '${package.version}+${package.buildNumber}');
});

/// The context stamped on every record: where, on which phone, by whom.
class AppContext {
  const AppContext({
    required this.siteCode,
    required this.deviceId,
    required this.deviceModel,
    required this.androidVersion,
    required this.appVersion,
    required this.operatorId,
    required this.isTest,
    this.operatorName = '',
    this.role = WorkerRoles.worker,
    this.registered = false,
  });

  final String siteCode;
  final String deviceId;
  final String deviceModel;
  final String androidVersion;
  final String appVersion;

  /// The signed-in worker's ID (e.g. `W-01`), stamped on everything they save.
  final String operatorId;
  final String operatorName;
  final String role;

  /// Set up by the setup wizard (site, device ID, study-ID range).
  final bool registered;

  /// True while test mode is on, and always before the phone is registered.
  /// Everything entered then is practice data.
  final bool isTest;

  bool get isAdmin => role == WorkerRoles.admin;
}

final appContextProvider = FutureProvider<AppContext>((ref) async {
  final settings = ref.watch(settingsStoreProvider);
  final facts = await ref.watch(deviceFactsProvider.future);
  final worker = ref.watch(signedInWorkerProvider);

  var deviceId = await settings.get(SettingKeys.deviceId);
  if (deviceId == null) {
    deviceId = const Uuid().v4();
    await settings.set(SettingKeys.deviceId, deviceId);
  }
  final siteCode = await settings.get(SettingKeys.siteCode) ?? defaultSiteCode;
  final registered = await settings.get(SettingKeys.deviceRegistered) == 'true';
  final testMode = await settings.get(SettingKeys.testMode) != 'false';

  return AppContext(
    siteCode: siteCode,
    deviceId: deviceId,
    deviceModel: facts.deviceModel,
    androidVersion: facts.androidVersion,
    appVersion: facts.appVersion,
    operatorId: worker?.id ?? '',
    operatorName: worker?.displayName ?? '',
    role: worker?.role ?? WorkerRoles.worker,
    registered: registered,
    isTest: !registered || testMode,
  );
});
