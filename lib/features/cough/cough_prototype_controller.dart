import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../core/audio/audio_providers.dart';
import '../../core/audio/native_recorder.dart';
import '../../core/storage/media_dirs.dart';
import '../../core/storage/recording_files.dart';
import 'recording_info.dart';

/// The study ID used by the recorder test, which is not linked to any participant.
const prototypeStudyId = 'PROTO';

const ambientSeconds = 3.0;
const coughSeconds = 10.0;

enum RecorderPhase { idle, starting, recording, saving }

final recordingFilesProvider = FutureProvider<RecordingFiles>(
  (ref) async => RecordingFiles((await ref.watch(mediaDirsProvider.future)).recordings),
);

final coughPrototypeProvider = NotifierProvider.autoDispose<CoughPrototypeController, CoughPrototypeState>(
  CoughPrototypeController.new,
);

const _keep = Object();

class CoughPrototypeState {
  const CoughPrototypeState({
    this.permission = MicPermission.unknown,
    this.capabilities,
    this.phase = RecorderPhase.idle,
    this.activeType,
    this.maxSeconds = coughSeconds,
    this.elapsedSeconds = 0,
    this.level = 0,
    this.recordings = const [],
    this.errorCode,
  });

  final MicPermission permission;
  final RecorderCapabilities? capabilities;
  final RecorderPhase phase;
  final RecordingType? activeType;
  final double maxSeconds;
  final double elapsedSeconds;
  final double level;
  final List<RecordingInfo> recordings;
  final String? errorCode;

  bool get busy => phase != RecorderPhase.idle;

  CoughPrototypeState copyWith({
    MicPermission? permission,
    RecorderCapabilities? capabilities,
    RecorderPhase? phase,
    Object? activeType = _keep,
    double? maxSeconds,
    double? elapsedSeconds,
    double? level,
    List<RecordingInfo>? recordings,
    Object? errorCode = _keep,
  }) => CoughPrototypeState(
    permission: permission ?? this.permission,
    capabilities: capabilities ?? this.capabilities,
    phase: phase ?? this.phase,
    activeType: identical(activeType, _keep) ? this.activeType : activeType as RecordingType?,
    maxSeconds: maxSeconds ?? this.maxSeconds,
    elapsedSeconds: elapsedSeconds ?? this.elapsedSeconds,
    level: level ?? this.level,
    recordings: recordings ?? this.recordings,
    errorCode: identical(errorCode, _keep) ? this.errorCode : errorCode as String?,
  );
}

class CoughPrototypeController extends Notifier<CoughPrototypeState> {
  Completer<RecordingStart?>? _startResult;
  DateTime? _startedAt;
  int? _attempt;

  NativeRecorder get _recorder => ref.read(nativeRecorderProvider);

  @override
  CoughPrototypeState build() {
    final sub = _recorder.events.listen(_onEvent);
    ref.onDispose(sub.cancel);
    Future.microtask(_init);
    return const CoughPrototypeState();
  }

  Future<void> _init() async {
    final status = await ref.read(micAccessProvider).status();
    final capabilities = await _recorder.capabilities();
    final recordings = await _loadAll();
    if (!ref.mounted) return;
    state = state.copyWith(permission: status, capabilities: capabilities, recordings: recordings);
  }

  Future<List<RecordingInfo>> _loadAll() async {
    final files = await ref.read(recordingFilesProvider.future);
    final wavs = await files.listWavs();
    final own = wavs.where((f) => p.basename(f.path).startsWith('${prototypeStudyId}_'));
    return Future.wait(own.map(RecordingInfo.load));
  }

  Future<bool> requestPermission() async {
    final status = await ref.read(micAccessProvider).request();
    if (ref.mounted) state = state.copyWith(permission: status);
    return status == MicPermission.granted;
  }

  Future<void> openSettings() => ref.read(micAccessProvider).openSettings();

  void dismissError() => state = state.copyWith(errorCode: null);

  Future<void> record(RecordingType type) async {
    if (state.busy) return;
    if (state.permission != MicPermission.granted && !await requestPermission()) return;

    final files = await ref.read(recordingFilesProvider.future);
    final slot = await files.next(studyId: prototypeStudyId, type: type);
    final maxSeconds = type == RecordingType.ambient ? ambientSeconds : coughSeconds;
    final startResult = Completer<RecordingStart?>();
    _startResult = startResult;
    _attempt = slot.attempt;
    _startedAt = DateTime.now().toUtc();
    state = state.copyWith(
      phase: RecorderPhase.starting,
      activeType: type,
      maxSeconds: maxSeconds,
      elapsedSeconds: 0,
      level: 0,
      errorCode: null,
    );

    try {
      final start = await _recorder.start(path: slot.file.path, maxSeconds: maxSeconds);
      startResult.complete(start);
      if (state.phase == RecorderPhase.starting) {
        state = state.copyWith(phase: RecorderPhase.recording);
      }
    } on RecorderException catch (e) {
      startResult.complete(null);
      _startResult = null;
      state = state.copyWith(phase: RecorderPhase.idle, activeType: null, errorCode: e.code);
    }
  }

  Future<void> stop() => _recorder.stop();

  void _onEvent(RecorderEvent event) {
    switch (event) {
      case LevelEvent(:final peak, :final seconds):
        if (state.phase == RecorderPhase.starting || state.phase == RecorderPhase.recording) {
          state = state.copyWith(level: peak, elapsedSeconds: seconds);
        }
      case FinishedEvent():
        if (_startResult != null) unawaited(_finish(event));
    }
  }

  Future<void> _finish(FinishedEvent event) async {
    final start = await _startResult?.future;
    final type = state.activeType;
    state = state.copyWith(phase: RecorderPhase.saving, level: 0);

    final wav = File(event.path);
    final measured = await RecordingInfo.load(wav);
    final meta = <String, Object?>{
      'file': measured.name,
      'studyId': prototypeStudyId,
      'type': type?.name,
      'attempt': _attempt,
      'recordedAt': _startedAt?.toIso8601String(),
      'maxSeconds': state.maxSeconds,
      'stopReason': event.reason,
      'error': event.error,
      'frames': event.frames,
      'start': start?.toJson(),
      'device': state.capabilities?.toJson(),
      'header': measured.header?.toJson(),
      'headerError': measured.headerError,
      'levels': measured.levels?.toJson(),
      'sizeBytes': measured.sizeBytes,
      'sha256': measured.sha256,
    };
    final sidecar = RecordingFiles.sidecarFor(wav);
    if (!await sidecar.exists()) {
      await sidecar.writeAsString(const JsonEncoder.withIndent('  ').convert(meta), flush: true);
    }
    final info = await RecordingInfo.load(wav);

    _startResult = null;
    if (!ref.mounted) return;
    state = state.copyWith(
      phase: RecorderPhase.idle,
      activeType: null,
      recordings: [info, ...state.recordings.where((r) => r.file.path != wav.path)],
      errorCode: event.reason == 'error' ? 'record_failed' : null,
    );
  }
}

