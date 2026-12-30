import 'dart:async';
import 'dart:io';

import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show KeepAliveLink;
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

import '../../core/auth/auto_lock.dart';
import '../../core/audio/audio_providers.dart';
import '../../core/audio/native_recorder.dart';
import '../../core/context/app_context.dart';
import '../../core/db/app_database.dart';
import '../../core/db/audio_repository.dart';
import '../../core/db/audit_repository.dart';
import '../../core/db/db_providers.dart';
import '../../core/db/test_data_cleaner.dart';
import '../../core/storage/media_dirs.dart';
import '../../core/storage/recording_files.dart';
import '../records/amend_session.dart';
import 'attempt_builder.dart';

enum CoughPhase { idle, starting, recording, analyzing }

final coughStepProvider = NotifierProvider.autoDispose.family<CoughStepController, CoughStepState, String>(
  CoughStepController.new,
);

const _keep = Object();

class CoughStepState {
  const CoughStepState({
    this.permission = MicPermission.unknown,
    this.phase = CoughPhase.idle,
    this.activeType,
    this.maxSeconds = 10,
    this.elapsedSeconds = 0,
    this.level = 0,
    this.errorCode,
    this.chained = false,
  });

  final MicPermission permission;
  final CoughPhase phase;

  /// [AttemptType] of the recording in progress.
  final String? activeType;
  final double maxSeconds;
  final double elapsedSeconds;
  final double level;
  final String? errorCode;

  /// Between the quiet-room sample and the cough of one "Tap to start".
  final bool chained;

  bool get busy => phase != CoughPhase.idle || chained;

  CoughStepState copyWith({
    MicPermission? permission,
    CoughPhase? phase,
    Object? activeType = _keep,
    double? maxSeconds,
    double? elapsedSeconds,
    double? level,
    Object? errorCode = _keep,
    bool? chained,
  }) => CoughStepState(
    permission: permission ?? this.permission,
    phase: phase ?? this.phase,
    activeType: identical(activeType, _keep) ? this.activeType : activeType as String?,
    maxSeconds: maxSeconds ?? this.maxSeconds,
    elapsedSeconds: elapsedSeconds ?? this.elapsedSeconds,
    level: level ?? this.level,
    errorCode: identical(errorCode, _keep) ? this.errorCode : errorCode as String?,
    chained: chained ?? this.chained,
  );
}

/// A recording that has been started and is waiting for its file.
class _Active {
  _Active({
    required this.type,
    required this.attempt,
    required this.file,
    required this.recordedAt,
    required this.maxSeconds,
    required this.environment,
    required this.formVersion,
    required this.keepAlive,
    this.ambient,
  });

  final String type;
  final int attempt;
  final File file;
  final DateTime recordedAt;
  final double maxSeconds;
  final Map<String, String?> environment;
  final String formVersion;
  final KeepAliveLink keepAlive;
  final AudioAttemptRow? ambient;
  final start = Completer<RecordingStart?>();

  /// The app went to the background during the recording.
  bool hidden = false;

  /// True once the recording is saved without an error.
  final saved = Completer<bool>();
}

class CoughStepController extends Notifier<CoughStepState> {
  CoughStepController(this.visitId);

  final String visitId;
  _Active? _active;

  NativeRecorder get _recorder => ref.read(nativeRecorderProvider);
  AudioRepository get _repo => ref.read(audioRepositoryProvider);

  @override
  CoughStepState build() {
    final sub = _recorder.events.listen(_onEvent);
    ref.onDispose(sub.cancel);
    final lifecycle = AppLifecycleListener(onHide: _appHidden, onShow: () => _hidden = false);
    ref.onDispose(lifecycle.dispose);
    // Never lock while recording or checking a recording.
    final holds = ref.read(autoLockHoldsProvider.notifier);
    final hold = 'recording_$visitId';
    listenSelf((previous, next) {
      if ((previous?.busy ?? false) == next.busy) return;
      Future.microtask(() => next.busy ? holds.hold(hold) : holds.release(hold));
    });
    ref.onDispose(() => Future.microtask(() => holds.release(hold)));
    Future.microtask(_init);
    return const CoughStepState();
  }

