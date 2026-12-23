import 'package:drift/drift.dart';

import 'app_database.dart';
import 'audit_repository.dart';
import 'visit_repository.dart';

/// One answer changed on a finished visit.
class AnswerChange {
  const AnswerChange({
    required this.key,
    required this.oldValue,
    required this.newValue,
    this.isIdentifier = false,
    this.isCohort = false,
    this.mustBeUnique = false,
  });

  final String key;
  final String? oldValue;
  final String? newValue;

  /// Saved in the protected identifiers table; the values are not logged.
  final bool isIdentifier;
  final bool isCohort;

  /// The same value may not be used by another participant of the same site (the hospital ID).
  final bool mustBeUnique;
}

class NotAmendable implements Exception {
  const NotAmendable(this.message);

  final String message;

  @override
  String toString() => 'NotAmendable: $message';
}

/// Changes to finished visits and participants. Every change is written to the audit log
/// in the same transaction, so a change cannot happen without its log entry.
class AmendRepository {
  AmendRepository(this._db, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now,
      _visits = VisitRepository(_db, clock: clock);

  final AppDatabase _db;
  final DateTime Function() _clock;
  final VisitRepository _visits;

  DateTime _now() => _clock().toUtc();

  Future<void> amendAnswers({
    required String visitId,
    required String formVersion,
    required List<AnswerChange> changes,
    required AuditStamp stamp,
  }) => _db.transaction(() async {
    final visit = await _visits.visit(visitId);
    if (visit == null || visit.status != VisitStatus.completed) throw const NotAmendable('only finished visits are amended');
    final studyId = visit.studyId!;
    final audit = AuditRepository(_db);

    for (final c in changes) {
      if (c.oldValue == c.newValue) continue;
      if (c.mustBeUnique && c.newValue != null) {
        final participant = await _visits.participant(studyId);
        final used = await _visits.findByIdentifier(c.key, c.newValue!, siteCode: participant?.siteCode, isTest: visit.isTest);
        final other = used.where((id) => id != studyId).firstOrNull;
        if (other != null) throw AlreadyRegistered(other);
      }
      if (c.isIdentifier) {
        await _visits.saveIdentifier(visitId: visitId, studyId: studyId, key: c.key, value: c.newValue);
      } else {
        await _visits.saveAnswer(visitId: visitId, key: c.key, value: c.newValue, formVersion: formVersion, savedBy: stamp.operatorId);
      }
      if (c.isCohort) await _visits.updateCohort(studyId, c.newValue);
      await audit.add(
        stamp.entry(
          at: _now(),
          action: c.isIdentifier ? AuditActions.identifierAmended : AuditActions.answerAmended,
          isTest: visit.isTest,
          studyId: studyId,
          visitId: visitId,
          target: c.key,
          oldValue: c.isIdentifier ? null : c.oldValue,
          newValue: c.isIdentifier ? null : c.newValue,
          note: c.isIdentifier ? (c.oldValue == null ? 'added' : (c.newValue == null ? 'removed' : 'changed')) : null,
          formVersion: formVersion,
        ),
      );
    }
  });

  /// Sets the participant aside from the dataset. [stamp]'s reason says why. Nothing is deleted.
  Future<void> exclude(String studyId, AuditStamp stamp) => _setExcluded(studyId, true, stamp);

  Future<void> include(String studyId, AuditStamp stamp) => _setExcluded(studyId, false, stamp);

  Future<void> _setExcluded(String studyId, bool excluded, AuditStamp stamp) => _db.transaction(() async {
    stamp.requireAdmin(excluded ? 'exclude participants' : 'include participants again');
    final participant = await _visits.participant(studyId);
    if (participant == null) throw NotAmendable('no participant $studyId');
    if (participant.excluded == excluded) return;
    final now = _now();
    await (_db.update(_db.participants)..where((t) => t.studyId.equals(studyId))).write(
      ParticipantsCompanion(
        excluded: Value(excluded),
        excludedReason: Value(excluded ? stamp.reason : null),
        excludedAt: Value(excluded ? now : null),
        excludedBy: Value(excluded ? stamp.operatorId : null),
      ),
    );
    await AuditRepository(_db).add(
      stamp.entry(
        at: now,
        action: excluded ? AuditActions.participantExcluded : AuditActions.participantIncluded,
        isTest: participant.isTest,
        studyId: studyId,
        oldValue: excluded ? 'included' : 'excluded',
        newValue: excluded ? 'excluded' : 'included',
        note: excluded ? null : participant.excludedReason,
      ),
    );
  });
}
