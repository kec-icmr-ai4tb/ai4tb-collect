import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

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
  static const classificationAdded = 'classification_added';
  static const classificationAmended = 'classification_amended';

  static const labActions = {labAdded, labAmended, labSetAside, classificationAdded, classificationAmended};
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
  const AuditStamp({required this.operatorId, required this.deviceId, required this.appVersion, required this.reason});

  factory AuditStamp.of(AppContext context, String reason) => AuditStamp(
    operatorId: context.operatorId,
    deviceId: context.deviceId,
    appVersion: context.appVersion,
    reason: reason,
  );

  final String operatorId;
  final String deviceId;
  final String appVersion;
  final String reason;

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
}
