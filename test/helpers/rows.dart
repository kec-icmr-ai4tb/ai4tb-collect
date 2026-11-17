import 'package:ai4tb_collect/core/db/app_database.dart';
import 'package:ai4tb_collect/core/db/audio_repository.dart';
import 'package:drift/drift.dart' show Value;

/// A recording row as the cough step would save it.
AudioAttemptsCompanion attemptRow(VisitRow visit, String id, String type, {String? flags, int n = 1}) =>
    AudioAttemptsCompanion.insert(
      id: id,
      visitId: visit.id,
      studyId: visit.studyId!,
      type: type,
      attempt: n,
      fileName: '${visit.studyId}_${type}_a$n.wav',
      status: AttemptStatus.pending,
      recordedAt: DateTime.utc(2026, 11, 16, 10, n),
      formVersion: 'v',
      operatorId: 'DEV',
      deviceId: 'd',
      deviceModel: 'm',
      androidVersion: 'a',
      appVersion: '1',
      isTest: visit.isTest,
      maxSeconds: 10,
      stopReason: 'max_duration',
      frames: 441000,
      fileSizeBytes: 882044,
      sha256: 'x' * 64,
      formatOk: true,
      qualityFlags: Value(flags ?? ''),
      quality: Value(flags == null || flags.isEmpty ? 'good' : 'retry'),
    );
