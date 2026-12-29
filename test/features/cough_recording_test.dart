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
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_devices.dart';
import '../helpers/test_db.dart';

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

void main() {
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
