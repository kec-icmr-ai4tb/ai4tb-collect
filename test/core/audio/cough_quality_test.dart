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

  test('a wrong format is red', () {
    final result = _check(coughSamples(seconds: 10, burstsAt: [1, 2.5, 4, 5.5, 7]), sampleRate: 16000);
    expect(result.flags, [QualityFlags.formatInvalid]);
    expect(result.level, QualityLevel.retry);
  });

  test('the quiet-room sample reports its background level', () {
    expect(_ambientLevel(), closeTo(-65, 3));
  });
}
