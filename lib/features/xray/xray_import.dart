import 'dart:io';

import 'package:crypto/crypto.dart' as crypto;
import 'package:drift/drift.dart' show Value;
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

import '../../core/db/app_database.dart';
import '../../core/db/audit_repository.dart';
import '../../core/db/xray_repository.dart';
import '../../core/storage/media_dirs.dart';

class XrayCopyException implements Exception {
  const XrayCopyException(this.message);

  final String message;

  @override
  String toString() => 'XrayCopyException: $message';
}

Future<String> sha256OfFile(File file) async => (await crypto.sha256.bind(file.openRead()).first).toString();

/// The extension to keep, lower case, or `bin` when the name has none (DICOM files often don't).
String xrayExtension(String originalName) {
  final ext = p.extension(originalName).toLowerCase().replaceFirst('.', '');
  return RegExp(r'^[a-z0-9]{1,8}$').hasMatch(ext) ? ext : 'bin';
}

/// Copies an X-ray into app storage byte for byte (no resizing, no recompression) and
/// stores its SHA-256. The copy is checked against the original before it is recorded.
class XrayImporter {
  XrayImporter(this._repo, this._dirs, {DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  final XrayRepository _repo;
  final MediaDirs _dirs;
  final DateTime Function() _clock;

  Future<XrayFileRow> import({
    required File source,
    required String originalName,
    required VisitRow visit,
    required String sourceType,
    required String formVersion,
    required String operatorId,
    AuditStamp? audit,
  }) async {
    final studyId = visit.studyId;
    if (studyId == null) throw const XrayCopyException('no study ID');
    if (!await source.exists()) throw const XrayCopyException('the picked file could not be read');

    final ext = xrayExtension(originalName);
    final number = await nextFileNumber(_dirs.xray, '${studyId}_xray');
    final target = File(p.join(_dirs.xray.path, '${studyId}_xray_$number.$ext'));
    if (await target.exists()) throw XrayCopyException('${p.basename(target.path)} already exists');

    final originalHash = await sha256OfFile(source);
    await source.openRead().pipe(target.openWrite());
    final copyHash = await sha256OfFile(target);
    if (copyHash != originalHash) {
      await target.delete();
      throw const XrayCopyException('the copy does not match the original');
    }

    final row = XrayFilesCompanion.insert(
      id: const Uuid().v4(),
      visitId: visit.id,
      studyId: studyId,
      fileNumber: number,
      fileName: p.basename(target.path),
      extension: ext,
      sourceType: sourceType,
      sizeBytes: await target.length(),
      sha256: copyHash,
      mayContainIdentifiers: true,
      status: XrayStatus.kept,
      statusReason: const Value(null),
      addedAt: _clock().toUtc(),
      formVersion: formVersion,
      operatorId: operatorId,
      isTest: visit.isTest,
    );
    await _repo.add(row, audit: audit);
    return (await _repo.forVisit(visit.id)).firstWhere((r) => r.fileName == p.basename(target.path));
  }
}
