import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:uuid/uuid.dart';

import '../db/db_providers.dart';
import '../db/settings_store.dart';

/// Placeholders until Settings and worker login exist (Stage 5).
const defaultSiteCode = 'HUB';
const placeholderOperatorId = 'DEV';

/// The context stamped on every visit: where, on which phone, by whom.
class AppContext {
  const AppContext({
    required this.siteCode,
    required this.deviceId,
    required this.deviceModel,
    required this.androidVersion,
    required this.appVersion,
    required this.operatorId,
    required this.isTest,
  });

  final String siteCode;
  final String deviceId;
  final String deviceModel;
  final String androidVersion;
  final String appVersion;
  final String operatorId;

  /// True until the phone is registered. Everything entered before that is practice data.
  final bool isTest;
}

final appContextProvider = FutureProvider<AppContext>((ref) async {
  final settings = ref.watch(settingsStoreProvider);

  var deviceId = await settings.get(SettingKeys.deviceId);
  if (deviceId == null) {
    deviceId = const Uuid().v4();
    await settings.set(SettingKeys.deviceId, deviceId);
  }
  final siteCode = await settings.get(SettingKeys.siteCode) ?? defaultSiteCode;
  final registered = await settings.get(SettingKeys.deviceRegistered) == 'true';

  var deviceModel = 'unknown';
  var androidVersion = 'unknown';
  if (Platform.isAndroid) {
    final info = await DeviceInfoPlugin().androidInfo;
    deviceModel = '${info.manufacturer} ${info.model}';
    androidVersion = '${info.version.release} (API ${info.version.sdkInt})';
  }
  final package = await PackageInfo.fromPlatform();

  return AppContext(
    siteCode: siteCode,
    deviceId: deviceId,
    deviceModel: deviceModel,
    androidVersion: androidVersion,
    appVersion: '${package.version}+${package.buildNumber}',
    operatorId: placeholderOperatorId,
    isTest: !registered,
  );
});
