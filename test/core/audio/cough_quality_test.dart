import 'package:ai4tb_collect/core/audio/cough_quality.dart';
import 'package:ai4tb_collect/core/audio/wav_header.dart';
import 'package:ai4tb_collect/core/audio/wav_levels.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_devices.dart';
import '../../helpers/wav_builder.dart';

QualityResult _check(List<int> samples, {double? ambient, int sampleRate = 44100}) {
  final bytes = buildWav(samples: samples, sampleRate: sampleRate);
  final header = parseWavHeader(bytes);
  return checkCough(bytes: bytes, header: header, levels: measureLevels(bytes, header), ambientNoiseDbfs: ambient);
}

double _ambientLevel() {
  final bytes = buildWav(samples: coughSamples(seconds: 3));
  final header = parseWavHeader(bytes);
  return checkAmbient(bytes: bytes, header: header, levels: measureLevels(bytes, header)).noiseDbfs!;
}

void main() {
  test('five strong coughs in a quiet room pass', () {
    final result = _check(coughSamples(seconds: 10, burstsAt: [1, 2.5, 4, 5.5, 7]), ambient: _ambientLevel());
    expect(result.coughCount, 5);
    expect(result.flags, isEmpty);
    expect(result.level, QualityLevel.good);
  });

  test('works out the background itself when there is no quiet-room sample', () {
    final result = _check(coughSamples(seconds: 10, burstsAt: [1, 2.5, 4, 5.5, 7]));
    expect(result.coughCount, 5);
    expect(result.level, QualityLevel.good);
  });

  test('bursts closer than 0.15 s count as one cough', () {
    final result = _check(coughSamples(seconds: 10, burstsAt: [1, 1.35, 4, 6]), ambient: _ambientLevel());
    expect(result.coughCount, 3);
  });

  test('only two coughs is red', () {
    final result = _check(coughSamples(seconds: 10, burstsAt: [2, 6]), ambient: _ambientLevel());
    expect(result.coughCount, 2);
    expect(result.flags, [QualityFlags.fewCoughs]);
    expect(result.level, QualityLevel.retry);
  });

  test('soft coughs are too quiet', () {
    final result = _check(coughSamples(seconds: 10, burstsAt: [1, 2.5, 4, 5.5, 7], amplitude: 60), ambient: _ambientLevel());
    expect(result.flags, containsAll([QualityFlags.tooQuiet, QualityFlags.fewCoughs]));
    expect(result.level, QualityLevel.retry);
  });

  test('clipping is red', () {
    final samples = coughSamples(seconds: 10, burstsAt: [1, 2.5, 4, 5.5, 7]);
    for (var i = 44100; i < 44100 + 2000; i++) {
      samples[i] = 32767;
    }
    expect(_check(samples, ambient: _ambientLevel()).flags, contains(QualityFlags.clipping));
  });

  test('a noisy room is amber, not red', () {
    final result = _check(coughSamples(seconds: 10, burstsAt: [1, 2.5, 4, 5.5, 7]), ambient: -40);
    expect(result.flags, contains(QualityFlags.noisy));
    expect(result.flags.where(QualityFlags.red.contains), isEmpty);
    expect(result.level, QualityLevel.check);
  });

  test('sound cut off part of the way is red; zeros while the microphone starts are not', () {
    List<int> withZeros(double from, double seconds) {
      final samples = coughSamples(seconds: 10, burstsAt: [1, 2.5, 4, 5.5, 7]);
      return samples..fillRange((from * 44100).round(), ((from + seconds) * 44100).round(), 0);
    }

    expect(_check(withZeros(0, 0.12), ambient: _ambientLevel()).level, QualityLevel.good);
    expect(_check(withZeros(8.5, 0.1), ambient: _ambientLevel()).level, QualityLevel.good);
    for (final (from, seconds) in [(8.0, 0.3), (9.0, 1.0), (0.0, 0.6)]) {
      final cut = _check(withZeros(from, seconds), ambient: _ambientLevel());
      expect(cut.flags, [QualityFlags.interrupted], reason: '$from s, $seconds s long');
      expect(cut.level, QualityLevel.retry);
    }

    final bytes = buildWav(samples: coughSamples(seconds: 3)..fillRange(66150, 132300, 0));
    final header = parseWavHeader(bytes);
    expect(checkAmbient(bytes: bytes, header: header, levels: measureLevels(bytes, header)).flags, [QualityFlags.interrupted]);
  });

  test('a wrong format is red', () {
    final result = _check(coughSamples(seconds: 10, burstsAt: [1, 2.5, 4, 5.5, 7]), sampleRate: 16000);
    expect(result.flags, [QualityFlags.formatInvalid]);
    expect(result.level, QualityLevel.retry);
  });

  test('the quiet-room sample reports its background level', () {
    expect(_ambientLevel(), closeTo(-65, 3));
  });
}
