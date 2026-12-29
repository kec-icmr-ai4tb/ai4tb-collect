import 'dart:io';
import 'dart:isolate';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';

import 'app.dart';
import 'core/db/app_database.dart';
import 'core/db/db_providers.dart';
import 'core/db/secure_database.dart';
import 'core/db/settings_store.dart';
import 'core/i18n/app_localizations.dart';
import 'core/i18n/locale_controller.dart';
import 'core/theme/app_theme.dart';
import 'features/scan/report_photo.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // A report photo shows the patient's name: none may stay behind if Android closed the app during a scan.
  openReportPhotos().then((photos) => photos.clear()).ignore();
  final AppDatabase db;
  final String language;
  try {
    db = await _openDatabase();
    // The database is really opened (and upgraded) by this first read, so it belongs in the try.
    language = await loadSavedLanguage(SettingsStore(db));
  } catch (e) {
    runApp(_StartupFailed(error: '$e'));
    return;
  }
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

/// The database is encrypted with a key kept in the Android Keystore. A plain database
/// from before Stage 5c is moved into the encrypted one first (once).
Future<AppDatabase> _openDatabase() async {
  final dir = (await getApplicationDocumentsDirectory()).path;
  sqlite3.tempDirectory = (await getTemporaryDirectory()).path;
  final encryptedExists = File(p.join(dir, '$encryptedDatabaseName.sqlite')).existsSync();
  final key = await databaseKey(const SecureKeyStore(), encryptedDatabaseExists: encryptedExists);
  if (File(p.join(dir, '$plainDatabaseName.sqlite')).existsSync()) {
    await Isolate.run(() => encryptExistingDatabase(directory: dir, key: key));
  }
  return AppDatabase(openEncryptedDatabase(key));
}

/// Shown instead of the app if the database can't be opened. Nothing is deleted.
class _StartupFailed extends StatelessWidget {
  const _StartupFailed({required this.error});

  final String error;

  @override
  Widget build(BuildContext context) => MaterialApp(
    theme: buildAppTheme(),
    supportedLocales: supportedAppLocales,
    localizationsDelegates: const [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
    home: Builder(
      builder: (context) => Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_rounded, color: AppColors.bad, size: 64),
                const SizedBox(height: 16),
                Text(AppLocalizations.of(context).startupFailed, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 12),
                SelectableText(error, textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
