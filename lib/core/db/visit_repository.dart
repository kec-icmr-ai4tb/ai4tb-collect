import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../context/app_context.dart';
import 'app_database.dart';
import 'settings_store.dart';

abstract final class VisitStatus {
  static const inProgress = 'in_progress';
  static const ended = 'ended';

  /// Finished and locked.
  static const completed = 'completed';
}

const testIdPrefix = 'TEST-';

/// The serial numbers this phone may use for real study IDs (set at registration).
typedef StudyIdRange = ({int first, int last});

Future<StudyIdRange> studyIdRange(SettingsStore settings) async => (
  first: int.tryParse(await settings.get(SettingKeys.studyIdFirst) ?? '') ?? 1,
  last: int.tryParse(await settings.get(SettingKeys.studyIdLast) ?? '') ?? 9999,
);

/// Every serial number in this phone's range has been used; the admin must give it a new range.
class StudyIdRangeFull implements Exception {
  const StudyIdRangeFull(this.last);

  final int last;

  @override
  String toString() => 'StudyIdRangeFull: all study IDs up to $last are used';
}

class VisitRepository {
  VisitRepository(this._db, {DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _clock;

  DateTime _now() => _clock().toUtc();

  Future<VisitRow> createVisit({
    required AppContext context,
    required String formId,
    required String formVersion,
  }) async {
    final now = _now();
    final row = VisitsCompanion.insert(
      id: const Uuid().v4(),
      formId: formId,
      formVersion: formVersion,
      status: VisitStatus.inProgress,
      currentStep: 0,
      siteCode: context.siteCode,
      deviceId: context.deviceId,
      deviceModel: context.deviceModel,
      androidVersion: context.androidVersion,
      appVersion: context.appVersion,
      operatorId: context.operatorId,
      isTest: context.isTest,
      createdAt: now,
      updatedAt: now,
    );
    return _db.into(_db.visits).insertReturning(row);
  }

  Future<VisitRow?> visit(String id) =>
      (_db.select(_db.visits)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<Map<String, String?>> answers(String visitId) async {
    final rows = await (_db.select(_db.answers)..where((t) => t.visitId.equals(visitId))).get();
    return {for (final r in rows) r.key: r.value};
  }

  Future<Map<String, String>> identifiers(String studyId) async {
    final rows = await (_db.select(_db.identifiers)..where((t) => t.studyId.equals(studyId))).get();
    return {for (final r in rows) r.key: r.value};
  }

  Future<void> saveAnswer({
    required String visitId,
    required String key,
    required String? value,
    required String formVersion,
    String? savedBy,
  }) async {
    final now = _now();
    await _db.into(_db.answers).insert(
      AnswersCompanion.insert(
        visitId: visitId,
        key: key,
        value: Value(value),
        formVersion: formVersion,
        createdAt: now,
        updatedAt: now,
        savedBy: Value(savedBy),
      ),
      onConflict: DoUpdate(
        (old) => AnswersCompanion(
          value: Value(value),
          formVersion: Value(formVersion),
          updatedAt: Value(now),
          savedBy: Value(savedBy),
        ),
        target: [_db.answers.visitId, _db.answers.key],
      ),
    );
    await _touch(visitId, now);
  }

  /// A null [value] removes the identifier (the worker cleared the box).
  Future<void> saveIdentifier({
    required String visitId,
    required String studyId,
    required String key,
    required String? value,
  }) async {
    final now = _now();
    if (value == null) {
      await (_db.delete(_db.identifiers)..where((t) => t.studyId.equals(studyId) & t.key.equals(key))).go();
    } else {
      await _db.into(_db.identifiers).insertOnConflictUpdate(
        IdentifiersCompanion.insert(studyId: studyId, key: key, value: value, updatedAt: now),
      );
    }
    await _touch(visitId, now);
  }

  Future<void> setCurrentStep(String visitId, int step) =>
      (_db.update(_db.visits)..where((t) => t.id.equals(visitId))).write(
        VisitsCompanion(currentStep: Value(step), updatedAt: Value(_now())),
      );

  /// Gives the visit its study ID, once. Serial numbers are never handed out twice,
  /// even if the visit is later abandoned.
  Future<String> assignStudyId(String visitId, {String? cohort}) => _db.transaction(() async {
    final visit = await (_db.select(_db.visits)..where((t) => t.id.equals(visitId))).getSingle();
    if (visit.studyId case final existing?) return existing;

    final prefix = visit.isTest ? '$testIdPrefix${visit.siteCode}' : visit.siteCode;
    final settings = SettingsStore(_db);
    final counterKey = SettingKeys.nextSerial(prefix);
    final range = visit.isTest ? null : await studyIdRange(settings);
    var serial = int.parse(await settings.get(counterKey) ?? '${range?.first ?? 1}');
    if (range != null && serial < range.first) serial = range.first;

    final maxSerial = _db.participants.serial.max();
    final highest = await (_db.selectOnly(_db.participants)
          ..addColumns([maxSerial])
          ..where(_db.participants.siteCode.equals(visit.siteCode) & _db.participants.isTest.equals(visit.isTest)))
        .map((r) => r.read(maxSerial))
        .getSingle();
    if (highest != null && highest >= serial) serial = highest + 1;
    if (range != null && serial > range.last) throw StudyIdRangeFull(range.last);

    final studyId = '$prefix-${serial.toString().padLeft(4, '0')}';
    final now = _now();
    await _db.into(_db.participants).insert(
      ParticipantsCompanion.insert(
        studyId: studyId,
        siteCode: visit.siteCode,
        serial: serial,
        cohort: Value(cohort),
        isTest: visit.isTest,
        createdBy: visit.operatorId,
        createdAt: now,
      ),
    );
    await settings.set(counterKey, '${serial + 1}');
    await (_db.update(_db.visits)..where((t) => t.id.equals(visitId))).write(
      VisitsCompanion(studyId: Value(studyId), updatedAt: Value(now)),
    );
    return studyId;
  });

  Future<void> updateCohort(String studyId, String? cohort) =>
      (_db.update(_db.participants)..where((t) => t.studyId.equals(studyId))).write(
        ParticipantsCompanion(cohort: Value(cohort)),
      );

  Future<void> recordConsent({required String visitId, required String formVersion, required String operatorId}) =>
      _db.into(_db.consentRecords).insert(
        ConsentRecordsCompanion.insert(
          visitId: visitId,
          formVersion: formVersion,
          recordedBy: operatorId,
          recordedAt: _now(),
        ),
        mode: InsertMode.insertOrIgnore,
      );

  Future<ConsentRow?> consent(String visitId) =>
      (_db.select(_db.consentRecords)..where((t) => t.visitId.equals(visitId))).getSingleOrNull();

  Future<ParticipantRow?> participant(String studyId) =>
      (_db.select(_db.participants)..where((t) => t.studyId.equals(studyId))).getSingleOrNull();

  /// Ends a visit early (e.g. no consent). The visit and its answers are kept.
  Future<void> endVisit(String visitId, String reason) =>
      (_db.update(_db.visits)..where((t) => t.id.equals(visitId))).write(
        VisitsCompanion(status: const Value(VisitStatus.ended), endReason: Value(reason), updatedAt: Value(_now())),
      );

  /// Finishes and locks the visit.
  Future<void> completeVisit(String visitId, {required int finishStep}) {
    final now = _now();
    return (_db.update(_db.visits)..where((t) => t.id.equals(visitId) & t.status.equals(VisitStatus.inProgress))).write(
      VisitsCompanion(
        status: const Value(VisitStatus.completed),
        currentStep: Value(finishStep),
        completedAt: Value(now),
        updatedAt: Value(now),
      ),
    );
  }

  Stream<List<VisitRow>> watchIncomplete() =>
      (_db.select(_db.visits)
            ..where((t) => t.status.equals(VisitStatus.inProgress))
            ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
          .watch();

  Stream<int> watchParticipantsSince(DateTime since) {
    final count = _db.participants.studyId.count();
    return (_db.selectOnly(_db.participants)
          ..addColumns([count])
          ..where(_db.participants.createdAt.isBiggerOrEqualValue(since.toUtc())))
        .map((r) => r.read(count) ?? 0)
        .watchSingle();
  }

  Future<void> _touch(String visitId, DateTime now) =>
      (_db.update(_db.visits)..where((t) => t.id.equals(visitId))).write(VisitsCompanion(updatedAt: Value(now)));
}
