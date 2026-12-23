import 'dart:math';

import 'package:drift/drift.dart';

import '../auth/pin_hasher.dart';
import '../auth/recovery_code.dart';
import '../auth/roles.dart';
import '../forms/form_definition.dart';
import 'app_database.dart';
import 'audit_repository.dart';
import 'settings_store.dart';

/// Wrong PINs allowed before the first wait.
const freeTries = 5;

/// How long to wait after [failures] wrong PINs in a row: nothing for the first four,
/// then 30 s, doubling with every further wrong PIN, up to 15 minutes.
Duration? lockoutAfter(int failures) {
  if (failures < freeTries) return null;
  final seconds = 30 * pow(2, min(failures - freeTries, 10));
  return Duration(seconds: min(seconds.toInt(), 15 * 60));
}

sealed class PinCheck {
  const PinCheck();
}

class PinOk extends PinCheck {
  const PinOk(this.worker);

  final WorkerRow worker;
}

class PinWrong extends PinCheck {
  const PinWrong(this.triesLeft);

  /// Wrong PINs still allowed before a wait.
  final int triesLeft;
}

class PinLocked extends PinCheck {
  const PinLocked(this.until);

  final DateTime until;
}

/// What the setup wizard collected.
class SetupAnswers {
  const SetupAnswers({
    required this.language,
    required this.siteCode,
    required this.deviceId,
    required this.firstSerial,
    required this.lastSerial,
    required this.adminName,
    required this.adminPin,
    required this.recoveryCode,
    this.siteTests,
  });

  final String language;
  final String siteCode;
  final String deviceId;
  final int firstSerial;
  final int lastSerial;
  final String adminName;
  final String adminPin;
  final String recoveryCode;

  /// The tests done at [siteCode], when chosen in the wizard (null keeps the form's defaults).
  final List<String>? siteTests;
}

