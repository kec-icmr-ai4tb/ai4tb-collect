import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'amend_repository.dart';
import 'app_database.dart';
import 'audit_repository.dart';
import 'visit_repository.dart';

abstract final class LabStatus {
  static const kept = 'kept';

  /// Set aside: entered by mistake. The row is kept.
  static const rejected = 'rejected';
}

abstract final class LabSetAsideReasons {
  static const wrongParticipant = 'wrong_participant';
  static const enteredTwice = 'lab_entered_twice';
  static const other = 'other';

  static const all = [wrongParticipant, enteredTwice, other];
}

Map<String, String?> decodeAnswers(String json) => (jsonDecode(json) as Map<String, Object?>).cast<String, String?>();

/// A participant whose visit is finished, with what has been entered since.
class FollowUpSummary {
  const FollowUpSummary({
    required this.participant,
    required this.visit,
    required this.tests,
    required this.classification,
  });

  final ParticipantRow participant;

  /// The finished visit.
  final VisitRow visit;

  /// Lab tests in use (not set aside).
  final List<LabResultRow> tests;
  final ClassificationRow? classification;

  /// A final classification has been entered; until then lab results are "pending".
  bool get classified => classification != null;
}

/// Lab tests and the final classification, entered after the visit is finished.
/// Every save is written to the audit log in the same transaction.
class LabRepository {
  LabRepository(this._db, {DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _clock;

  DateTime _now() => _clock().toUtc();

  Future<List<LabResultRow>> tests(String studyId) =>
      (_db.select(_db.labResults)
            ..where((t) => t.studyId.equals(studyId))
            ..orderBy([(t) => OrderingTerm.asc(t.testNumber)]))
          .get();

  Stream<List<LabResultRow>> watchTests(String studyId) =>
      (_db.select(_db.labResults)
            ..where((t) => t.studyId.equals(studyId))
            ..orderBy([(t) => OrderingTerm.asc(t.testNumber)]))
          .watch();

  Future<LabResultRow?> test(String id) =>
      (_db.select(_db.labResults)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<ClassificationRow?> classification(String studyId) =>
      (_db.select(_db.finalClassifications)..where((t) => t.studyId.equals(studyId))).getSingleOrNull();

  Stream<ClassificationRow?> watchClassification(String studyId) =>
      (_db.select(_db.finalClassifications)..where((t) => t.studyId.equals(studyId))).watchSingleOrNull();

  Future<ParticipantRow> _finishedParticipant(String studyId) async {
    final participant =
        await (_db.select(_db.participants)..where((t) => t.studyId.equals(studyId))).getSingleOrNull();
    if (participant == null) throw NotAmendable('no participant $studyId');
    final finished = await (_db.select(_db.visits)
          ..where((t) => t.studyId.equals(studyId) & t.status.equals(VisitStatus.completed)))
        .get();
    if (finished.isEmpty) throw NotAmendable('the visit of $studyId is not finished');
    return participant;
  }

  /// Adds a lab test. [summaryKey] is the question whose answer names the test (for the log).
  Future<LabResultRow> addTest({
    required String studyId,
    required String formId,
    required String formVersion,
    required Map<String, String?> values,
    required String summaryKey,
    required AuditStamp stamp,
  }) => _db.transaction(() async {
    final participant = await _finishedParticipant(studyId);
    final highest = _db.labResults.testNumber.max();
    final last = await (_db.selectOnly(_db.labResults)
          ..addColumns([highest])
          ..where(_db.labResults.studyId.equals(studyId)))
        .map((r) => r.read(highest))
        .getSingle();
    final number = (last ?? 0) + 1;
    final now = _now();
    final row = await _db.into(_db.labResults).insertReturning(
      LabResultsCompanion.insert(
        id: const Uuid().v4(),
        studyId: studyId,
        testNumber: number,
        formId: formId,
        formVersion: formVersion,
        answers: jsonEncode(_clean(values)),
        status: LabStatus.kept,
        createdAt: now,
        createdBy: stamp.operatorId,
        updatedAt: now,
        deviceId: stamp.deviceId,
        appVersion: stamp.appVersion,
        isTest: participant.isTest,
      ),
    );
    await AuditRepository(_db).add(
      stamp.entry(
        at: now,
        action: AuditActions.labAdded,
        isTest: participant.isTest,
        studyId: studyId,
        target: summaryKey,
        newValue: values[summaryKey],
        note: '$number',
        formVersion: formVersion,
      ),
    );
    return row;
  });

  /// Saves new answers for a lab test. Each changed answer is logged with old → new.
  Future<void> updateTest({
    required String id,
    required String formVersion,
    required Map<String, String?> values,
    required AuditStamp stamp,
  }) => _db.transaction(() async {
    final row = await test(id);
    if (row == null) throw NotAmendable('no lab test $id');
    if (row.status != LabStatus.kept) throw const NotAmendable('a set-aside lab test cannot be changed');
    final changes = diffAnswers(decodeAnswers(row.answers), values);
    if (changes.isEmpty) return;
    final now = _now();
    await (_db.update(_db.labResults)..where((t) => t.id.equals(id))).write(
      LabResultsCompanion(
        answers: Value(jsonEncode(_clean(values))),
        formVersion: Value(formVersion),
        updatedAt: Value(now),
      ),
    );
    final audit = AuditRepository(_db);
    for (final c in changes) {
      await audit.add(
        stamp.entry(
          at: now,
          action: AuditActions.labAmended,
          isTest: row.isTest,
          studyId: row.studyId,
          target: c.key,
          oldValue: c.oldValue,
          newValue: c.newValue,
          note: '${row.testNumber}',
          formVersion: formVersion,
        ),
      );
    }
  });

  /// Sets a lab test aside (entered by mistake). [stamp]'s reason says why. Nothing is deleted.
  Future<void> setAsideTest(String id, AuditStamp stamp) => _db.transaction(() async {
    final row = await test(id);
    if (row == null || row.status == LabStatus.rejected) return;
    final now = _now();
    await (_db.update(_db.labResults)..where((t) => t.id.equals(id))).write(
      LabResultsCompanion(
        status: const Value(LabStatus.rejected),
        statusReason: Value(stamp.reason),
        statusChangedAt: Value(now),
        updatedAt: Value(now),
      ),
    );
    await AuditRepository(_db).add(
      stamp.entry(
        at: now,
        action: AuditActions.labSetAside,
        isTest: row.isTest,
        studyId: row.studyId,
        oldValue: LabStatus.kept,
        newValue: LabStatus.rejected,
        note: '${row.testNumber}',
        formVersion: row.formVersion,
      ),
    );
  });

  /// Enters the X-ray reading and final classification, or changes them (each change logged).
  Future<void> saveClassification({
    required String studyId,
    required String formId,
    required String formVersion,
    required Map<String, String?> values,
    required String summaryKey,
    required AuditStamp stamp,
  }) => _db.transaction(() async {
    final participant = await _finishedParticipant(studyId);
    final existing = await classification(studyId);
    final now = _now();
    final audit = AuditRepository(_db);
    if (existing == null) {
      await _db.into(_db.finalClassifications).insert(
        FinalClassificationsCompanion.insert(
          studyId: studyId,
          formId: formId,
          formVersion: formVersion,
          answers: jsonEncode(_clean(values)),
          createdAt: now,
          createdBy: stamp.operatorId,
          updatedAt: now,
          updatedBy: stamp.operatorId,
          deviceId: stamp.deviceId,
          appVersion: stamp.appVersion,
          isTest: participant.isTest,
        ),
      );
      await audit.add(
        stamp.entry(
          at: now,
          action: AuditActions.classificationAdded,
          isTest: participant.isTest,
          studyId: studyId,
          target: summaryKey,
          newValue: values[summaryKey],
          formVersion: formVersion,
        ),
      );
      return;
    }
    final changes = diffAnswers(decodeAnswers(existing.answers), values);
    if (changes.isEmpty) return;
    await (_db.update(_db.finalClassifications)..where((t) => t.studyId.equals(studyId))).write(
      FinalClassificationsCompanion(
        answers: Value(jsonEncode(_clean(values))),
        formVersion: Value(formVersion),
        updatedAt: Value(now),
        updatedBy: Value(stamp.operatorId),
        deviceId: Value(stamp.deviceId),
        appVersion: Value(stamp.appVersion),
      ),
    );
    for (final c in changes) {
      await audit.add(
        stamp.entry(
          at: now,
          action: AuditActions.classificationAmended,
          isTest: participant.isTest,
          studyId: studyId,
          target: c.key,
          oldValue: c.oldValue,
          newValue: c.newValue,
          formVersion: formVersion,
        ),
      );
    }
  });

  /// Everyone whose visit is finished, newest first, with their lab tests and classification.
  Future<List<FollowUpSummary>> followUps() async {
    final rows =
        await (_db.select(_db.visits).join([
                innerJoin(_db.participants, _db.participants.studyId.equalsExp(_db.visits.studyId)),
              ])
              ..where(_db.visits.status.equals(VisitStatus.completed))
              ..orderBy([OrderingTerm.desc(_db.visits.completedAt)]))
            .get();
    final tests = <String, List<LabResultRow>>{};
    for (final t in await (_db.select(_db.labResults)
          ..where((t) => t.status.equals(LabStatus.kept))
          ..orderBy([(t) => OrderingTerm.asc(t.testNumber)]))
        .get()) {
      (tests[t.studyId] ??= []).add(t);
    }
    final classified = {for (final c in await _db.select(_db.finalClassifications).get()) c.studyId: c};

    final seen = <String>{};
    return [
      for (final row in rows)
        if (seen.add(row.readTable(_db.participants).studyId))
          () {
            final participant = row.readTable(_db.participants);
            return FollowUpSummary(
              participant: participant,
              visit: row.readTable(_db.visits),
              tests: tests[participant.studyId] ?? const [],
              classification: classified[participant.studyId],
            );
          }(),
    ];
  }

  Stream<List<FollowUpSummary>> watchFollowUps() async* {
    yield await followUps();
    final tables = <ResultSetImplementation>[_db.visits, _db.participants, _db.labResults, _db.finalClassifications];
    await for (final _ in _db.tableUpdates(TableUpdateQuery.onAllTables(tables))) {
      yield await followUps();
    }
  }

  /// Participants (not excluded) with a finished visit and no final classification yet.
  Stream<int> watchPendingCount() =>
      watchFollowUps().map((list) => list.where((f) => !f.classified && !f.participant.excluded).length);

  static Map<String, String?> _clean(Map<String, String?> values) => {
    for (final e in values.entries)
      if (e.value != null) e.key: e.value,
  };
}

/// What changed between two sets of answers (keys missing on one side count as empty).
List<AnswerChange> diffAnswers(Map<String, String?> before, Map<String, String?> after) => [
  for (final key in {...before.keys, ...after.keys})
    if (before[key] != after[key]) AnswerChange(key: key, oldValue: before[key], newValue: after[key]),
];
