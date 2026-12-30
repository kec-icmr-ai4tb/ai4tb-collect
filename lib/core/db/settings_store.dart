import 'app_database.dart';

abstract final class SettingKeys {
  static const language = 'language';
  static const siteCode = 'site_code';
  static const deviceId = 'device_id';
  static const deviceRegistered = 'device_registered';

  /// 'true' or 'false'. Missing counts as on.
  static const testMode = 'test_mode';

  /// The serial numbers this phone may give real study IDs (inclusive).
  static const studyIdFirst = 'study_id_first';
  static const studyIdLast = 'study_id_last';

  /// The admin's recovery code, hashed like a PIN.
  static const recoveryHash = 'recovery_hash';
  static const recoverySalt = 'recovery_salt';
  static const recoveryIterations = 'recovery_iterations';
  static const recoveryFailed = 'recovery_failed';
  static const recoveryLockedUntil = 'recovery_locked_until';

  /// The Google account the dataset is uploaded to (its email), set by the admin.
  static const cloudAccount = 'cloud_account';

  /// The name of this phone's dataset folder on the cloud, chosen at the first upload and then kept.
  static const cloudFolder = 'cloud_folder';

  /// 'false' to leave X-ray files out of the upload. Missing counts as on.
  static const uploadXray = 'upload_xray';

  /// The tests done at a hospital: codes separated by `;`.
  static String siteTests(String site) => 'site_tests_$site';

  /// Serial numbers never to give out again (deleted after export or upload), joined by `;`.
  static String keptUnusedSerials(String idPrefix) => 'kept_unused_serials_$idPrefix';

  /// Set once the PIN has been switched to the 4-digit default (2026-12-23).
  static const defaultPinSet = 'default_pin_set';
}

class SettingsStore {
  SettingsStore(this._db);

  final AppDatabase _db;

  Future<String?> get(String key) async {
    final row = await (_db.select(_db.settings)..where((t) => t.key.equals(key))).getSingleOrNull();
    return row?.value;
  }

  Future<void> set(String key, String value) =>
      _db.into(_db.settings).insertOnConflictUpdate(SettingsCompanion.insert(key: key, value: value));

  Future<void> remove(String key) => (_db.delete(_db.settings)..where((t) => t.key.equals(key))).go();
}
