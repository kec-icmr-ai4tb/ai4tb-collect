import 'dart:io';

import 'package:drift/drift.dart';
import 'package:path/path.dart' as p;

import '../forms/form_definition.dart';
import '../storage/media_dirs.dart';
import 'app_database.dart';
import 'audit_repository.dart';
import 'dataset_ids.dart';
import 'settings_store.dart';
import 'visit_repository.dart';

abstract final class DeleteReasons {
  static const consentWithdrawn = 'consent_withdrawn';
  static const enteredByMistake = 'entered_by_mistake';
  static const duplicate = 'duplicate';
  static const other = 'other';

  static const all = [consentWithdrawn, enteredByMistake, duplicate, other];
}

class ParticipantDeleted {
  const ParticipantDeleted({required this.visits, required this.files, required this.idFreed});

  final int visits;
  final int files;

  /// Whether the study ID will be given to the next new participant.
  final bool idFreed;
}

/// Deletes one participant for good: visits, answers, consent, hospital ID, recordings, X-rays,
/// lab results and their history. One log line is kept (who, when, which study ID and why).
/// Exports and uploaded files are not touched. The study ID is given out again, unless the
/// participant was already exported or uploaded (then that ID exists elsewhere and stays unused).
class ParticipantDeleter {
  ParticipantDeleter(this._db, this._dirs);

  final AppDatabase _db;
  final MediaDirs _dirs;

  Future<ParticipantRow?> find(String studyId) =>
      (_db.select(_db.participants)..where((t) => t.studyId.equals(studyId))).getSingleOrNull();

  /// False for a real participant who was already exported or uploaded.
  Future<bool> idCanBeFreed(ParticipantRow p) async {
    if (p.isTest) return true;
    if (p.exportedAt != null) return false;
    final uploaded = await (_db.select(_db.cloudFiles)..where((t) => t.path.like('participants/${p.studyId}/%'))..limit(1)).get();
    return uploaded.isEmpty;
  }

  Future<ParticipantDeleted> delete(String studyId, AuditStamp by) async {
    if (by.reason == null || by.reason!.isEmpty) throw ArgumentError('A reason is needed');
    final participant = await find(studyId);
    if (participant == null) throw StateError('No participant $studyId');

    final visitIds =
        await (_db.select(_db.visits)..where((t) => t.studyId.equals(studyId))).map((v) => v.id).get();
    final files = await _filesOf(studyId);
    final idFreed = await idCanBeFreed(participant);

    await _db.transaction(() async {
      if (!idFreed) {
        final settings = SettingsStore(_db);
        Future<void> keep(String prefix, int? serial) async {
          if (serial == null) return;
          final kept = await keptUnusedSerials(settings, prefix);
          await settings.set(SettingKeys.keptUnusedSerials(prefix), (kept..add(serial)).join(AnswerCodes.listSeparator));
        }

        await keep(participant.siteCode, participant.serial);
        await keep(datasetIdPrefix(isTest: false), participant.datasetSerial);
      }
      await (_db.delete(_db.auditLog)..where((t) => t.studyId.equals(studyId) | t.visitId.isIn(visitIds))).go();
      await (_db.delete(_db.answers)..where((t) => t.visitId.isIn(visitIds))).go();
      await (_db.delete(_db.consentRecords)..where((t) => t.visitId.isIn(visitIds))).go();
      await (_db.delete(_db.audioAttempts)..where((t) => t.studyId.equals(studyId) | t.visitId.isIn(visitIds))).go();
      await (_db.delete(_db.xrayFiles)..where((t) => t.studyId.equals(studyId) | t.visitId.isIn(visitIds))).go();
      await (_db.delete(_db.labResults)..where((t) => t.studyId.equals(studyId))).go();
      await (_db.delete(_db.labTestsAdded)..where((t) => t.studyId.equals(studyId))).go();
      await (_db.delete(_db.finalClassifications)..where((t) => t.studyId.equals(studyId))).go();
      await (_db.delete(_db.visits)..where((t) => t.id.isIn(visitIds))).go();
      await (_db.delete(_db.identifiers)..where((t) => t.studyId.equals(studyId))).go();
      await (_db.delete(_db.participants)..where((t) => t.studyId.equals(studyId))).go();
    });

    var deleted = 0;
    for (final file in files) {
      if (await file.exists()) {
        await file.delete();
        if (p.extension(file.path) != '.json') deleted++;
      }
    }

    await AuditRepository(_db).add(
      by.entry(
        at: DateTime.now(),
        action: AuditActions.participantDeleted,
        isTest: participant.isTest,
        target: studyId,
        oldValue: participant.datasetId,
        newValue: '${visitIds.length}',
        note: '$deleted',
      ),
    );
    return ParticipantDeleted(visits: visitIds.length, files: deleted, idFreed: idFreed);
  }

  /// Every recording and X-ray file named after this study ID (and their `.json` notes).
  Future<List<File>> _filesOf(String studyId) async {
    final files = <File>[];
    for (final dir in [_dirs.recordings, _dirs.xray]) {
      if (!await dir.exists()) continue;
      await for (final entity in dir.list()) {
        if (entity is File && p.basename(entity.path).startsWith('${studyId}_')) files.add(entity);
      }
    }
    return files;
  }
}
