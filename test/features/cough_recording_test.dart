import 'dart:async';
import 'dart:io';

import 'package:ai4tb_collect/core/audio/audio_providers.dart';
import 'package:ai4tb_collect/core/audio/native_recorder.dart';
import 'package:ai4tb_collect/core/context/app_context.dart';
import 'package:ai4tb_collect/core/db/app_database.dart';
import 'package:ai4tb_collect/core/db/audio_repository.dart';
import 'package:ai4tb_collect/core/db/db_providers.dart';
import 'package:ai4tb_collect/core/db/visit_repository.dart';
import 'package:ai4tb_collect/core/storage/media_dirs.dart';
import 'package:ai4tb_collect/features/cough/cough_step_controller.dart';
import 'package:flutter/widgets.dart' show AppLifecycleState;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_devices.dart';
import '../helpers/test_db.dart';
import '../helpers/wav_builder.dart';

/// Fails to start until [failure] is cleared, like a microphone in use by another app.
class _BusyRecorder extends FakeRecorder {
  _BusyRecorder(this.failure) : super(goodCoughs);

  Object? failure;

  @override
  Future<RecordingStart> start({required String path, required double maxSeconds}) async {
    if (failure case final error?) throw error;
    return super.start(path: path, maxSeconds: maxSeconds);
  }
}

/// Records until told to stop.
class _WaitingRecorder extends FakeRecorder {
  _WaitingRecorder() : super(goodCoughs);

  final _later = StreamController<RecorderEvent>.broadcast();
  FinishedEvent? _running;
  final started = <String>[];

  @override
  Stream<RecorderEvent> get events => _later.stream;

  @override
  Future<RecordingStart> start({required String path, required double maxSeconds}) async {
    started.add(path);
    final samples = samplesFor(maxSeconds);
    File(path).writeAsBytesSync(buildWav(samples: samples));
    _running = FinishedEvent(path: path, frames: samples.length, reason: StopReasons.stopped);
    return const RecordingStart(
      audioSource: 'UNPROCESSED',
      unprocessedSupported: true,
      effects: {},
      reportedSampleRate: 44100,
      reportedChannels: 1,
      reportedBits: 16,
    );
  }

  void finish(String reason, {String? error}) {
    final running = _running!;
    _running = null;
    _later.add(FinishedEvent(path: running.path, frames: running.frames, reason: reason, error: error));
  }

  @override
  Future<void> stop() async {
    if (_running != null) finish(StopReasons.stopped);
  }
}

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase db;
  late Directory dir;

  setUp(() {
    db = memoryDatabase();
    dir = Directory.systemTemp.createTempSync('ai4tb_cough');
  });

  tearDown(() async {
    await db.close();
    dir.deleteSync(recursive: true);
  });

  /// Runs "Tap to start" with [recorder] and does [during] while the given recording (0 = quiet room) runs.
  Future<CoughStepState> interrupted(_WaitingRecorder recorder, int which, void Function() during) async {
    final visits = VisitRepository(db);
    final visit = await visits.createVisit(context: testAppContext, formId: 'visit', formVersion: '1.0.0');
    await visits.assignStudyId(visit.id, cohort: 'A');
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        appContextProvider.overrideWith((ref) async => testAppContext),
        mediaDirsProvider.overrideWith((ref) async => MediaDirs.under(dir.path)),
        nativeRecorderProvider.overrideWithValue(recorder),
        micAccessProvider.overrideWithValue(const FakeMic()),
      ],
    );
    addTearDown(container.dispose);
    final provider = coughStepProvider(visit.id);
    container.listen(provider, (_, _) {});
    final done = container
        .read(provider.notifier)
        .recordBoth(ambientSeconds: 3, coughSeconds: 10, environment: const {}, formVersion: '1.0.0');
    for (var i = 0; i <= which; i++) {
      while (recorder.started.length <= i || container.read(provider).phase != CoughPhase.recording) {
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }
      i == which ? during() : recorder.finish(StopReasons.maxDuration);
    }
    await done.timeout(const Duration(seconds: 10));
    while (container.read(provider).busy) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
    return container.read(provider);
  }

  void leaveAndComeBack() {
    for (final s in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      binding.handleAppLifecycleStateChanged(s);
    }
  }

  test('leaving the app ends the recording, which is kept and marked as interrupted', () async {
    final state = await interrupted(_WaitingRecorder(), 1, leaveAndComeBack);
    expect(state.errorCode, 'app_hidden');
    final cough = (await db.select(db.audioAttempts).get()).singleWhere((a) => a.type == AttemptType.solicited);
    expect((cough.stopReason, cough.quality, cough.qualityFlags), ('app_hidden', 'retry', 'interrupted'));
    expect(File('${MediaDirs.under(dir.path).recordings.path}/${cough.fileName}').existsSync(), isTrue);
  });

  test('leaving the app during the quiet-room sample: the cough recording does not start', () async {
    final recorder = _WaitingRecorder();
    final state = await interrupted(recorder, 0, leaveAndComeBack);
    expect(state.errorCode, 'app_hidden');
    expect(recorder.started, hasLength(1));
  });

  test('a headset plugged in during the recording: the recording ends and is marked', () async {
    final recorder = _WaitingRecorder();
    final state = await interrupted(recorder, 1, () => recorder.finish(StopReasons.error, error: 'external_mic'));
    expect(state.errorCode, 'external_mic');
    final cough = (await db.select(db.audioAttempts).get()).singleWhere((a) => a.type == AttemptType.solicited);
    expect(cough.qualityFlags, 'interrupted');
  });

  for (final (failure, code) in [
    (const RecorderException('mic_busy', ''), 'mic_busy'),
    (StateError('unexpected'), 'record_failed'),
  ]) {
    test('a recording that cannot start ($code) shows the problem, and "Tap to start" works again', () async {
      final visits = VisitRepository(db);
      final visit = await visits.createVisit(context: testAppContext, formId: 'visit', formVersion: '1.0.0');
      await visits.assignStudyId(visit.id, cohort: 'A');
      final recorder = _BusyRecorder(failure);
      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          appContextProvider.overrideWith((ref) async => testAppContext),
          mediaDirsProvider.overrideWith((ref) async => MediaDirs.under(dir.path)),
          nativeRecorderProvider.overrideWithValue(recorder),
          micAccessProvider.overrideWithValue(const FakeMic()),
        ],
      );
      addTearDown(container.dispose);
      final provider = coughStepProvider(visit.id);
      container.listen(provider, (_, _) {});
      Future<void> tapToStart() => container
          .read(provider.notifier)
          .recordBoth(ambientSeconds: 3, coughSeconds: 10, environment: const {}, formVersion: '1.0.0')
          .timeout(const Duration(seconds: 5));

      await tapToStart();
      expect(container.read(provider).busy, isFalse);
      expect(container.read(provider).errorCode, code);
      expect(await db.select(db.audioAttempts).get(), isEmpty);

      recorder.failure = null;
      await tapToStart();
      await expectLater(
        Stream.periodic(
          const Duration(milliseconds: 20),
          (_) => container.read(provider).busy,
        ).firstWhere((busy) => !busy).timeout(const Duration(seconds: 10)),
        completion(isFalse),
      );
      final saved = await db.select(db.audioAttempts).get();
      expect(saved.map((a) => a.type), unorderedEquals([AttemptType.ambient, AttemptType.solicited]));
    });
  }
}
