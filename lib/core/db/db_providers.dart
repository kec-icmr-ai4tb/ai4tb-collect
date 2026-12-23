import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/pin_hasher.dart';
import '../storage/media_dirs.dart';
import 'amend_repository.dart';
import 'app_database.dart';
import 'audio_repository.dart';
import 'audit_repository.dart';
import 'lab_repository.dart';
import 'phone_settings_repository.dart';
import 'records_repository.dart';
import 'settings_store.dart';
import 'participant_deleter.dart';
import 'test_data_cleaner.dart';
import 'visit_repository.dart';
import 'worker_repository.dart';
import 'xray_repository.dart';

/// Opened in `main()` (or in tests) and passed in as an override.
final appDatabaseProvider = Provider<AppDatabase>(
  (ref) => throw UnimplementedError('appDatabaseProvider must be overridden'),
);

final settingsStoreProvider = Provider<SettingsStore>((ref) => SettingsStore(ref.watch(appDatabaseProvider)));

final visitRepositoryProvider = Provider<VisitRepository>(
  (ref) => VisitRepository(ref.watch(appDatabaseProvider)),
);

final audioRepositoryProvider = Provider<AudioRepository>((ref) => AudioRepository(ref.watch(appDatabaseProvider)));

final xrayRepositoryProvider = Provider<XrayRepository>((ref) => XrayRepository(ref.watch(appDatabaseProvider)));

final auditRepositoryProvider = Provider<AuditRepository>((ref) => AuditRepository(ref.watch(appDatabaseProvider)));

final amendRepositoryProvider = Provider<AmendRepository>((ref) => AmendRepository(ref.watch(appDatabaseProvider)));

final recordsRepositoryProvider = Provider<RecordsRepository>(
  (ref) => RecordsRepository(ref.watch(appDatabaseProvider)),
);

final labRepositoryProvider = Provider<LabRepository>((ref) => LabRepository(ref.watch(appDatabaseProvider)));

final testDataCleanerProvider = FutureProvider<TestDataCleaner>(
  (ref) async => TestDataCleaner(ref.watch(appDatabaseProvider), await ref.watch(mediaDirsProvider.future)),
);

final participantDeleterProvider = FutureProvider<ParticipantDeleter>(
  (ref) async => ParticipantDeleter(ref.watch(appDatabaseProvider), await ref.watch(mediaDirsProvider.future)),
);

/// Tests use fewer rounds so they stay fast; the phone uses the full number.
final pinHasherProvider = Provider<PinHasher>((ref) => const PinHasher());

final workerRepositoryProvider = Provider<WorkerRepository>(
  (ref) => WorkerRepository(ref.watch(appDatabaseProvider), hasher: ref.watch(pinHasherProvider)),
);

final phoneSettingsRepositoryProvider = Provider<PhoneSettingsRepository>(
  (ref) => PhoneSettingsRepository(ref.watch(appDatabaseProvider)),
);

/// The overall dataset ID (`AI4TB-0001`) of the participant with this study ID.
final datasetIdProvider = StreamProvider.autoDispose.family<String?, String>((ref, studyId) {
  final db = ref.watch(appDatabaseProvider);
  return (db.select(db.participants)..where((t) => t.studyId.equals(studyId))).watchSingleOrNull().map((p) => p?.datasetId);
});
