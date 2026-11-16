import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:ai4tb_collect/core/audio/audio_providers.dart';
import 'package:ai4tb_collect/core/audio/native_recorder.dart';
import 'package:ai4tb_collect/features/xray/xray_section.dart';

import 'wav_builder.dart';

const _rate = 44100;

/// Quiet background (about -65 dBFS) with loud bursts of [amplitude] at [burstsAt] seconds.
List<int> coughSamples({
  required double seconds,
  List<double> burstsAt = const [],
  int amplitude = 3000,
  double burstSeconds = 0.25,
  int seed = 1,
}) {
  final random = math.Random(seed);
  final samples = List<int>.generate((seconds * _rate).round(), (_) => random.nextInt(61) - 30);
  for (final at in burstsAt) {
    final start = (at * _rate).round();
    for (var i = start; i < start + burstSeconds * _rate && i < samples.length; i++) {
      samples[i] = random.nextInt(2 * amplitude + 1) - amplitude;
    }
  }
  return samples;
}

/// Five strong coughs in a 10 s recording, or near-silence for the 3 s quiet-room sample.
List<int> goodCoughs(double maxSeconds) =>
    maxSeconds <= 3 ? coughSamples(seconds: maxSeconds) : coughSamples(seconds: maxSeconds, burstsAt: [1, 2.5, 4, 5.5, 7]);

/// Coughs too soft to count.
List<int> softCoughs(double maxSeconds) => maxSeconds <= 3
    ? coughSamples(seconds: maxSeconds)
    : coughSamples(seconds: maxSeconds, burstsAt: [1, 2.5, 4, 5.5, 7], amplitude: 60);

/// Stands in for the phone's microphone: writes a WAV straight away and reports it finished.
class FakeRecorder implements NativeRecorder {
  FakeRecorder(this.samplesFor);

  final List<int> Function(double maxSeconds) samplesFor;
  final _events = StreamController<RecorderEvent>.broadcast();

  @override
  Stream<RecorderEvent> get events => _events.stream;

  @override
  Future<RecorderCapabilities> capabilities() async => const RecorderCapabilities(
    unprocessedSupported: true,
    manufacturer: 'Test',
    model: 'Phone',
    androidVersion: '16',
    sdkInt: 36,
  );

  @override
  Future<RecordingStart> start({required String path, required double maxSeconds}) async {
    final samples = samplesFor(maxSeconds);
    File(path).writeAsBytesSync(buildWav(samples: samples));
    scheduleMicrotask(() => _events.add(FinishedEvent(path: path, frames: samples.length, reason: 'max_duration')));
    return const RecordingStart(
      audioSource: 'UNPROCESSED',
      unprocessedSupported: true,
      effects: {'autoGain': 'not_present', 'noiseSuppressor': 'off', 'echoCanceler': 'off'},
      reportedSampleRate: 44100,
      reportedChannels: 1,
      reportedBits: 16,
    );
  }

  @override
  Future<void> stop() async {}
}

class FakeMic extends MicAccess {
  const FakeMic();

  @override
  Future<MicPermission> status() async => MicPermission.granted;

  @override
  Future<MicPermission> request() async => MicPermission.granted;
}

/// Returns [file] whenever a file or photo is picked.
class FakeXrayPicker extends XrayPicker {
  const FakeXrayPicker(this.file);

  final File file;

  @override
  Future<PickedFile?> chooseFile({bool imagesOnly = false}) async => (path: file.path, name: 'scan.DCM');

  @override
  Future<PickedFile?> takePhoto() async => (path: file.path, name: 'photo.jpg');
}
