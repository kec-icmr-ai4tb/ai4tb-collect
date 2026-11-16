import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/db/app_database.dart';
import 'core/db/db_providers.dart';
import 'core/db/settings_store.dart';
import 'core/i18n/locale_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final db = AppDatabase(driftDatabase(name: 'ai4tb'));
  final language = await loadSavedLanguage(SettingsStore(db));
  runApp(
    ProviderScope(
      retry: (retryCount, error) => null,
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        initialLanguageProvider.overrideWithValue(language),
      ],
      child: const Ai4tbApp(),
    ),
  );
}
