import 'package:flutter/services.dart';

class RecorderCapabilities {
  const RecorderCapabilities({
    required this.unprocessedSupported,
    required this.manufacturer,
    required this.model,
    required this.androidVersion,
    required this.sdkInt,
  });

  factory RecorderCapabilities.fromMap(Map<Object?, Object?> map) => RecorderCapabilities(
    unprocessedSupported: map['unprocessedSupported'] as bool,
    manufacturer: map['manufacturer'] as String,
    model: map['model'] as String,
    androidVersion: map['androidVersion'] as String,
    sdkInt: map['sdkInt'] as int,
  );

  final bool unprocessedSupported;
  final String manufacturer;
  final String model;
  final String androidVersion;
  final int sdkInt;

  Map<String, Object> toJson() => {
    'manufacturer': manufacturer,
    'model': model,
    'androidVersion': androidVersion,
    'sdkInt': sdkInt,
  };
}

/// What the phone reported when a recording started.
class RecordingStart {
  const RecordingStart({
    required this.audioSource,
    required this.unprocessedSupported,
    required this.effects,
    required this.reportedSampleRate,
    required this.reportedChannels,
    required this.reportedBits,
  });

  factory RecordingStart.fromMap(Map<Object?, Object?> map) => RecordingStart(
    audioSource: map['audioSource'] as String,
    unprocessedSupported: map['unprocessedSupported'] as bool,
    effects: (map['effects'] as Map<Object?, Object?>).map(
      (k, v) => MapEntry(k as String, v as String),
    ),
    reportedSampleRate: map['reportedSampleRate'] as int,
    reportedChannels: map['reportedChannels'] as int,
    reportedBits: map['reportedBits'] as int,
  );

  factory RecordingStart.fromJson(Map<String, Object?> json) => RecordingStart.fromMap(json);

  /// `UNPROCESSED` or `VOICE_RECOGNITION`.
  final String audioSource;
  final bool unprocessedSupported;

  /// Effect name → `off`, `not_present`, `still_on` or `unknown`.
  final Map<String, String> effects;
  final int reportedSampleRate;
  final int reportedChannels;
  final int reportedBits;

  Map<String, Object> toJson() => {
    'audioSource': audioSource,
    'unprocessedSupported': unprocessedSupported,
    'effects': effects,
    'reportedSampleRate': reportedSampleRate,
    'reportedChannels': reportedChannels,
    'reportedBits': reportedBits,
  };
}

sealed class RecorderEvent {
  const RecorderEvent();
}

class LevelEvent extends RecorderEvent {
  const LevelEvent({required this.peak, required this.seconds});

  /// Peak of the last ~50 ms, 0.0 to 1.0 of full scale.
  final double peak;
  final double seconds;
}

abstract final class StopReasons {
  static const maxDuration = 'max_duration';

  /// The worker tapped Stop.
  static const stopped = 'stopped';
  static const error = 'error';

  /// The app went to the background, where Android silences the microphone.
  static const appHidden = 'app_hidden';
}

class FinishedEvent extends RecorderEvent {
  const FinishedEvent({
    required this.path,
    required this.frames,
    required this.reason,
    this.error,
  });

  final String path;
  final int frames;

  /// One of [StopReasons].
  final String reason;
  final String? error;
}

class RecorderException implements Exception {
  const RecorderException(this.code, this.message);

  final String code;
  final String message;

  @override
  String toString() => 'RecorderException($code): $message';
}

class NativeRecorder {
  static const _methods = MethodChannel('ai4tb/recorder');
  static const _events = EventChannel('ai4tb/recorder/events');

  late final Stream<RecorderEvent> events = _events.receiveBroadcastStream().map((raw) {
    final map = raw as Map<Object?, Object?>;
    return switch (map['type']) {
      'level' => LevelEvent(
        peak: (map['peak'] as num).toDouble(),
        seconds: (map['seconds'] as num).toDouble(),
      ),
      _ => FinishedEvent(
        path: map['path'] as String,
        frames: map['frames'] as int,
        reason: map['reason'] as String,
        error: map['error'] as String?,
      ),
    };
  });

  Future<RecorderCapabilities> capabilities() async {
    final map = await _methods.invokeMapMethod<Object?, Object?>('capabilities');
    return RecorderCapabilities.fromMap(map!);
  }

  Future<RecordingStart> start({required String path, required double maxSeconds}) async {
    try {
      final map = await _methods.invokeMapMethod<Object?, Object?>('start', {
        'path': path,
        'maxSeconds': maxSeconds,
      });
      return RecordingStart.fromMap(map!);
    } on PlatformException catch (e) {
      throw RecorderException(e.code, e.message ?? '');
    }
  }

  Future<void> stop() => _methods.invokeMethod<void>('stop');
}
