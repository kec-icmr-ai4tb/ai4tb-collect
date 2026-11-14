import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart' as crypto;
import 'package:path/path.dart' as p;

import '../../core/audio/native_recorder.dart';
import '../../core/audio/wav_header.dart';
import '../../core/audio/wav_levels.dart';
import '../../core/storage/recording_files.dart';

/// Everything we know about one saved WAV, read back from disk.
class RecordingInfo {
  const RecordingInfo({
    required this.file,
    required this.sizeBytes,
    required this.sha256,
    this.header,
    this.headerError,
    this.levels,
    this.meta,
  });

  final File file;
  final int sizeBytes;
  final String sha256;
  final WavInfo? header;
  final String? headerError;
  final WavLevels? levels;
  final Map<String, Object?>? meta;

  String get name => p.basename(file.path);

  bool get formatOk => header?.matchesStudyFormat ?? false;

  RecordingType? get type {
    for (final t in RecordingType.values) {
      if (name.contains('_${t.name}_')) return t;
    }
    return null;
  }

  RecordingStart? get start {
    final raw = meta?['start'];
    return raw is Map<String, Object?> ? RecordingStart.fromJson(raw) : null;
  }

  DateTime? get recordedAt {
    final raw = meta?['recordedAt'];
    return raw is String ? DateTime.tryParse(raw)?.toLocal() : null;
  }

  String? get stopReason => meta?['stopReason'] as String?;

  static Future<RecordingInfo> load(File file) async {
    final bytes = await file.readAsBytes();
    final digest = crypto.sha256.convert(bytes).toString();

    WavInfo? header;
    String? headerError;
    WavLevels? levels;
    try {
      header = parseWavHeader(bytes);
      if (header.isPcm && header.bitsPerSample == 16) {
        levels = measureLevels(bytes, header);
      }
    } on WavFormatException catch (e) {
      headerError = e.message;
    }

    Map<String, Object?>? meta;
    final sidecar = RecordingFiles.sidecarFor(file);
    if (await sidecar.exists()) {
      try {
        meta = jsonDecode(await sidecar.readAsString()) as Map<String, Object?>;
      } on FormatException {
        meta = null;
      }
    }

    return RecordingInfo(
      file: file,
      sizeBytes: bytes.length,
      sha256: digest,
      header: header,
      headerError: headerError,
      levels: levels,
      meta: meta,
    );
  }
}