  Future<void> _init() async {
    final status = await ref.read(micAccessProvider).status();
    if (ref.mounted) state = state.copyWith(permission: status);
  }

  Future<bool> requestPermission() async {
    final status = await ref.read(micAccessProvider).request();
    if (ref.mounted) state = state.copyWith(permission: status);
    return status == MicPermission.granted;
  }

  Future<void> openSettings() => ref.read(micAccessProvider).openSettings();

  void dismissError() => state = state.copyWith(errorCode: null);

  /// Starts a quiet-room ([AttemptType.ambient]) or cough ([AttemptType.solicited]) recording.
  /// [environment] is the checklist as answered, stored with the recording.
  Future<void> record({
    required String type,
    required double maxSeconds,
    required Map<String, String?> environment,
    required String formVersion,
  }) async {
    if (state.phase != CoughPhase.idle) return;
    _lastSaved = null;
    if (state.permission != MicPermission.granted && !await requestPermission()) return;
    state = state.copyWith(
      phase: CoughPhase.starting,
      activeType: type,
      maxSeconds: maxSeconds,
      errorCode: null,
      elapsedSeconds: 0,
      level: 0,
    );

    final keepAlive = ref.keepAlive();
    try {
      if (ref.read(playbackProvider) != null) await ref.read(playbackProvider.notifier).stop();
      final visit = await ref.read(visitRepositoryProvider).visit(visitId);
      final studyId = visit?.studyId;
      if (studyId == null) throw StateError('no study ID');

      final ambient = type == AttemptType.solicited ? _inUse(await _repo.forVisit(visitId), AttemptType.ambient) : null;
      final dirs = await ref.read(mediaDirsProvider.future);
      final slot = await RecordingFiles(dirs.recordings).next(
        studyId: studyId,
        type: type == AttemptType.ambient ? RecordingType.ambient : RecordingType.solicited,
      );
      final active = _Active(
        type: type,
        attempt: slot.attempt,
        file: slot.file,
        recordedAt: DateTime.now().toUtc(),
        maxSeconds: maxSeconds,
        environment: environment,
        formVersion: formVersion,
        keepAlive: keepAlive,
        ambient: ambient,
      );
      _active = active;
      _lastSaved = active.saved.future;
      state = state.copyWith(maxSeconds: maxSeconds);

      try {
        final start = await _recorder.start(path: slot.file.path, maxSeconds: maxSeconds);
        active.start.complete(start);
        if (state.phase == CoughPhase.starting) state = state.copyWith(phase: CoughPhase.recording);
        if (_hidden) _appHidden();
      } on RecorderException catch (e) {
        _notStarted(keepAlive, e.code);
      }
    } catch (e) {
      _notStarted(keepAlive, 'record_failed');
    }
  }

  void _notStarted(KeepAliveLink keepAlive, String errorCode) {
    final active = _active;
    _active = null;
    keepAlive.close();
    if (ref.mounted) state = state.copyWith(phase: CoughPhase.idle, activeType: null, errorCode: errorCode);
    // recordBoth waits for this.
    if (active != null && !active.saved.isCompleted) active.saved.complete(false);
  }

  /// "Tap to start": the quiet-room sample, then straight away the cough recording. The
  /// cough is compared with this fresh sample. Stopping during the sample cancels the cough.
  Future<void> recordBoth({
    required double ambientSeconds,
    required double coughSeconds,
    required Map<String, String?> environment,
    required String formVersion,
  }) async {
    if (state.busy) return;
    _cancelled = false;
    state = state.copyWith(chained: true);
    try {
      await record(type: AttemptType.ambient, maxSeconds: ambientSeconds, environment: environment, formVersion: formVersion);
      final ok = await _lastSaved ?? false;
      if (!ok || _cancelled || !ref.mounted) return;
      await record(type: AttemptType.solicited, maxSeconds: coughSeconds, environment: environment, formVersion: formVersion);
    } finally {
      if (ref.mounted) state = state.copyWith(chained: false);
    }
  }

  bool _cancelled = false;
  bool _hidden = false;
  Future<bool>? _lastSaved;