/// Staff, PINs, the recovery code and the first-time setup. Every change is logged.
/// Logins and staff changes are never test data, so they are logged with `isTest: false`.
class WorkerRepository {
  WorkerRepository(this._db, {this._hasher = const PinHasher(), DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final PinHasher _hasher;
  final DateTime Function() _clock;

  DateTime _now() => _clock().toUtc();

  SettingsStore get _settings => SettingsStore(_db);

  Future<bool> anyWorkers() async => (await _db.select(_db.workers).get()).isNotEmpty;

  Stream<List<WorkerRow>> watchAll() =>
      (_db.select(_db.workers)..orderBy([(t) => OrderingTerm.asc(t.id)])).watch();

  Future<List<WorkerRow>> all() => (_db.select(_db.workers)..orderBy([(t) => OrderingTerm.asc(t.id)])).get();

  Future<WorkerRow?> worker(String id) => (_db.select(_db.workers)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<String> _nextId() async {
    final count = (await _db.select(_db.workers).get()).length;
    return 'W-${(count + 1).toString().padLeft(2, '0')}';
  }

  Future<void> _log(AuditStamp stamp, String action, {String? target, String? oldValue, String? newValue, String? note}) =>
      AuditRepository(_db).add(
        stamp.entry(at: _now(), action: action, isTest: false, target: target, oldValue: oldValue, newValue: newValue, note: note),
      );

  /// Logs something that happened to the signed-in person (e.g. the app locked itself).
  Future<void> logEvent(AuditStamp stamp, String action) => _log(stamp, action);

  // ------------------------------------------------------------------ setup

  /// Runs once: registers the phone, creates the admin and stores the recovery code.
  /// Test mode starts on. Returns the new admin.
  Future<WorkerRow> completeSetup(SetupAnswers a, {required String deviceIdBefore, required String appVersion}) async {
    if (await anyWorkers()) throw StateError('setup has already been done');
    final pin = await _hasher.hash(a.adminPin);
    final recovery = await _hasher.hash(normalizeRecoveryCode(a.recoveryCode));
    return _db.transaction(() async {
      if (await anyWorkers()) throw StateError('setup has already been done');
      final now = _now();
      final settings = _settings;
      await settings.set(SettingKeys.language, a.language);
      await settings.set(SettingKeys.siteCode, a.siteCode);
      await settings.set(SettingKeys.deviceId, a.deviceId);
      await settings.set(SettingKeys.studyIdFirst, '${a.firstSerial}');
      await settings.set(SettingKeys.studyIdLast, '${a.lastSerial}');
      await settings.set(SettingKeys.testMode, 'true');
      await settings.set(SettingKeys.deviceRegistered, 'true');
      if (a.siteTests case final tests?) {
        await settings.set(SettingKeys.siteTests(a.siteCode), tests.join(AnswerCodes.listSeparator));
      }
      await _storeRecovery(recovery);
      const id = 'W-01';
      final admin = await _db.into(_db.workers).insertReturning(
        WorkersCompanion.insert(
          id: id,
          displayName: a.adminName.trim(),
          role: WorkerRoles.admin,
          pinHash: pin.hash,
          pinSalt: pin.salt,
          pinIterations: pin.iterations,
          createdAt: now,
          createdBy: id,
        ),
      );
      final stamp = AuditStamp(operatorId: id, deviceId: a.deviceId, appVersion: appVersion, reason: null, isAdmin: true);
      await _log(
        stamp,
        AuditActions.deviceRegistered,
        target: a.deviceId,
        oldValue: deviceIdBefore,
        newValue: '${a.siteCode} · ${a.firstSerial}–${a.lastSerial}',
      );
      await _log(stamp, AuditActions.workerAdded, target: id, newValue: admin.displayName, note: WorkerRoles.admin);
      await _log(stamp, AuditActions.testModeOn);
      return admin;
    });
  }

  // ------------------------------------------------------------------ PINs

  /// Checks [pin] for [workerId]. A correct PIN logs a login (or a switch from [previous]);
  /// wrong ones count towards a lockout. A locked person is not checked at all.
  Future<PinCheck> checkPin(String workerId, String pin, AuditStamp device, {String? previous}) async {
    final w = await worker(workerId);
    if (w == null || !w.active) return const PinWrong(0);
    final now = _now();
    if (w.lockedUntil case final until? when until.isAfter(now)) return PinLocked(until);

    final ok = await _hasher.verify(pin, PinHash(hash: w.pinHash, salt: w.pinSalt, iterations: w.pinIterations));
    final stamp = device.as(w.id, isAdmin: w.role == WorkerRoles.admin);
    if (ok) {
      await _db.transaction(() async {
        await (_db.update(_db.workers)..where((t) => t.id.equals(w.id))).write(
          const WorkersCompanion(failedAttempts: Value(0), lockedUntil: Value(null)),
        );
        if (previous != null && previous != w.id) {
          await _log(stamp, AuditActions.switchedPerson, oldValue: previous, newValue: w.id);
        } else {
          await _log(stamp, AuditActions.login);
        }
      });
      return PinOk(w.copyWith(failedAttempts: 0, lockedUntil: const Value(null)));
    }
    return _countFailure(w, stamp);
  }

  Future<PinCheck> _countFailure(WorkerRow w, AuditStamp stamp) => _db.transaction(() async {
    final failures = w.failedAttempts + 1;
    final wait = lockoutAfter(failures);
    final until = wait == null ? null : _now().add(wait);
    await (_db.update(_db.workers)..where((t) => t.id.equals(w.id))).write(
      WorkersCompanion(failedAttempts: Value(failures), lockedUntil: Value(until)),
    );
    await _log(stamp, AuditActions.loginFailed, note: '$failures');
    if (until != null) {
      await _log(stamp, AuditActions.lockedOut, note: '${wait!.inSeconds}');
      return PinLocked(until);
    }
    return PinWrong(freeTries - failures);
  });

  Future<WorkerRow> addWorker({required String name, required String role, required String pin, required AuditStamp by}) async {
    by.requireAdmin('add people');
    if (!WorkerRoles.all.contains(role)) throw ArgumentError.value(role, 'role');
    _checkPinShape(pin, role);
    final hash = await _hasher.hash(pin);
    return _db.transaction(() async {
      final id = await _nextId();
      final row = await _db.into(_db.workers).insertReturning(
        WorkersCompanion.insert(
          id: id,
          displayName: name.trim(),
          role: role,
          pinHash: hash.hash,
          pinSalt: hash.salt,
          pinIterations: hash.iterations,
          createdAt: _now(),
          createdBy: by.operatorId,
        ),
      );
      await _log(by, AuditActions.workerAdded, target: id, newValue: row.displayName, note: role);
      return row;
    });
  }

  /// Nobody is deleted; a deactivated person can no longer sign in.
  Future<void> deactivate(String workerId, AuditStamp by) => _db.transaction(() async {
    by.requireAdmin('deactivate people');
    if (workerId == by.operatorId) throw StateError('you cannot deactivate yourself');
    final w = await worker(workerId);
    if (w == null || !w.active) return;
    if (w.role == WorkerRoles.admin) {
      final admins = await (_db.select(_db.workers)..where((t) => t.role.equals(WorkerRoles.admin) & t.active.equals(true))).get();
      if (admins.length <= 1) throw StateError('the last admin cannot be deactivated');
    }
    await (_db.update(_db.workers)..where((t) => t.id.equals(workerId))).write(
      WorkersCompanion(active: const Value(false), deactivatedAt: Value(_now()), deactivatedBy: Value(by.operatorId)),
    );
    await _log(by, AuditActions.workerDeactivated, target: workerId, newValue: w.displayName);
  });

  /// The admin sets a new PIN for someone who forgot theirs; any lockout is lifted.
  Future<void> resetPin(String workerId, String newPin, AuditStamp by) async {
    by.requireAdmin('reset PINs');
    final w = await worker(workerId);
    if (w == null) throw StateError('no worker $workerId');
    _checkPinShape(newPin, w.role);
    final hash = await _hasher.hash(newPin);
    await _db.transaction(() async {
      await _writePin(workerId, hash);
      await _log(by, AuditActions.pinReset, target: workerId, newValue: w.displayName);
    });
  }

  /// Anyone can change their own PIN by giving the current one.
  Future<PinCheck> changeOwnPin(String currentPin, String newPin, AuditStamp by) async {
    final w = await worker(by.operatorId);
    if (w == null) throw StateError('no worker ${by.operatorId}');
    final now = _now();
    if (w.lockedUntil case final until? when until.isAfter(now)) return PinLocked(until);
    _checkPinShape(newPin, w.role);
    final ok = await _hasher.verify(currentPin, PinHash(hash: w.pinHash, salt: w.pinSalt, iterations: w.pinIterations));
    if (!ok) return _countFailure(w, by);
    final hash = await _hasher.hash(newPin);
    await _db.transaction(() async {
      await _writePin(w.id, hash);
      await _log(by, AuditActions.pinChanged, target: w.id);
    });
    return PinOk(w);
  }

  Future<void> _writePin(String workerId, PinHash hash) =>
      (_db.update(_db.workers)..where((t) => t.id.equals(workerId))).write(
        WorkersCompanion(
          pinHash: Value(hash.hash),
          pinSalt: Value(hash.salt),
          pinIterations: Value(hash.iterations),
          failedAttempts: const Value(0),
          lockedUntil: const Value(null),
        ),
      );

  void _checkPinShape(String pin, String role) {
    if (pin.length != WorkerRoles.pinLength(role) || int.tryParse(pin) == null) {
      throw ArgumentError('a ${WorkerRoles.pinLength(role)}-digit PIN is needed');
    }
  }

  // ------------------------------------------------------------------ recovery code

  Future<void> _storeRecovery(PinHash hash) async {
    final s = _settings;
    await s.set(SettingKeys.recoveryHash, hash.hash);
    await s.set(SettingKeys.recoverySalt, hash.salt);
    await s.set(SettingKeys.recoveryIterations, '${hash.iterations}');
    await s.set(SettingKeys.recoveryFailed, '0');
    await s.remove(SettingKeys.recoveryLockedUntil);
  }

  /// A new recovery code replaces the old one. Returns it, to show once.
  Future<String> renewRecoveryCode(AuditStamp by) async {
    by.requireAdmin('make a new recovery code');
    final code = newRecoveryCode();
    final hash = await _hasher.hash(normalizeRecoveryCode(code));
    await _db.transaction(() async {
      await _storeRecovery(hash);
      await _log(by, AuditActions.recoveryCodeRenewed);
    });
    return code;
  }

  /// Checks the recovery code. Wrong codes count towards a lockout, like PINs.
  Future<PinCheck> checkRecoveryCode(String adminId, String typed, AuditStamp device) async {
    final admin = await worker(adminId);
    if (admin == null || !admin.active || admin.role != WorkerRoles.admin) return const PinWrong(0);
    final s = _settings;
    final lockedUntil = DateTime.tryParse(await s.get(SettingKeys.recoveryLockedUntil) ?? '');
    if (lockedUntil != null && lockedUntil.isAfter(_now())) return PinLocked(lockedUntil);
    final hash = await s.get(SettingKeys.recoveryHash);
    final salt = await s.get(SettingKeys.recoverySalt);
    final iterations = int.tryParse(await s.get(SettingKeys.recoveryIterations) ?? '');
    if (hash == null || salt == null || iterations == null) return const PinWrong(0);
    final ok = await _hasher.verify(normalizeRecoveryCode(typed), PinHash(hash: hash, salt: salt, iterations: iterations));
    if (ok) return PinOk(admin);

    final stamp = device.as(adminId, isAdmin: true);
    return _db.transaction(() async {
      final failures = int.parse(await s.get(SettingKeys.recoveryFailed) ?? '0') + 1;
      await s.set(SettingKeys.recoveryFailed, '$failures');
      final wait = lockoutAfter(failures);
      await _log(stamp, AuditActions.loginFailed, note: 'recovery_code');
      if (wait == null) return PinWrong(freeTries - failures);
      final until = _now().add(wait);
      await s.set(SettingKeys.recoveryLockedUntil, until.toIso8601String());
      await _log(stamp, AuditActions.lockedOut, note: '${wait.inSeconds}');
      return PinLocked(until);
    });
  }

  /// With a correct recovery code: sets a new admin PIN, lifts the lockout and makes a
  /// new recovery code (the used one stops working). Returns the new code, or null if
  /// [typed] is not the current code.
  Future<String?> recover({required String adminId, required String typed, required String newPin, required AuditStamp device}) async {
    final check = await checkRecoveryCode(adminId, typed, device);
    if (check is! PinOk) return null;
    _checkPinShape(newPin, WorkerRoles.admin);
    final pin = await _hasher.hash(newPin);
    final code = newRecoveryCode();
    final recovery = await _hasher.hash(normalizeRecoveryCode(code));
    final stamp = device.as(adminId, isAdmin: true);
    await _db.transaction(() async {
      await _writePin(adminId, pin);
      await _storeRecovery(recovery);
      await _log(stamp, AuditActions.recoveryCodeUsed, target: adminId);
      await _log(stamp, AuditActions.pinChanged, target: adminId);
    });
    return code;
  }
}
