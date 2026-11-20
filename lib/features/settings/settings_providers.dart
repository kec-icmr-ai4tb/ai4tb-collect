import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/context/app_context.dart';
import '../../core/db/audit_repository.dart';
import '../../core/db/db_providers.dart';
import '../../core/db/phone_settings_repository.dart';

final phoneSettingsProvider = FutureProvider<PhoneSettings>((ref) => ref.watch(phoneSettingsRepositoryProvider).load());

/// The signed-in person's stamp for a change (no reason needed for settings).
Future<AuditStamp> currentStamp(WidgetRef ref) async => AuditStamp.of(await ref.read(appContextProvider.future), null);

/// After a settings change: reload what screens show (site, test mode, next study ID).
void refreshAfterSettingChange(WidgetRef ref) {
  ref.invalidate(phoneSettingsProvider);
  ref.invalidate(appContextProvider);
}

void showDone(BuildContext context, String message) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message, style: const TextStyle(fontSize: 18))));