  /// Android gives an app in the background silence instead of sound, without an error:
  /// the recording is ended there and marked as interrupted.
  void _appHidden() {
    _hidden = true;
    _cancelled = true;
    final active = _active;
    if (active == null || state.phase == CoughPhase.analyzing) return;
    active.hidden = true;
    unawaited(_recorder.stop());
  }

  Future<void> stop() {
    if (state.activeType == AttemptType.ambient) _cancelled = true;
    return _recorder.stop();
  }

  void _onEvent(RecorderEvent event) {
    switch (event) {
      case LevelEvent(:final peak, :final seconds):
        if (state.phase == CoughPhase.starting || state.phase == CoughPhase.recording) {
          state = state.copyWith(level: peak, elapsedSeconds: seconds);
        }
      case FinishedEvent():
        final active = _active;
        if (active != null && p.equals(active.file.path, event.path)) unawaited(_finish(active, event));
    }
  }

  Future<void> _finish(_Active active, FinishedEvent event) async {
    state = state.copyWith(phase: CoughPhase.analyzing, level: 0);
    if (active.hidden && event.reason == StopReasons.stopped) {
      event = FinishedEvent(path: event.path, frames: event.frames, reason: StopReasons.appHidden, error: event.error);
    }
    String? error = switch (event.reason) {
      StopReasons.appHidden => 'app_hidden',
      StopReasons.error => event.error == 'external_mic' ? 'external_mic' : 'record_failed',
      _ => null,
    };
    try {
      final start = await active.start.future;
      if (await active.file.exists()) {
        final visit = (await ref.read(visitRepositoryProvider).visit(visitId))!;
        final context = await ref.read(appContextProvider.future);
        final row = buildAttemptRow(
          id: const Uuid().v4(),
          visit: visit,
          type: active.type,
          attempt: active.attempt,
          fileName: p.basename(active.file.path),
          recordedAt: active.recordedAt,
          formVersion: active.formVersion,
          context: context,
          environment: active.environment,
          maxSeconds: active.maxSeconds,
          finished: event,
          start: start,
          bytes: await active.file.readAsBytes(),
          ambient: active.ambient,
        );
        final audit = auditStampFor(visit, context, ref.read(amendReasonProvider(visitId)));
        active.type == AttemptType.ambient
            ? await _repo.addAmbient(row, audit: audit)
            : await _repo.addCough(row, audit: audit);
      } else {
        error ??= 'record_failed';
      }
    } catch (e) {
      error = 'save_failed';
    } finally {
      _active = null;
      active.keepAlive.close();
      if (ref.mounted) state = state.copyWith(phase: CoughPhase.idle, activeType: null, errorCode: error);
      if (!active.saved.isCompleted) active.saved.complete(error == null);
    }
  }

  Future<void> accept(String attemptId) async => _repo.accept(attemptId, audit: await _audit());

  Future<void> acceptFlagged(String attemptId, String reason) async =>
      _repo.accept(attemptId, flaggedReason: reason, audit: await _audit());

  Future<void> recordAgain(String attemptId) async => _repo.reject(attemptId, audit: await _audit());

  Future<AuditStamp?> _audit() async {
    final visit = await ref.read(visitRepositoryProvider).visit(visitId);
    if (visit == null) return null;
    return auditStampFor(visit, await ref.read(appContextProvider.future), ref.read(amendReasonProvider(visitId)));
  }

  /// Test data only: removes the recording's row and its file.
  Future<void> deleteTestAttempt(AudioAttemptRow row) async {
    if (!row.isTest || !isTestFileName(row.fileName)) return;
    final dirs = await ref.read(mediaDirsProvider.future);
    final file = File(p.join(dirs.recordings.path, row.fileName));
    if (ref.read(playbackProvider) == file.path) await ref.read(playbackProvider.notifier).stop();
    await _repo.deleteTestAttempt(row.id);
    if (await file.exists()) await file.delete();
  }
}

/// The recording of [type] currently in use (accepted), if any.
AudioAttemptRow? _inUse(List<AudioAttemptRow> attempts, String type) =>
    attempts.where((a) => a.type == type && AttemptStatus.used.contains(a.status)).lastOrNull;

AudioAttemptRow? attemptInUse(List<AudioAttemptRow> attempts, String type) => _inUse(attempts, type);
