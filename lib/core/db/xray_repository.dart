import 'package:drift/drift.dart';

import 'app_database.dart';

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

  Future<void> add(XrayFilesCompanion row) => _db.into(_db.xrayFiles).insert(row);

  /// Sets a file aside. The file and its row are kept.
  Future<void> reject(String id, String reason) =>
      (_db.update(_db.xrayFiles)..where((t) => t.id.equals(id))).write(
        XrayFilesCompanion(
          status: const Value(XrayStatus.rejected),
          statusReason: Value(reason),
          statusChangedAt: Value(_clock().toUtc()),
        ),
      );

  /// Permanently removes a test X-ray's row. Real X-rays are never deleted.
  Future<void> deleteTestFile(String id) async {
    final row = await (_db.select(_db.xrayFiles)..where((t) => t.id.equals(id))).getSingle();
    if (!row.isTest) throw StateError('Only test X-rays can be deleted');
    await (_db.delete(_db.xrayFiles)..where((t) => t.id.equals(id))).go();
  }
}
