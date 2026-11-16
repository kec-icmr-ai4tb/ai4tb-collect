import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../db/db_providers.dart';
import '../db/settings_store.dart';

const supportedAppLocales = [Locale('en'), Locale('ta')];

/// The language saved last time, read in `main()` before the app starts.
final initialLanguageProvider = Provider<String>((ref) => 'en');

final localeProvider = NotifierProvider<LocaleController, Locale>(LocaleController.new);

class LocaleController extends Notifier<Locale> {
  @override
  Locale build() => Locale(ref.read(initialLanguageProvider));

  void set(Locale locale) {
    state = locale;
    unawaited(ref.read(settingsStoreProvider).set(SettingKeys.language, locale.languageCode));
  }
}

Future<String> loadSavedLanguage(SettingsStore settings) async {
  final saved = await settings.get(SettingKeys.language);
  return supportedAppLocales.any((l) => l.languageCode == saved) ? saved! : 'en';
}
