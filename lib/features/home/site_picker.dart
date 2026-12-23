import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/db_providers.dart';
import '../../core/db/phone_settings_repository.dart';
import '../../core/i18n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui/app_icons.dart';
import '../login/people_widgets.dart';
import '../settings/settings_providers.dart';

/// The hospital list; returns the code tapped, or null.
Future<String?> pickSite(BuildContext context, String current) {
  final l10n = AppLocalizations.of(context);
  return showDialog<String>(
    context: context,
    builder: (context) => SimpleDialog(
      title: Text(l10n.workingAtPick),
      children: [
        for (final code in siteCodes)
          ListTile(
            key: ValueKey('site_$code'),
            leading: Icon(
              code == current ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
              color: AppColors.primary,
            ),
            title: Text(siteName(l10n, code), style: const TextStyle(fontSize: 18)),
            subtitle: Text(code),
            onTap: () => Navigator.pop(context, code),
          ),
      ],
    ),
  );
}

/// "Working at": any staff member may change it; the change is logged. Returns the site now in use.
Future<String> changeWorkingSite(BuildContext context, WidgetRef ref, String current) async {
  final site = await pickSite(context, current);
  if (site == null || site == current) return current;
  final stamp = await currentStamp(ref);
  await ref.read(phoneSettingsRepositoryProvider).changeWorkingSite(site, stamp);
  refreshAfterSettingChange(ref);
  return site;
}

/// Asked before every new visit: "This patient is at (hospital). Right?". Returns the
/// confirmed site, or null when the worker closes the question.
Future<String?> confirmVisitSite(BuildContext context, WidgetRef ref, String current) async {
  final l10n = AppLocalizations.of(context);
  final answer = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      icon: Icon(AppIcons.named('hospital_site'), size: 40, color: AppColors.primary),
      title: Text(l10n.visitSiteQuestion(siteName(l10n, current), current)),
      actions: [
        TextButton(
          key: const ValueKey('visit_site_change'),
          onPressed: () => Navigator.pop(context, false),
          child: Text(l10n.visitSiteChange),
        ),
        FilledButton(
          key: const ValueKey('visit_site_yes'),
          onPressed: () => Navigator.pop(context, true),
          child: Text(l10n.answerYes),
        ),
      ],
    ),
  );
  if (answer == null || !context.mounted) return null;
  if (answer) return current;
  final site = await pickSite(context, current);
  if (site == null || !context.mounted) return null;
  if (site != current) {
    final stamp = await currentStamp(ref);
    await ref.read(phoneSettingsRepositoryProvider).changeWorkingSite(site, stamp);
    refreshAfterSettingChange(ref);
  }
  return site;
}
