import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../auth/roles.dart';
import '../context/app_context.dart';
import 'app_database.dart';

abstract final class AuditActions {
  static const answerAmended = 'answer_amended';

  /// The value itself is never logged, only that it changed.
  static const identifierAmended = 'identifier_amended';
  static const participantExcluded = 'participant_excluded';
  static const participantIncluded = 'participant_included';
  static const recordingAdded = 'recording_added';
  static const recordingStatus = 'recording_status';
  static const xrayAdded = 'xray_added';
  static const xraySetAside = 'xray_set_aside';
  static const labAdded = 'lab_added';
  static const labAmended = 'lab_amended';
  static const labSetAside = 'lab_set_aside';

  /// A test that wasn't chosen in the visit, added on the lab screen (target = the test code).
  static const labTestAddedLater = 'lab_test_added_later';
  static const labTestAddedSetAside = 'lab_test_added_set_aside';
  static const classificationAdded = 'classification_added';
  static const classificationAmended = 'classification_amended';

  static const labActions = {
    labAdded,
    labAmended,
    labSetAside,
    labTestAddedLater,
    labTestAddedSetAside,
    classificationAdded,
    classificationAmended,
  };

  static const login = 'login';
  static const loginFailed = 'login_failed';
  static const lockedOut = 'locked_out';
  static const autoLocked = 'auto_locked';
  static const switchedPerson = 'switched_person';
  static const workerAdded = 'worker_added';
  static const workerDeactivated = 'worker_deactivated';
  static const pinReset = 'pin_reset';
  static const pinChanged = 'pin_changed';
  static const recoveryCodeUsed = 'recovery_code_used';
  static const recoveryCodeRenewed = 'recovery_code_renewed';
  static const settingChanged = 'setting_changed';
  static const testModeOn = 'test_mode_on';
  static const testModeOff = 'test_mode_off';
  static const testDataDeleted = 'test_data_deleted';

  /// Study ID in [target] (not [studyId], so a new participant given the same ID does not show it),
  /// its dataset ID in old value, visits deleted in new value, files deleted in note.
  static const participantDeleted = 'participant_deleted';
  static const deviceRegistered = 'device_registered';
  static const exportCreated = 'export_created';
  static const cloudConnected = 'cloud_connected';
  static const cloudDisconnected = 'cloud_disconnected';

  /// Target = the cloud folder, new value = files sent, note = why it stopped early (if it did).
  static const uploadDone = 'upload_done';

  /// Logins, PINs and staff changes.
  static const peopleActions = {
    login,
    loginFailed,
    lockedOut,
    autoLocked,
    switchedPerson,
    workerAdded,
    workerDeactivated,
    pinReset,
    pinChanged,
    recoveryCodeUsed,
    recoveryCodeRenewed,
  };

  /// Phone set-up, test mode, exports and uploads.
  static const settingsActions = {
    settingChanged,
    testModeOn,
    testModeOff,
    testDataDeleted,
    participantDeleted,
    deviceRegistered,
    exportCreated,
    cloudConnected,
    cloudDisconnected,
    uploadDone,
  };
}

/// Why a finished visit is being changed. Stored as codes; the text comes from the translation files.
abstract final class AmendReasons {
  static const entryMistake = 'entry_mistake';
  static const newInformation = 'new_information';
  static const checkedRecords = 'checked_records';
  static const recordingNeeded = 'recording_needed';
  static const other = 'other';

  static const all = [entryMistake, newInformation, checkedRecords, recordingNeeded, other];

  /// For lab results and the final classification (no recordings there).
  static const forLabs = [entryMistake, newInformation, checkedRecords, other];
}

/// The "reason" logged when something is entered for the first time (no change, so no real reason).
abstract final class EntryReasons {
  static const firstEntry = 'first_entry';
}

abstract final class ExcludeReasons {
  static const consentWithdrawn = 'consent_withdrawn';
  static const notEligible = 'not_eligible';
  static const duplicate = 'duplicate';
  static const dataProblem = 'data_problem';
  static const other = 'other';

  static const all = [consentWithdrawn, notEligible, duplicate, dataProblem, other];
}

abstract final class IncludeReasons {
  static const excludedByMistake = 'excluded_by_mistake';
  static const other = 'other';

  static const all = [excludedByMistake, other];
}

/// Who is making a change, on which phone, and why. Passed to every write that must be logged.
class AuditStamp {
  const AuditStamp({
    required this.operatorId,
    required this.deviceId,
    required this.appVersion,
    required this.reason,
    this.isAdmin = false,
  });

  factory AuditStamp.of(AppContext context, String? reason) => AuditStamp(
    operatorId: context.operatorId,
    deviceId: context.deviceId,
    appVersion: context.appVersion,
    reason: reason,
    isAdmin: context.isAdmin,
  );

  final String operatorId;
  final String deviceId;
  final String appVersion;
  final String? reason;

  /// Whether the person making the change is an admin (checked by protected repository methods).
  final bool isAdmin;

  AuditStamp as(String workerId, {bool isAdmin = false}) =>
      AuditStamp(operatorId: workerId, deviceId: deviceId, appVersion: appVersion, reason: reason, isAdmin: isAdmin);

  /// Throws [NotAllowed] unless the person is an admin.
  void requireAdmin(String what) {
    if (!isAdmin) throw NotAllowed(what);
  }

  AuditLogCompanion entry({
    required DateTime at,
    required String action,
    required bool isTest,
    String? studyId,
    String? visitId,
    String? target,
    String? oldValue,
    String? newValue,
    String? note,
    String? formVersion,
  }) => AuditLogCompanion.insert(
    id: const Uuid().v4(),
    at: at.toUtc(),
    action: action,
    studyId: Value(studyId),
    visitId: Value(visitId),
    target: Value(target),
    oldValue: Value(oldValue),
    newValue: Value(newValue),
    note: Value(note),
    reason: Value(reason),
    formVersion: Value(formVersion),
    operatorId: operatorId,
    deviceId: deviceId,
    appVersion: appVersion,
    isTest: isTest,
  );
}

class AuditRepository {
  AuditRepository(this._db);

  final AppDatabase _db;

  Future<void> add(AuditLogCompanion entry) => _db.into(_db.auditLog).insert(entry);

  /// Everything logged for a participant (or for a visit that has no study ID), newest first.
  Stream<List<AuditRow>> watchFor({required String visitId, String? studyId}) =>
      (_db.select(_db.auditLog)
            ..where((t) => studyId == null ? t.visitId.equals(visitId) : t.visitId.equals(visitId) | t.studyId.equals(studyId))
            ..orderBy([(t) => OrderingTerm.desc(t.at)]))
          .watch();

  Future<List<AuditRow>> forVisit(String visitId) =>
      (_db.select(_db.auditLog)
            ..where((t) => t.visitId.equals(visitId))
            ..orderBy([(t) => OrderingTerm.asc(t.at)]))
          .get();

  /// The whole activity log (admin), newest first, optionally only [actions] or only
  /// entries that are not in [notActions].
  Future<List<AuditRow>> all({Set<String>? actions, Set<String>? notActions, int limit = 500}) =>
      (_db.select(_db.auditLog)
            ..where((t) {
              if (actions != null) return t.action.isIn(actions);
              if (notActions != null) return t.action.isNotIn(notActions);
              return const Constant(true);
            })
            ..orderBy([(t) => OrderingTerm.desc(t.at)])
            ..limit(limit))
          .get();
}
