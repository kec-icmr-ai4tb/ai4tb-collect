import 'package:drift/drift.dart';

import 'app_database.dart';
import 'audio_repository.dart';
import 'audit_repository.dart';
import 'lab_repository.dart';
import 'visit_repository.dart';
import 'xray_repository.dart';

/// One line in the records list.
class RecordSummary {
  const RecordSummary({
    required this.visit,
    required this.participant,
    required this.cough,
    required this.xrayCount,
    required this.amendments,
    this.labTests = 0,
    this.classified = false,
  });

  final VisitRow visit;
  final ParticipantRow? participant;

  /// The cough recording in use, if any.
  final AudioAttemptRow? cough;
  final int xrayCount;

  /// Answers changed after the visit was finished.
  final int amendments;

  /// Lab tests in use for this participant.
  final int labTests;

  /// A final classification has been entered.
  final bool classified;

  bool get excluded => participant?.excluded ?? false;

  /// Finished, still in the dataset, and waiting for the final classification.
  bool get labPending => visit.status == VisitStatus.completed && !excluded && !classified;
}

class RecordsRepository {
  RecordsRepository(this._db);

  final AppDatabase _db;

  /// Every visit, newest first, updated whenever anything in it changes. [finalKey]: the
  /// final classification question (a participant is classified once it has an answer).
  Stream<List<RecordSummary>> watchAll({String? finalKey}) async* {
    yield await all(finalKey: finalKey);
    final tables = <ResultSetImplementation>[
      _db.visits,
      _db.participants,
      _db.audioAttempts,
      _db.xrayFiles,
      _db.auditLog,
      _db.labResults,
      _db.finalClassifications,
    ];
    await for (final _ in _db.tableUpdates(TableUpdateQuery.onAllTables(tables))) {
      yield await all(finalKey: finalKey);
    }
  }

  Future<List<RecordSummary>> all({String? finalKey}) async {
    final rows =
        await (_db.select(_db.visits).join([
              leftOuterJoin(_db.participants, _db.participants.studyId.equalsExp(_db.visits.studyId)),
            ])..orderBy([OrderingTerm.desc(_db.visits.createdAt)]))
            .get();

    final coughs = <String, AudioAttemptRow>{};
    final used = await (_db.select(_db.audioAttempts)
          ..where((t) => t.type.equals(AttemptType.solicited) & t.status.isIn(AttemptStatus.used))
          ..orderBy([(t) => OrderingTerm.asc(t.recordedAt)]))
        .get();
    for (final a in used) {
      coughs[a.visitId] = a;
    }

    final xrayCount = _db.xrayFiles.id.count();
    final xrays = {
      for (final r in await (_db.selectOnly(_db.xrayFiles)
            ..addColumns([_db.xrayFiles.visitId, xrayCount])
            ..where(_db.xrayFiles.status.equals(XrayStatus.kept))
            ..groupBy([_db.xrayFiles.visitId]))
          .get())
        r.read(_db.xrayFiles.visitId)!: r.read(xrayCount) ?? 0,
    };

    final auditCount = _db.auditLog.id.count();
    final amendments = {
      for (final r in await (_db.selectOnly(_db.auditLog)
            ..addColumns([_db.auditLog.visitId, auditCount])
            ..where(
              _db.auditLog.visitId.isNotNull() &
                  _db.auditLog.action.isIn([AuditActions.answerAmended, AuditActions.identifierAmended]),
            )
            ..groupBy([_db.auditLog.visitId]))
          .get())
        r.read(_db.auditLog.visitId)!: r.read(auditCount) ?? 0,
    };

    final labCount = _db.labResults.id.count();
    final labs = {
      for (final r in await (_db.selectOnly(_db.labResults)
            ..addColumns([_db.labResults.studyId, labCount])
            ..where(_db.labResults.status.equals(LabStatus.kept))
            ..groupBy([_db.labResults.studyId]))
          .get())
        r.read(_db.labResults.studyId)!: r.read(labCount) ?? 0,
    };
    final classified = {
      for (final c in await _db.select(_db.finalClassifications).get())
        if (hasFinalAnswer(c, finalKey)) c.studyId,
    };

    return [
      for (final row in rows)
        () {
          final visit = row.readTable(_db.visits);
          return RecordSummary(
            visit: visit,
            participant: row.readTableOrNull(_db.participants),
            cough: coughs[visit.id],
            xrayCount: xrays[visit.id] ?? 0,
            amendments: amendments[visit.id] ?? 0,
            labTests: labs[visit.studyId] ?? 0,
            classified: classified.contains(visit.studyId),
          );
        }(),
    ];
  }

  Stream<ParticipantRow?> watchParticipant(String studyId) =>
      (_db.select(_db.participants)..where((t) => t.studyId.equals(studyId))).watchSingleOrNull();
}
