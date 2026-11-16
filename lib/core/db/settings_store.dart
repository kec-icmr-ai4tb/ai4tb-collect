import 'app_database.dart';

abstract final class SettingKeys {
  static const language = 'language';
  static const siteCode = 'site_code';
  static const deviceId = 'device_id';
  static const deviceRegistered = 'device_registered';

  static String nextSerial(String idPrefix) => 'next_serial_$idPrefix';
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
}
