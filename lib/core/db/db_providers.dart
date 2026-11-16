import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_database.dart';
import 'settings_store.dart';
import 'visit_repository.dart';

/// Opened in `main()` (or in tests) and passed in as an override.
final appDatabaseProvider = Provider<AppDatabase>(
  (ref) => throw UnimplementedError('appDatabaseProvider must be overridden'),
);

final settingsStoreProvider = Provider<SettingsStore>((ref) => SettingsStore(ref.watch(appDatabaseProvider)));

final visitRepositoryProvider = Provider<VisitRepository>(
  (ref) => VisitRepository(ref.watch(appDatabaseProvider)),
);
