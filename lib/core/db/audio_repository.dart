import 'package:drift/drift.dart';

import 'app_database.dart';
import 'audit_repository.dart';

abstract final class AttemptType {
  static const ambient = 'ambient';
  static const solicited = 'solicited';
}

abstract final class AttemptStatus {
  /// Recorded, waiting for the worker to accept it or record again.
  static const pending = 'pending';
  static const accepted = 'accepted';

  /// Used even though the check failed, after the maximum attempts, with a reason.
  static const acceptedFlagged = 'accepted_flagged';
  static const rejected = 'rejected';

  static const used = {accepted, acceptedFlagged};
}

/// Why a recording was set aside. Stored as codes; the text comes from the translation files.
abstract final class RejectReasons {
  /// A newer quiet-room sample was recorded.
  static const reRecorded = 're_recorded';

  /// Another cough recording was accepted instead.
  static const replaced = 'replaced';

  /// The worker chose "Record again" on a recording that passed the check.
  static const workerRetry = 'worker_retry';
}

class AudioRepository {
  AudioRepository(this._db, {DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _clock;

  DateTime _now() => _clock().toUtc();

  Stream<List<AudioAttemptRow>> watchForVisit(String visitId) => _forVisit(visitId).watch();

  Future<List<AudioAttemptRow>> forVisit(String visitId) => _forVisit(visitId).get();

  SimpleSelectStatement<$AudioAttemptsTable, AudioAttemptRow> _forVisit(String visitId) =>
      _db.select(_db.audioAttempts)
        ..where((t) => t.visitId.equals(visitId))
        ..orderBy([(t) => OrderingTerm.asc(t.recordedAt)]);

  Future<AudioAttemptRow?> attempt(String id) =>
      (_db.select(_db.audioAttempts)..where((t) => t.id.equals(id))).getSingleOrNull();

  /// Saves a new quiet-room sample. It becomes the one in use; earlier ones are set aside.
  /// [audit] is given when the visit is already finished, so every change is logged.
  Future<void> addAmbient(AudioAttemptsCompanion row, {AuditStamp? audit}) => _db.transaction(() async {
    for (final old in await _withStatus(row.visitId.value, AttemptType.ambient, AttemptStatus.used)) {
      await _setStatus(old, AttemptStatus.rejected, RejectReasons.reRecorded, audit);
    }
    await _insert(row.copyWith(status: const Value(AttemptStatus.accepted)), audit);
  });

  /// Saves a new cough recording, waiting for the worker's decision. Any earlier
  /// recording still waiting is set aside with its check result as the reason.
  Future<void> addCough(AudioAttemptsCompanion row, {AuditStamp? audit}) => _db.transaction(() async {
    for (final old in await _withStatus(row.visitId.value, AttemptType.solicited, {AttemptStatus.pending})) {
      await _setStatus(old, AttemptStatus.rejected, _rejectReason(old), audit);
    }
    await _insert(row.copyWith(status: const Value(AttemptStatus.pending)), audit);
  });

  /// Uses this cough recording. Any other one in use is set aside.
  Future<void> accept(String id, {String? flaggedReason, AuditStamp? audit}) => _db.transaction(() async {
    final row = await (_db.select(_db.audioAttempts)..where((t) => t.id.equals(id))).getSingle();
    for (final other in await _withStatus(row.visitId, AttemptType.solicited, AttemptStatus.used)) {
      if (other.id != id) await _setStatus(other, AttemptStatus.rejected, RejectReasons.replaced, audit);
    }
    await _setStatus(
      row,
      flaggedReason == null ? AttemptStatus.accepted : AttemptStatus.acceptedFlagged,
      flaggedReason,
      audit,
    );
  });

  /// "Record again": the recording is kept, marked rejected, with the problems found as the reason.
  Future<void> reject(String id, {AuditStamp? audit}) => _db.transaction(() async {
    final row = await (_db.select(_db.audioAttempts)..where((t) => t.id.equals(id))).getSingle();
    await _setStatus(row, AttemptStatus.rejected, _rejectReason(row), audit);
  });

  /// Permanently removes a test recording's row. Real recordings are never deleted.
  Future<void> deleteTestAttempt(String id) async {
    final row = await (_db.select(_db.audioAttempts)..where((t) => t.id.equals(id))).getSingle();
    if (!row.isTest) throw StateError('Only test recordings can be deleted');
    await (_db.delete(_db.audioAttempts)..where((t) => t.id.equals(id))).go();
  }

  static String _rejectReason(AudioAttemptRow row) {
    final flags = row.qualityFlags;
    if (row.status == AttemptStatus.pending && flags != null && flags.isNotEmpty) return flags;
    return RejectReasons.workerRetry;
  }

  Future<List<AudioAttemptRow>> _withStatus(String visitId, String type, Set<String> statuses) =>
      (_db.select(_db.audioAttempts)
            ..where((t) => t.visitId.equals(visitId) & t.type.equals(type) & t.status.isIn(statuses)))
          .get();

  Future<void> _insert(AudioAttemptsCompanion row, AuditStamp? audit) async {
    await _db.into(_db.audioAttempts).insert(row);
    if (audit == null) return;
    await _db.into(_db.auditLog).insert(
      audit.entry(
        at: _now(),
        action: AuditActions.recordingAdded,
        isTest: row.isTest.value,
        studyId: row.studyId.value,
        visitId: row.visitId.value,
        target: row.fileName.value,
        newValue: row.status.value,
        note: row.type.value,
        formVersion: row.formVersion.value,
      ),
    );
  }

  Future<void> _setStatus(AudioAttemptRow row, String status, String? reason, AuditStamp? audit) async {
    final now = _now();
    await (_db.update(_db.audioAttempts)..where((t) => t.id.equals(row.id))).write(
      AudioAttemptsCompanion(status: Value(status), statusReason: Value(reason), statusChangedAt: Value(now)),
    );
    if (audit == null) return;
    await _db.into(_db.auditLog).insert(
      audit.entry(
        at: now,
        action: AuditActions.recordingStatus,
        isTest: row.isTest,
        studyId: row.studyId,
        visitId: row.visitId,
        target: row.fileName,
        oldValue: row.status,
        newValue: status,
        note: reason,
      ),
    );
  }
}
