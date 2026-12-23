import 'dart:io';

import 'package:drift/drift.dart';
import 'package:path/path.dart' as p;

import '../storage/media_dirs.dart';
import 'app_database.dart';
import 'audit_repository.dart';
import 'visit_repository.dart';

/// File names that belong to practice data: test participants and the Stage 1 recorder test.
bool isTestFileName(String name) => name.startsWith(testIdPrefix) || name.startsWith('PROTO_');

/// Export files made from test data start with this.
const testExportPrefix = 'TEST_';

class CleanupResult {
  const CleanupResult({required this.visits, required this.files});

  final int visits;
  final int files;
}

/// Deletes test data only. Every row is checked for the test flag, and every file
/// name must start with `TEST-` or `PROTO_`, so real participant data cannot be touched.
class TestDataCleaner {
  TestDataCleaner(this._db, this._dirs);

  final AppDatabase _db;
  final MediaDirs _dirs;

  Future<CleanupResult> deleteTestVisit(String visitId) async {
    final visit = await (_db.select(_db.visits)..where((t) => t.id.equals(visitId))).getSingleOrNull();
    if (visit == null) return const CleanupResult(visits: 0, files: 0);
    if (!visit.isTest) throw StateError('Only test visits can be deleted');

    final files = await _filesOf([visitId]);
    await _db.transaction(() async {
      await _deleteVisitRows([visitId]);
      if (visit.studyId case final studyId?) await _deleteParticipantIfUnused(studyId);
    });
    return CleanupResult(visits: 1, files: await _deleteFiles(files));
  }

  /// Deletes every test visit and participant, their recordings and X-rays,
  /// and the Stage 1 recorder-test files.
  Future<CleanupResult> deleteAllTestData(AuditStamp by) async {
    by.requireAdmin('delete all test data');
    final visitIds = await (_db.select(_db.visits)..where((t) => t.isTest.equals(true))).map((v) => v.id).get();
    final files = await _filesOf(visitIds);
    await _db.transaction(() async {
      await _deleteVisitRows(visitIds);
      final studyIds = await (_db.select(_db.participants)..where((t) => t.isTest.equals(true)))
          .map((r) => r.studyId)
          .get();
      for (final studyId in studyIds) {
        await _deleteParticipantIfUnused(studyId);
      }
    });

    for (final dir in [_dirs.recordings, _dirs.xray]) {
      if (!await dir.exists()) continue;
      await for (final entity in dir.list()) {
        if (entity is File && isTestFileName(p.basename(entity.path))) files.add(entity);
      }
    }
    final result = CleanupResult(visits: visitIds.length, files: await _deleteFiles(files) + await _deleteTestExports());
    await AuditRepository(_db).add(
      by.entry(at: DateTime.now(), action: AuditActions.testDataDeleted, isTest: false, newValue: '${result.visits}', note: '${result.files}'),
    );
    return result;
  }

  /// Test export files (`TEST_export_….zip`) and their rows. Study-data exports are never touched.
  Future<int> _deleteTestExports() async {
    final rows = await (_db.select(_db.exports)..where((t) => t.isTest.equals(true))).get();
    var deleted = 0;
    for (final row in rows) {
      final file = File(p.join(_dirs.exports.path, row.fileName));
      if (row.fileName.startsWith(testExportPrefix) && await file.exists()) {
        await file.delete();
        deleted++;
      }
    }
    await (_db.delete(_db.exports)..where((t) => t.isTest.equals(true))).go();
    return deleted;
  }

  Future<Set<File>> _filesOf(List<String> visitIds) async {
    if (visitIds.isEmpty) return {};
    final audio = await (_db.select(_db.audioAttempts)..where((t) => t.visitId.isIn(visitIds))).get();
    final xray = await (_db.select(_db.xrayFiles)..where((t) => t.visitId.isIn(visitIds))).get();
    return {
      for (final a in audio) File(p.join(_dirs.recordings.path, a.fileName)),
      for (final x in xray) File(p.join(_dirs.xray.path, x.fileName)),
    };
  }

  Future<void> _deleteVisitRows(List<String> visitIds) async {
    if (visitIds.isEmpty) return;
    await (_db.delete(_db.auditLog)..where((t) => t.visitId.isIn(visitIds) & t.isTest.equals(true))).go();
    await (_db.delete(_db.answers)..where((t) => t.visitId.isIn(visitIds))).go();
    await (_db.delete(_db.consentRecords)..where((t) => t.visitId.isIn(visitIds))).go();
    await (_db.delete(_db.audioAttempts)..where((t) => t.visitId.isIn(visitIds) & t.isTest.equals(true))).go();
    await (_db.delete(_db.xrayFiles)..where((t) => t.visitId.isIn(visitIds) & t.isTest.equals(true))).go();
    await (_db.delete(_db.visits)..where((t) => t.id.isIn(visitIds) & t.isTest.equals(true))).go();
  }

  Future<void> _deleteParticipantIfUnused(String studyId) async {
    final participant = await (_db.select(_db.participants)..where((t) => t.studyId.equals(studyId))).getSingleOrNull();
    if (participant == null || !participant.isTest) return;
    final others = await (_db.select(_db.visits)..where((t) => t.studyId.equals(studyId))).get();
    if (others.isNotEmpty) return;
    await (_db.delete(_db.auditLog)..where((t) => t.studyId.equals(studyId) & t.isTest.equals(true))).go();
    await (_db.delete(_db.labResults)..where((t) => t.studyId.equals(studyId) & t.isTest.equals(true))).go();
    await (_db.delete(_db.labTestsAdded)..where((t) => t.studyId.equals(studyId) & t.isTest.equals(true))).go();
    await (_db.delete(_db.finalClassifications)..where((t) => t.studyId.equals(studyId) & t.isTest.equals(true))).go();
    await (_db.delete(_db.identifiers)..where((t) => t.studyId.equals(studyId))).go();
    await (_db.delete(_db.participants)..where((t) => t.studyId.equals(studyId))).go();
  }

  Future<int> _deleteFiles(Set<File> files) async {
    var deleted = 0;
    for (final file in files) {
      final name = p.basename(file.path);
      if (!isTestFileName(name)) continue;
      for (final f in [file, File('${p.withoutExtension(file.path)}.json')]) {
        if (await f.exists()) {
          await f.delete();
          if (f == file) deleted++;
        }
      }
    }
    return deleted;
  }
}
