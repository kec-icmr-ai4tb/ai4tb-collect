import 'dart:math' as math;
import 'dart:typed_data';

import 'wav_header.dart';

class WavLevels {
  const WavLevels({
    required this.peakSample,
    required this.rms,
    required this.clippedSamples,
    required this.totalSamples,
  });

  static const fullScale = 32768.0;

  /// Samples at or beyond this magnitude count as clipped.
  static const clipThreshold = 32767;

  final int peakSample;
  final double rms;
  final int clippedSamples;
  final int totalSamples;

  double get peakDbfs => _dbfs(peakSample.toDouble());

  double get rmsDbfs => _dbfs(rms);

  double get clippingPercent =>
      totalSamples == 0 ? 0 : clippedSamples * 100 / totalSamples;

  static double _dbfs(double value) =>
      value <= 0 ? double.negativeInfinity : 20 * math.log(value / fullScale) / math.ln10;

  Map<String, Object> toJson() => {
    'peakDbfs': peakDbfs.isFinite ? peakDbfs : 'silent',
    'rmsDbfs': rmsDbfs.isFinite ? rmsDbfs : 'silent',
    'clippingPercent': clippingPercent,
  };
}

/// Measures peak, RMS and clipping of a 16-bit PCM WAV.
WavLevels measureLevels(Uint8List bytes, WavInfo info) {
  if (!info.isPcm || info.bitsPerSample != 16) {
    throw WavFormatException('Level measurement needs 16-bit PCM audio');
  }
  final view = ByteData.sublistView(bytes, info.dataOffset, info.dataOffset + info.dataBytes);
  final count = info.dataBytes ~/ 2;

  var peak = 0;
  var sumSquares = 0.0;
  var clipped = 0;
  for (var i = 0; i < count; i++) {
    final s = view.getInt16(i * 2, Endian.little);
    final a = s.abs();
    if (a > peak) peak = a;
    if (a >= WavLevels.clipThreshold) clipped++;
    sumSquares += s * s;
  }

  return WavLevels(
    peakSample: peak,
    rms: count == 0 ? 0 : math.sqrt(sumSquares / count),
    clippedSamples: clipped,
    totalSamples: count,
  );
}
