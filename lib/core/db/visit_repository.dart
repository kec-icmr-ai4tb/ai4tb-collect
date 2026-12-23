import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../context/app_context.dart';
import '../forms/form_definition.dart';
import '../identity/hospital_id.dart';
import 'app_database.dart';
import 'dataset_ids.dart';
import 'settings_store.dart';

export '../identity/hospital_id.dart' show AlreadyRegistered;

abstract final class VisitStatus {
  static const inProgress = 'in_progress';
  static const ended = 'ended';

  /// Finished and locked.
  static const completed = 'completed';
}

/// Why a visit was ended early, before `=`: the rest says more (e.g. `already_registered=HUB-0007`).
abstract final class VisitEndReasons {
  static const alreadyRegistered = 'already_registered';
}

const testIdPrefix = 'TEST-';

/// The serial numbers this phone may use for real study IDs (set at registration).
typedef StudyIdRange = ({int first, int last});

Future<StudyIdRange> studyIdRange(SettingsStore settings) async => (
  first: int.tryParse(await settings.get(SettingKeys.studyIdFirst) ?? '') ?? 1,
  last: int.tryParse(await settings.get(SettingKeys.studyIdLast) ?? '') ?? 9999,
);

/// The lowest serial number from [first] (up to [last]) not used by a participant of [site]
/// (test and real kept apart) and not kept unused after a deletion; null when none is left.
/// A deleted participant's number is given out again, so the IDs have no gaps.
Future<int?> freeSerial(AppDatabase db, {required String site, required bool isTest, required int first, int? last}) async {
  final taken = (await (db.selectOnly(db.participants)
            ..addColumns([db.participants.serial])
            ..where(db.participants.siteCode.equals(site) & db.participants.isTest.equals(isTest)))
          .map((r) => r.read(db.participants.serial)!)
          .get())
      .toSet();
  final prefix = isTest ? '$testIdPrefix$site' : site;
  taken.addAll(await keptUnusedSerials(SettingsStore(db), prefix));
  return _lowestFree(taken, first, last);
}

/// The lowest dataset serial (the number in `AI4TB-0001`) not used by any participant at any hub
/// (test and real kept apart) and not kept unused after a deletion.
Future<int> freeDatasetSerial(AppDatabase db, {required bool isTest}) async {
  final taken = (await (db.selectOnly(db.participants)
            ..addColumns([db.participants.datasetSerial])
            ..where(db.participants.isTest.equals(isTest) & db.participants.datasetSerial.isNotNull()))
          .map((r) => r.read(db.participants.datasetSerial)!)
          .get())
      .toSet();
  taken.addAll(await keptUnusedSerials(SettingsStore(db), datasetIdPrefix(isTest: isTest)));
  return _lowestFree(taken, 1, null)!;
}

int? _lowestFree(Set<int> taken, int first, int? last) {
  var serial = first;
  while (taken.contains(serial)) {
    serial++;
  }
  return last != null && serial > last ? null : serial;
}

/// Serial numbers of deleted participants that had already been exported or uploaded:
/// those IDs exist in files elsewhere, so they are never given out again.
Future<Set<int>> keptUnusedSerials(SettingsStore settings, String prefix) async =>
    splitCodes(await settings.get(SettingKeys.keptUnusedSerials(prefix)) ?? '').map(int.parse).toSet();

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

  /// The visits of a participant, newest first.
  Future<List<VisitRow>> visitsOf(String studyId) =>
      (_db.select(_db.visits)
            ..where((t) => t.studyId.equals(studyId))
            ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
          .get();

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

  /// Gives the visit its study ID, once: the lowest free serial ([freeSerial]). An abandoned
  /// visit keeps its participant, so its number stays taken.
  Future<String> assignStudyId(String visitId, {String? cohort}) => _db.transaction(() async {
    final visit = await (_db.select(_db.visits)..where((t) => t.id.equals(visitId))).getSingle();
    if (visit.studyId case final existing?) return existing;

    final prefix = visit.isTest ? '$testIdPrefix${visit.siteCode}' : visit.siteCode;
    final range = visit.isTest ? null : await studyIdRange(SettingsStore(_db));
    final serial = await freeSerial(_db, site: visit.siteCode, isTest: visit.isTest, first: range?.first ?? 1, last: range?.last ?? 9999);
    if (serial == null) throw StudyIdRangeFull(range?.last ?? 9999);

    final studyId = '$prefix-${serial.toString().padLeft(4, '0')}';
    final datasetSerial = await freeDatasetSerial(_db, isTest: visit.isTest);
    final now = _now();
    await _db.into(_db.participants).insert(
      ParticipantsCompanion.insert(
        studyId: studyId,
        siteCode: visit.siteCode,
        serial: serial,
        datasetSerial: Value(datasetSerial),
        datasetId: Value(datasetIdOf(datasetSerial, isTest: visit.isTest)),
        cohort: Value(cohort),
        isTest: visit.isTest,
        createdBy: visit.operatorId,
        createdAt: now,
      ),
    );

    await (_db.update(_db.visits)..where((t) => t.id.equals(visitId))).write(
      VisitsCompanion(studyId: Value(studyId), updatedAt: Value(now)),
    );
    return studyId;
  });


  /// Registration, in one transaction: checks that [uniqueKey]'s value is not already used by another
  /// participant of the same site (test and real data apart), gives the visit its study ID if it has
  /// none, and saves [identifiers] (null removes one). Throws [AlreadyRegistered]; nothing is saved then.
  Future<String> register(
    String visitId, {
    required Map<String, String?> identifiers,
    String? uniqueKey,
    String? cohort,
  }) => _db.transaction(() async {
    final visit = await (_db.select(_db.visits)..where((t) => t.id.equals(visitId))).getSingle();
    final unique = uniqueKey == null ? null : identifiers[uniqueKey];
    if (uniqueKey != null && unique != null) {
      final site = visit.studyId == null ? visit.siteCode : (await participant(visit.studyId!))?.siteCode ?? visit.siteCode;
      final used = await findByIdentifier(uniqueKey, unique, siteCode: site, isTest: visit.isTest);
      final other = used.where((id) => id != visit.studyId).firstOrNull;
      if (other != null) throw AlreadyRegistered(other);
    }
    final studyId = await assignStudyId(visitId, cohort: cohort);
    for (final e in identifiers.entries) {
      await saveIdentifier(visitId: visitId, studyId: studyId, key: e.key, value: e.value);
    }
    return studyId;
  });

  /// Study IDs whose identifier [key] is [value]. Only the whole value matches; spaces at the ends
  /// and capitals are ignored on both sides.
  Future<List<String>> findByIdentifier(String key, String value, {String? siteCode, bool? isTest}) async {
    final rows = await _db
        .customSelect(
          'SELECT i.study_id FROM identifiers i JOIN participants p ON p.study_id = i.study_id '
          'WHERE i.key = ? AND upper(trim(i.value)) = ?'
          '${siteCode == null ? '' : ' AND p.site_code = ?'}${isTest == null ? '' : ' AND p.is_test = ?'} '
          'ORDER BY p.created_at, i.study_id',
          variables: [
            Variable.withString(key),
            Variable.withString(normalizeHospitalId(value)),
            if (siteCode != null) Variable.withString(siteCode),
            if (isTest != null) Variable.withBool(isTest),
          ],
          readsFrom: {_db.identifiers, _db.participants},
        )
        .get();
    return [for (final r in rows) r.read<String>('study_id')];
  }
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
