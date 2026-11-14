// Checks WAV files copied from the phone.
// Usage: dart run tool/check_wav.dart <file.wav> [more.wav ...]
import 'dart:io';

import 'package:ai4tb_collect/core/audio/wav_header.dart';
import 'package:ai4tb_collect/core/audio/wav_levels.dart';
import 'package:crypto/crypto.dart';

void main(List<String> args) {
  if (args.isEmpty) {
    stderr.writeln('Usage: dart run tool/check_wav.dart <file.wav> [more.wav ...]');
    exit(64);
  }
  var allPass = true;
  for (final path in args) {
    allPass = _check(path) && allPass;
    stdout.writeln();
  }
  exit(allPass ? 0 : 1);
}

bool _check(String path) {
  stdout.writeln('== $path');
  final file = File(path);
  if (!file.existsSync()) {
    stdout.writeln('   FAIL: file not found');
    return false;
  }
  final bytes = file.readAsBytesSync();
  final WavInfo info;
  try {
    info = parseWavHeader(bytes);
  } on WavFormatException catch (e) {
    stdout.writeln('   FAIL: ${e.message}');
    return false;
  }

  String mark(bool ok) => ok ? 'ok ' : 'BAD';
  stdout
    ..writeln('   [${mark(info.isPcm)}] format       ${info.formatName}')
    ..writeln('   [${mark(info.sampleRate == WavInfo.studySampleRate)}] sample rate  ${info.sampleRate} Hz')
    ..writeln('   [${mark(info.bitsPerSample == WavInfo.studyBitsPerSample)}] bit depth    ${info.bitsPerSample}-bit')
    ..writeln('   [${mark(info.channels == WavInfo.studyChannels)}] channels     ${info.channels}')
    ..writeln('   [${mark(info.sizeMatchesHeader)}] data size    ${info.dataBytes} bytes (header says ${info.declaredDataBytes})')
    ..writeln('         duration     ${info.durationSeconds.toStringAsFixed(3)} s')
    ..writeln('         file size    ${bytes.length} bytes')
    ..writeln('         sha256       ${sha256.convert(bytes)}');

  if (info.isPcm && info.bitsPerSample == 16) {
    final levels = measureLevels(bytes, info);
    String db(double v) => v.isFinite ? '${v.toStringAsFixed(1)} dBFS' : 'silent';
    stdout
      ..writeln('         peak         ${db(levels.peakDbfs)}')
      ..writeln('         rms          ${db(levels.rmsDbfs)}')
      ..writeln('         clipping     ${levels.clippingPercent.toStringAsFixed(3)} %');
  }

  final pass = info.matchesStudyFormat && info.sizeMatchesHeader;
  stdout.writeln(pass ? '   PASS: 44,100 Hz / 16-bit / mono / PCM' : '   FAIL: not the study format');
  return pass;
}
