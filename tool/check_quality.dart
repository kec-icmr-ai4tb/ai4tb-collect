// Runs the phone's cough quality check on WAV files copied to the PC, to tune the limits.
// Usage: dart run tool/check_quality.dart <cough.wav> [--ambient <quiet.wav>]
import 'dart:io';

import 'package:ai4tb_collect/core/audio/cough_quality.dart';
import 'package:ai4tb_collect/core/audio/wav_header.dart';
import 'package:ai4tb_collect/core/audio/wav_levels.dart';

void main(List<String> args) {
  final ambientAt = args.indexOf('--ambient');
  String? ambientPath;
  final coughs = [...args];
  if (ambientAt >= 0 && ambientAt + 1 < args.length) {
    ambientPath = args[ambientAt + 1];
    coughs.removeRange(ambientAt, ambientAt + 2);
  }
  if (coughs.isEmpty) {
    stderr.writeln('Usage: dart run tool/check_quality.dart <cough.wav> [more.wav ...] [--ambient <quiet.wav>]');
    exit(64);
  }

  double? ambientNoise;
  if (ambientPath != null) {
    final bytes = File(ambientPath).readAsBytesSync();
    final header = parseWavHeader(bytes);
    final result = checkAmbient(bytes: bytes, header: header, levels: measureLevels(bytes, header));
    ambientNoise = result.noiseDbfs;
    stdout.writeln('$ambientPath (quiet room): ${result.level.name} ${result.flags} '
        'background ${ambientNoise?.toStringAsFixed(1)} dBFS');
  }

  for (final path in coughs) {
    final bytes = File(path).readAsBytesSync();
    final header = parseWavHeader(bytes);
    final levels = measureLevels(bytes, header);
    final result = checkCough(bytes: bytes, header: header, levels: levels, ambientNoiseDbfs: ambientNoise);
    final frames = frameLevels(bytes, header);
    final events = detectCoughs(frames, result.noiseDbfs!);
    stdout
      ..writeln('$path: ${result.level.name} ${result.flags}')
      ..writeln('  peak ${levels.peakDbfs.toStringAsFixed(1)} dBFS, rms ${levels.rmsDbfs.toStringAsFixed(1)} dBFS, '
          'clipping ${levels.clippingPercent.toStringAsFixed(3)} %')
      ..writeln('  background ${result.noiseDbfs?.toStringAsFixed(1)} dBFS, '
          'cough level above background ${result.snrDb?.toStringAsFixed(1)} dB')
      ..writeln('  ${events.length} coughs: '
          '${events.map((e) => '${e.start.toStringAsFixed(2)}-${e.end.toStringAsFixed(2)}s').join(', ')}');
  }
}
