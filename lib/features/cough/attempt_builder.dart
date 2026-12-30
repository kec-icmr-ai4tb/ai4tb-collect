import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as crypto;
import 'package:drift/drift.dart' show Value;

import '../../core/audio/cough_quality.dart';
import '../../core/audio/native_recorder.dart';
import '../../core/audio/wav_header.dart';
import '../../core/audio/wav_levels.dart';
import '../../core/context/app_context.dart';
import '../../core/db/app_database.dart';
import '../../core/db/audio_repository.dart';

/// Everything known about a recording the moment it is saved, ready to store.
/// The status is set by the repository.
AudioAttemptsCompanion buildAttemptRow({
  required String id,
  required VisitRow visit,
  required String type,
  required int attempt,
  required String fileName,
  required DateTime recordedAt,
  required String formVersion,
  required AppContext context,
  required Map<String, String?> environment,
  required double maxSeconds,
  required FinishedEvent finished,
  required RecordingStart? start,
  required Uint8List bytes,
  AudioAttemptRow? ambient,
}) {
  WavInfo? header;
  String? headerError;
  WavLevels? levels;
  try {
    header = parseWavHeader(bytes);
    if (header.isPcm && header.bitsPerSample == 16) levels = measureLevels(bytes, header);
  } on WavFormatException catch (e) {
    headerError = e.message;
  }

  final brokenOff = const {StopReasons.appHidden, StopReasons.error}.contains(finished.reason);
  final quality = type == AttemptType.ambient
      ? checkAmbient(bytes: bytes, header: header, levels: levels, brokenOff: brokenOff)
      : checkCough(
          bytes: bytes,
          header: header,
          levels: levels,
          ambientNoiseDbfs: ambient?.noiseDbfs,
          brokenOff: brokenOff,
        );
  double? finite(double? v) => v != null && v.isFinite ? v : null;

  return AudioAttemptsCompanion.insert(
    id: id,
    visitId: visit.id,
    studyId: visit.studyId!,
    type: type,
    attempt: attempt,
    fileName: fileName,
    status: AttemptStatus.pending,
    recordedAt: recordedAt.toUtc(),
    formVersion: formVersion,
    operatorId: context.operatorId,
    deviceId: context.deviceId,
    deviceModel: context.deviceModel,
    androidVersion: context.androidVersion,
    appVersion: context.appVersion,
    isTest: visit.isTest,
    environment: Value(jsonEncode(environment)),
    maxSeconds: maxSeconds,
    stopReason: finished.reason,
    recorderError: Value(finished.error),
    frames: finished.frames,
    fileSizeBytes: bytes.length,
    sha256: crypto.sha256.convert(bytes).toString(),
    formatOk: header?.matchesStudyFormat ?? false,
    headerError: Value(headerError),
    audioFormat: Value(header?.formatName),
    sampleRate: Value(header?.sampleRate),
    bitsPerSample: Value(header?.bitsPerSample),
    channels: Value(header?.channels),
    durationSeconds: Value(header?.durationSeconds),
    audioSource: Value(start?.audioSource),
    unprocessedSupported: Value(start?.unprocessedSupported),
    autoGain: Value(start?.effects['autoGain']),
    noiseSuppression: Value(start?.effects['noiseSuppressor']),
    echoCancellation: Value(start?.effects['echoCanceler']),
    peakDbfs: Value(finite(levels?.peakDbfs)),
    rmsDbfs: Value(finite(levels?.rmsDbfs)),
    clippingPercent: Value(levels?.clippingPercent),
    noiseDbfs: Value(quality.noiseDbfs),
    coughCount: Value(quality.coughCount),
    quality: Value(quality.level.name),
    qualityFlags: Value(quality.flags.join(',')),
    ambientAttemptId: Value(ambient?.id),
  );
}
