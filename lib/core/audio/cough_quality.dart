import 'dart:math' as math;
import 'dart:typed_data';

import 'wav_header.dart';
import 'wav_levels.dart';

/// Draft limits for the on-phone check. They come from the Stage 1 test recordings
/// (raw microphone, no gain) and must be tuned on real participant coughs.
abstract final class QualityLimits {
  /// More clipped samples than this (as % of all samples) means "too loud".
  static const clippingPercent = 0.01;

  /// A loudest sample below this means "too quiet".
  static const minPeakDbfs = -45.0;
  static const minCoughs = 3;

  /// Quiet-room level above this means "background is noisy".
  static const maxNoiseDbfs = -45.0;

  /// Coughs must stand at least this far above the background.
  static const minSnrDb = 10.0;

  static const frameSeconds = 0.02;

  /// A frame counts as part of a cough when it is this much louder than the background.
  static const eventAboveNoiseDb = 10.0;

  /// Sound bursts closer together than this are one cough.
  static const mergeGapSeconds = 0.15;
  static const minEventSeconds = 0.06;

  /// Samples of exactly zero for this long mean Android cut the microphone off (a call, another
  /// app, the app in the background): even a silent room gives small changing values.
  static const silentGapSeconds = 0.25;

  /// Zeros while the microphone starts up (about 0.1 s on the test phone) are normal.
  static const startUpSeconds = 0.25;
}

/// The traffic light. Stored as its name.
enum QualityLevel { good, check, retry }

abstract final class QualityFlags {
  static const formatInvalid = 'format_invalid';
  static const clipping = 'clipping';
  static const tooQuiet = 'too_quiet';
  static const fewCoughs = 'few_coughs';
  static const noisy = 'noisy';

  /// Part of the sound is missing: the microphone was cut off, or the recording was broken off.
  static const interrupted = 'interrupted';

  static const red = {formatInvalid, interrupted, clipping, tooQuiet, fewCoughs};
}

class QualityResult {
  const QualityResult({required this.flags, this.coughCount, this.noiseDbfs, this.snrDb});

  final List<String> flags;
  final int? coughCount;
  final double? noiseDbfs;
  final double? snrDb;

  QualityLevel get level {
    if (flags.any(QualityFlags.red.contains)) return QualityLevel.retry;
    if (flags.isNotEmpty) return QualityLevel.check;
    return QualityLevel.good;
  }
}

/// A cough found by simple energy-peak detection, in seconds from the start.
class CoughEvent {
  const CoughEvent(this.start, this.end);

  final double start;
  final double end;
}

const _silentDb = -120.0;

/// Loudness (RMS, dBFS) of each 20 ms frame of a 16-bit mono PCM WAV.
List<double> frameLevels(Uint8List bytes, WavInfo info) {
  final view = ByteData.sublistView(bytes, info.dataOffset, info.dataOffset + info.dataBytes);
  final samples = info.dataBytes ~/ 2;
  final frame = math.max(1, (info.sampleRate * QualityLimits.frameSeconds).round());
  final levels = <double>[];
  for (var start = 0; start + frame <= samples; start += frame) {
    var sum = 0.0;
    for (var i = start; i < start + frame; i++) {
      final s = view.getInt16(i * 2, Endian.little);
      sum += s * s;
    }
    final rms = math.sqrt(sum / frame);
    levels.add(rms <= 0 ? _silentDb : 20 * math.log(rms / WavLevels.fullScale) / math.ln10);
  }
  return levels;
}

/// The typical background level: the median frame loudness.
double backgroundLevel(List<double> frames) {
  if (frames.isEmpty) return _silentDb;
  final sorted = [...frames]..sort();
  return sorted[sorted.length ~/ 2];
}

