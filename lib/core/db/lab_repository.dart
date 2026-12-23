import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../forms/form_definition.dart';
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

/// The final classification has an answer to [finalKey] (the X-ray reading alone does not count).
/// Without a key, any saved row counts.
bool hasFinalAnswer(ClassificationRow? row, String? finalKey) {
  if (row == null) return false;
  if (finalKey == null) return true;
  final value = decodeAnswers(row.answers)[finalKey];
  return value != null && value.isNotEmpty && !AnswerCodes.reserved.contains(value);
}

/// A participant whose visit is finished, with what has been entered since.
class FollowUpSummary {
  const FollowUpSummary({
    required this.participant,
    required this.visit,
    required this.tests,
    required this.classification,
    this.planned,
    this.added = const [],
    this.finalKey,
  });

  final ParticipantRow participant;

  /// The finished visit.
  final VisitRow visit;

  /// Lab tests in use (not set aside).
  final List<LabResultRow> tests;
  final ClassificationRow? classification;

  /// The tests chosen in the visit, as stored (codes separated by `;`).
  final String? planned;

  /// Tests added after the visit (not set aside).
  final List<AddedTestRow> added;
  final String? finalKey;

  /// A final classification has been entered; until then lab results are "pending".
  bool get classified => hasFinalAnswer(classification, finalKey);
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

  Future<List<AddedTestRow>> addedTests(String studyId) =>
      (_db.select(_db.labTestsAdded)
            ..where((t) => t.studyId.equals(studyId))
            ..orderBy([(t) => OrderingTerm.asc(t.addedAt)]))
          .get();

  Stream<List<AddedTestRow>> watchAddedTests(String studyId) =>
      (_db.select(_db.labTestsAdded)
            ..where((t) => t.studyId.equals(studyId))
            ..orderBy([(t) => OrderingTerm.asc(t.addedAt)]))
          .watch();

  /// A test that wasn't chosen in the visit (B4). The visit itself is not changed.
  Future<AddedTestRow> addTestLater({
    required String studyId,
    required String testCode,
    required String formVersion,
    required AuditStamp stamp,
  }) => _db.transaction(() async {
    final participant = await _finishedParticipant(studyId);
    final now = _now();
    final row = await _db.into(_db.labTestsAdded).insertReturning(
      LabTestsAddedCompanion.insert(
        id: const Uuid().v4(),
        studyId: studyId,
        testCode: testCode,
        status: LabStatus.kept,
        addedAt: now,
        addedBy: stamp.operatorId,
        deviceId: stamp.deviceId,
        appVersion: stamp.appVersion,
        formVersion: formVersion,
        isTest: participant.isTest,
      ),
    );
    await AuditRepository(_db).add(
      stamp.entry(
        at: now,
        action: AuditActions.labTestAddedLater,
        isTest: participant.isTest,
        studyId: studyId,
        target: testCode,
        newValue: testCode,
        formVersion: formVersion,
      ),
    );
    return row;
  });

  /// A test added by mistake. [stamp]'s reason says why. The row is kept.
  Future<void> setAsideAddedTest(String id, AuditStamp stamp) => _db.transaction(() async {
    final row = await (_db.select(_db.labTestsAdded)..where((t) => t.id.equals(id))).getSingleOrNull();
    if (row == null || row.status == LabStatus.rejected) return;
    final now = _now();
    await (_db.update(_db.labTestsAdded)..where((t) => t.id.equals(id))).write(
      LabTestsAddedCompanion(
        status: const Value(LabStatus.rejected),
        statusReason: Value(stamp.reason),
        statusChangedAt: Value(now),
      ),
    );
    await AuditRepository(_db).add(
      stamp.entry(
        at: now,
        action: AuditActions.labTestAddedSetAside,
        isTest: row.isTest,
        studyId: row.studyId,
        target: row.testCode,
        oldValue: LabStatus.kept,
        newValue: LabStatus.rejected,
        formVersion: row.formVersion,
      ),
    );
  });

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

  /// Saves the X-ray reading or the final classification. Both share one row per participant:
  /// [values] are this step's answers and are merged into the row (null removes an answer).
  /// A step entered for the first time is logged once as added; later changes old → new.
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
    Future<void> logAdded() => audit.add(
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
      await logAdded();
      return;
    }
    final before = decodeAnswers(existing.answers);
    final merged = {...before, ...values};
    final changes = diffAnswers(before, _clean(merged));
    if (changes.isEmpty) return;
    await (_db.update(_db.finalClassifications)..where((t) => t.studyId.equals(studyId))).write(
      FinalClassificationsCompanion(
        answers: Value(jsonEncode(_clean(merged))),
        formVersion: Value(formVersion),
        updatedAt: Value(now),
        updatedBy: Value(stamp.operatorId),
        deviceId: Value(stamp.deviceId),
        appVersion: Value(stamp.appVersion),
      ),
    );
    if (changes.every((c) => c.oldValue == null)) {
      await logAdded();
      return;
    }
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
  /// [plannedKey]: the visit question listing the tests chosen; [finalKey]: the final classification question.
  Future<List<FollowUpSummary>> followUps({String? plannedKey, String? finalKey}) async {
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
    final added = <String, List<AddedTestRow>>{};
    for (final a in await (_db.select(_db.labTestsAdded)
          ..where((t) => t.status.equals(LabStatus.kept))
          ..orderBy([(t) => OrderingTerm.asc(t.addedAt)]))
        .get()) {
      (added[a.studyId] ??= []).add(a);
    }
    final planned = plannedKey == null
        ? const <String, String?>{}
        : {
            for (final a in await (_db.select(_db.answers)..where((t) => t.key.equals(plannedKey))).get()) a.visitId: a.value,
          };

    final seen = <String>{};
    return [
      for (final row in rows)
        if (seen.add(row.readTable(_db.participants).studyId))
          () {
            final participant = row.readTable(_db.participants);
            final visit = row.readTable(_db.visits);
            return FollowUpSummary(
              participant: participant,
              visit: visit,
              tests: tests[participant.studyId] ?? const [],
              classification: classified[participant.studyId],
              planned: planned[visit.id],
              added: added[participant.studyId] ?? const [],
              finalKey: finalKey,
            );
          }(),
    ];
  }

  Stream<List<FollowUpSummary>> watchFollowUps({String? plannedKey, String? finalKey}) async* {
    yield await followUps(plannedKey: plannedKey, finalKey: finalKey);
    final tables = <ResultSetImplementation>[
      _db.visits,
      _db.participants,
      _db.answers,
      _db.labResults,
      _db.labTestsAdded,
      _db.finalClassifications,
    ];
    await for (final _ in _db.tableUpdates(TableUpdateQuery.onAllTables(tables))) {
      yield await followUps(plannedKey: plannedKey, finalKey: finalKey);
    }
  }

  /// Participants (not excluded) with a finished visit and no final classification yet.
  Stream<int> watchPendingCount({String? finalKey}) => watchFollowUps(
    finalKey: finalKey,
  ).map((list) => list.where((f) => !f.classified && !f.participant.excluded).length);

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
