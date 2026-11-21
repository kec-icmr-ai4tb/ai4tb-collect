import '../db/app_database.dart';
import '../db/audit_repository.dart';
import '../db/settings_store.dart';
import 'cloud_store.dart';
import 'google_account.dart';

/// The admin's cloud upload settings: which Google account, and whether X-rays go too.
/// Every change is logged.
class CloudSettings {
  CloudSettings(this._db, this._account, {DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final CloudAccount _account;
  final DateTime Function() _clock;

  SettingsStore get _settings => SettingsStore(_db);

  /// The connected account's email, or null.
  Future<String?> account() => _settings.get(SettingKeys.cloudAccount);

  Future<bool> includeXray() async => await _settings.get(SettingKeys.uploadXray) != 'false';

  /// Shows Google's sign-in; remembers the chosen account.
  Future<String> connect(AuditStamp by) async {
    by.requireAdmin('connect the cloud account');
    final email = await _account.connect();
    final old = await account();
    await _settings.set(SettingKeys.cloudAccount, email);
    await AuditRepository(_db)
        .add(by.entry(at: _clock(), action: AuditActions.cloudConnected, isTest: false, target: email, oldValue: old));
    return email;
  }

  /// Forgets the account on this phone. Nothing is deleted from the phone or from Drive.
  Future<void> disconnect(AuditStamp by) async {
    by.requireAdmin('disconnect the cloud account');
    final old = await account();
    await _account.disconnect();
    await _settings.remove(SettingKeys.cloudAccount);
    await AuditRepository(_db)
        .add(by.entry(at: _clock(), action: AuditActions.cloudDisconnected, isTest: false, target: old));
  }

  Future<void> setIncludeXray(bool on, AuditStamp by) async {
    by.requireAdmin('change the upload settings');
    final old = await includeXray();
    if (old == on) return;
    await _settings.set(SettingKeys.uploadXray, '$on');
    await AuditRepository(_db).add(
      by.entry(
        at: _clock(),
        action: AuditActions.settingChanged,
        isTest: false,
        target: SettingKeys.uploadXray,
        oldValue: '$old',
        newValue: '$on',
      ),
    );
  }

  /// An access token for the connected account (for [DriveStore]).
  Future<String> token({bool refresh = false}) async {
    final email = await account();
    if (email == null) throw const CloudSignInNeeded('not_connected');
    return _account.token(email, refresh: refresh);
  }
}
