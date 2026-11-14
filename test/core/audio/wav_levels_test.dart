import 'package:ai4tb_collect/core/audio/wav_header.dart';
import 'package:ai4tb_collect/core/audio/wav_levels.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/wav_builder.dart';

WavLevels _levels(List<int> samples) {
  final bytes = buildWav(samples: samples);
  return measureLevels(bytes, parseWavHeader(bytes));
}

void main() {
  test('silence has no peak and no clipping', () {
    final l = _levels(List.filled(100, 0));
    expect(l.peakSample, 0);
    expect(l.peakDbfs, double.negativeInfinity);
    expect(l.clippingPercent, 0);
  });

  test('half-scale square wave is about -6 dBFS peak and RMS', () {
    final l = _levels([16384, -16384, 16384, -16384]);
    expect(l.peakSample, 16384);
    expect(l.peakDbfs, closeTo(-6.02, 0.01));
    expect(l.rmsDbfs, closeTo(-6.02, 0.01));
    expect(l.clippingPercent, 0);
  });

  test('counts full-scale samples as clipped, both polarities', () {
    final l = _levels([32767, -32768, 100, -100]);
    expect(l.clippedSamples, 2);
    expect(l.clippingPercent, 50);
  });

  test('a quieter recording measures lower than a louder one', () {
    final quiet = _levels([1000, -1000, 1000, -1000]);
    final loud = _levels([10000, -10000, 10000, -10000]);
    expect(loud.rmsDbfs - quiet.rmsDbfs, closeTo(20, 0.01));
  });

  test('refuses non-16-bit audio', () {
    final bytes = buildWav(bitsPerSample: 8);
    expect(() => measureLevels(bytes, parseWavHeader(bytes)), throwsA(isA<WavFormatException>()));
  });
}
