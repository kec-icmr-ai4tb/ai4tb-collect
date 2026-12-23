import 'package:drift/drift.dart';

import '../context/app_context.dart';
import '../forms/form_definition.dart';
import 'app_database.dart';
import 'audit_repository.dart';
import 'settings_store.dart';
import 'visit_repository.dart';

/// The study sites (APP_BRIEF §2, §9). The codes start every real study ID.
const siteCodes = ['HUB', 'OTY', 'CHN'];

/// What Settings → This phone shows.
class PhoneSettings {
  const PhoneSettings({
    required this.siteCode,
    required this.deviceId,
    required this.range,
    required this.nextStudyId,
    required this.testMode,
    required this.registered,
  });

  final String siteCode;
  final String deviceId;
  final StudyIdRange range;

  /// The study ID the next real participant will get (null when the range is used up).
  final String? nextStudyId;
  final bool testMode;
  final bool registered;
}

class InvalidSetting implements Exception {
  const InvalidSetting(this.message);

  final String message;

  @override
  String toString() => 'InvalidSetting: $message';
}

/// The admin's changes to this phone's set-up. Each one is logged as old → new.
class PhoneSettingsRepository {
  PhoneSettingsRepository(this._db, {DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _clock;

  SettingsStore get _settings => SettingsStore(_db);

  Future<PhoneSettings> load() async {
    final s = _settings;
    final site = await s.get(SettingKeys.siteCode) ?? defaultSiteCode;
    final range = await studyIdRange(s);
    final next = await nextRealSerial(site, range);
    return PhoneSettings(
      siteCode: site,
      deviceId: await s.get(SettingKeys.deviceId) ?? '',
      range: range,
      nextStudyId: next == null ? null : '$site-${next.toString().padLeft(4, '0')}',
      testMode: await s.get(SettingKeys.testMode) != 'false',
      registered: await s.get(SettingKeys.deviceRegistered) == 'true',
    );
  }

  /// The serial the next real study ID at [site] will use, worked out the same way as
  /// [VisitRepository.assignStudyId]; null when the range is used up.
  Future<int?> nextRealSerial(String site, StudyIdRange range) async {
    var serial = int.tryParse(await _settings.get(SettingKeys.nextSerial(site)) ?? '') ?? range.first;
    if (serial < range.first) serial = range.first;
    final maxSerial = _db.participants.serial.max();
    final highest = await (_db.selectOnly(_db.participants)
          ..addColumns([maxSerial])
          ..where(_db.participants.siteCode.equals(site) & _db.participants.isTest.equals(false)))
        .map((r) => r.read(maxSerial))
        .getSingle();
    if (highest != null && highest >= serial) serial = highest + 1;
    return serial > range.last ? null : serial;
  }

  /// The tests done at [site] (codes of the visit form's tests question), or null when the admin
  /// has not chosen them yet; the form's defaults for the site are used then.
  Future<Set<String>?> siteTests(String site) async {
    final stored = await _settings.get(SettingKeys.siteTests(site));
    return stored == null ? null : splitCodes(stored).toSet();
  }

  /// [codes] in the form's order. Admin only, logged as old → new.
  Future<void> changeSiteTests(String site, List<String> codes, AuditStamp by) async {
    if (!siteCodes.contains(site)) throw InvalidSetting('unknown site $site');
    return _change(by, SettingKeys.siteTests(site), codes.join(AnswerCodes.listSeparator));
  }

  /// "Working at": the hospital the phone is used at now. Any staff member may change it; logged.
  Future<void> changeWorkingSite(String site, AuditStamp by) async {
    if (!siteCodes.contains(site)) throw InvalidSetting('unknown site $site');
    return _change(by, SettingKeys.siteCode, site, adminOnly: false);
  }

  Future<void> _change(AuditStamp by, String key, String value, {String? label, bool adminOnly = true}) => _db.transaction(() async {
    if (adminOnly) by.requireAdmin('change the phone set-up');
    final old = await _settings.get(key);
    if (old == value) return;
    await _settings.set(key, value);
    await AuditRepository(_db).add(
      by.entry(at: _clock(), action: AuditActions.settingChanged, isTest: false, target: label ?? key, oldValue: old, newValue: value),
    );
  });

  Future<void> changeSite(String site, AuditStamp by) async {
    if (!siteCodes.contains(site)) throw InvalidSetting('unknown site $site');
    return _change(by, SettingKeys.siteCode, site);
  }

  Future<void> changeDeviceId(String deviceId, AuditStamp by) async {
    final id = deviceId.trim();
    if (!validDeviceId(id)) throw InvalidSetting('device ID: 2–20 letters, digits or dashes');
    return _change(by, SettingKeys.deviceId, id);
  }

  Future<void> changeRange(int first, int last, AuditStamp by) async {
    if (!validRange(first, last)) throw InvalidSetting('range: 1 ≤ first ≤ last ≤ 9999');
    await _db.transaction(() async {
      await _change(by, SettingKeys.studyIdFirst, '$first');
      await _change(by, SettingKeys.studyIdLast, '$last');
    });
  }

  Future<void> setTestMode(bool on, AuditStamp by) => _db.transaction(() async {
    by.requireAdmin('turn test mode on or off');
    final wasOn = await _settings.get(SettingKeys.testMode) != 'false';
    if (wasOn == on) return;
    await _settings.set(SettingKeys.testMode, '$on');
    await AuditRepository(_db).add(
      by.entry(at: _clock(), action: on ? AuditActions.testModeOn : AuditActions.testModeOff, isTest: false),
    );
  });
}

bool validDeviceId(String id) => RegExp(r'^[A-Za-z0-9-]{2,20}$').hasMatch(id.trim());

bool validRange(int first, int last) => first >= 1 && last >= first && last <= 9999;