/// Finds coughs as bursts of frames clearly louder than [noiseDbfs].
List<CoughEvent> detectCoughs(List<double> frames, double noiseDbfs) {
  const frameSeconds = QualityLimits.frameSeconds;
  final threshold = noiseDbfs + QualityLimits.eventAboveNoiseDb;
  final maxGap = (QualityLimits.mergeGapSeconds / frameSeconds).round();
  final minFrames = (QualityLimits.minEventSeconds / frameSeconds).round();

  final bursts = <(int, int)>[];
  int? start;
  for (var i = 0; i <= frames.length; i++) {
    final loud = i < frames.length && frames[i] >= threshold;
    if (loud) {
      start ??= i;
    } else if (start != null) {
      if (bursts.isNotEmpty && start - bursts.last.$2 <= maxGap) {
        bursts.last = (bursts.last.$1, i);
      } else {
        bursts.add((start, i));
      }
      start = null;
    }
  }
  return [
    for (final (s, e) in bursts)
      if (e - s >= minFrames) CoughEvent(s * frameSeconds, e * frameSeconds),
  ];
}

/// True when part of the recording after the start-up is digital silence (only zeros).
bool hasSilentGap(Uint8List bytes, WavInfo info) {
  final view = ByteData.sublistView(bytes, info.dataOffset, info.dataOffset + info.dataBytes);
  final longest = (info.sampleRate * QualityLimits.silentGapSeconds).round();
  var run = 0;
  for (var i = (info.sampleRate * QualityLimits.startUpSeconds).round(); i < info.dataBytes ~/ 2; i++) {
    run = view.getInt16(i * 2, Endian.little) == 0 ? run + 1 : 0;
    if (run >= longest) return true;
  }
  return false;
}

/// Checks a cough recording. [ambientNoiseDbfs] is the quiet-room level, if one was recorded.
QualityResult checkCough({
  required Uint8List bytes,
  required WavInfo? header,
  required WavLevels? levels,
  double? ambientNoiseDbfs,
  bool brokenOff = false,
}) {
  if (header == null || !header.matchesStudyFormat || levels == null) {
    return const QualityResult(flags: [QualityFlags.formatInvalid]);
  }
  final frames = frameLevels(bytes, header);
  final noise = ambientNoiseDbfs ?? backgroundLevel(frames);
  final events = detectCoughs(frames, noise);
  final threshold = noise + QualityLimits.eventAboveNoiseDb;
  final eventFrames = frames.where((f) => f >= threshold).toList();
  final snr = eventFrames.isEmpty ? null : eventFrames.reduce((a, b) => a + b) / eventFrames.length - noise;

  final tooQuiet = !levels.peakDbfs.isFinite || levels.peakDbfs < QualityLimits.minPeakDbfs;
  return QualityResult(
    coughCount: events.length,
    noiseDbfs: noise,
    snrDb: snr,
    flags: [
      if (brokenOff || hasSilentGap(bytes, header)) QualityFlags.interrupted,
      if (levels.clippingPercent > QualityLimits.clippingPercent) QualityFlags.clipping,
      if (tooQuiet) QualityFlags.tooQuiet,
      if (events.length < QualityLimits.minCoughs) QualityFlags.fewCoughs,
      if (noise > QualityLimits.maxNoiseDbfs || (snr != null && snr < QualityLimits.minSnrDb)) QualityFlags.noisy,
    ],
  );
}

/// Checks a quiet-room sample: right format, not cut off, not clipped, not too noisy.
QualityResult checkAmbient({
  required Uint8List bytes,
  required WavInfo? header,
  required WavLevels? levels,
  bool brokenOff = false,
}) {
  if (header == null || !header.matchesStudyFormat || levels == null) {
    return const QualityResult(flags: [QualityFlags.formatInvalid]);
  }
  final noise = backgroundLevel(frameLevels(bytes, header));
  return QualityResult(
    noiseDbfs: noise,
    flags: [
      if (brokenOff || hasSilentGap(bytes, header)) QualityFlags.interrupted,
      if (levels.clippingPercent > QualityLimits.clippingPercent) QualityFlags.clipping,
      if (noise > QualityLimits.maxNoiseDbfs) QualityFlags.noisy,
    ],
  );
}
