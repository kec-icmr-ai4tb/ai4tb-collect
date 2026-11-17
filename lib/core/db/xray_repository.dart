import 'package:drift/drift.dart';

import 'app_database.dart';
import 'audit_repository.dart';

abstract final class XrayStatus {
  static const kept = 'kept';
  static const rejected = 'rejected';
}

/// Why an X-ray file was set aside. Stored as codes; the text comes from the translation files.
abstract final class XrayRejectReasons {
  static const wrongFile = 'wrong_file';
  static const duplicate = 'duplicate';
  static const unreadable = 'unreadable';
  static const other = 'other';

  static const all = [wrongFile, duplicate, unreadable, other];
}

class XrayRepository {
  XrayRepository(this._db, {DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _clock;

  Stream<List<XrayFileRow>> watchForVisit(String visitId) => _forVisit(visitId).watch();

  Future<List<XrayFileRow>> forVisit(String visitId) => _forVisit(visitId).get();

  SimpleSelectStatement<$XrayFilesTable, XrayFileRow> _forVisit(String visitId) =>
      _db.select(_db.xrayFiles)
        ..where((t) => t.visitId.equals(visitId))
        ..orderBy([(t) => OrderingTerm.asc(t.fileNumber)]);

  /// [audit] is given when the visit is already finished, so the addition is logged.
  Future<void> add(XrayFilesCompanion row, {AuditStamp? audit}) => _db.transaction(() async {
    await _db.into(_db.xrayFiles).insert(row);
    if (audit == null) return;
    await _db.into(_db.auditLog).insert(
      audit.entry(
        at: _clock(),
        action: AuditActions.xrayAdded,
        isTest: row.isTest.value,
        studyId: row.studyId.value,
        visitId: row.visitId.value,
        target: row.fileName.value,
        newValue: row.status.value,
        note: row.sourceType.value,
        formVersion: row.formVersion.value,
      ),
    );
  });

  /// Sets a file aside. The file and its row are kept.
  Future<void> reject(String id, String reason, {AuditStamp? audit}) => _db.transaction(() async {
    final row = await (_db.select(_db.xrayFiles)..where((t) => t.id.equals(id))).getSingle();
    final now = _clock().toUtc();
    await (_db.update(_db.xrayFiles)..where((t) => t.id.equals(id))).write(
      XrayFilesCompanion(status: const Value(XrayStatus.rejected), statusReason: Value(reason), statusChangedAt: Value(now)),
    );
    if (audit == null) return;
    await _db.into(_db.auditLog).insert(
      audit.entry(
        at: now,
        action: AuditActions.xraySetAside,
        isTest: row.isTest,
        studyId: row.studyId,
        visitId: row.visitId,
        target: row.fileName,
        oldValue: row.status,
        newValue: XrayStatus.rejected,
        note: reason,
      ),
    );
  });

  /// Permanently removes a test X-ray's row. Real X-rays are never deleted.
  Future<void> deleteTestFile(String id) async {
    final row = await (_db.select(_db.xrayFiles)..where((t) => t.id.equals(id))).getSingle();
    if (!row.isTest) throw StateError('Only test X-rays can be deleted');
    await (_db.delete(_db.xrayFiles)..where((t) => t.id.equals(id))).go();
  }
}
