import 'package:material_ui/material_ui.dart';

import '../../core/auth/roles.dart';
import '../../core/i18n/app_localizations.dart';
import '../../core/theme/app_theme.dart';

const workerColour = Color(0xFF2F6F63);

Color roleColour(String role) => role == WorkerRoles.admin ? AppColors.primary : workerColour;

String roleLabel(AppLocalizations l10n, String role) => role == WorkerRoles.admin ? l10n.roleAdmin : l10n.roleWorker;

String siteName(AppLocalizations l10n, String code) => switch (code) {
  'HUB' => l10n.siteHub,
  'OTY' => l10n.siteOty,
  'CHN' => l10n.siteChn,
  _ => code,
};

String initials(String name) {
  final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
  if (words.isEmpty) return '?';
  final letters = words.length == 1 ? words.first.characters.take(2).toString() : '${words.first.characters.first}${words.last.characters.first}';
  return letters.toUpperCase();
}

/// A coloured circle with the person's initials (blue for the admin, green for workers).
class WorkerAvatar extends StatelessWidget {
  const WorkerAvatar({super.key, required this.name, required this.role, this.size = 46});

  final String name;
  final String role;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(color: roleColour(role), shape: BoxShape.circle),
    child: Text(
      initials(name),
      textScaler: TextScaler.noScaling,
      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: size * 0.38),
    ),
  );
}

/// A small badge: role icon and "Admin" / "Worker".
class RoleBadge extends StatelessWidget {
  const RoleBadge({super.key, required this.role});

  final String role;

  @override
  Widget build(BuildContext context) {
    final colour = roleColour(role);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(role == WorkerRoles.admin ? Icons.shield_rounded : Icons.person_rounded, size: 18, color: colour),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            roleLabel(AppLocalizations.of(context), role),
            style: Theme.of(context).textTheme.labelMedium?.copyWith(color: colour, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

/// The recovery code, shown once, with the "I have written it down" tick.
class RecoveryCodeCard extends StatelessWidget {
  const RecoveryCodeCard({super.key, required this.code, required this.written, required this.onWritten});

  final String code;
  final bool written;
  final ValueChanged<bool> onWritten;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 12),
          decoration: BoxDecoration(
            color: AppColors.warningSoft,
            borderRadius: BorderRadius.circular(AppRadii.card),
            border: Border.all(color: AppColors.warning, width: 2),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: SelectableText(
              code,
              key: const ValueKey('recovery_code'),
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w800,
                letterSpacing: 3,
                color: AppColors.ink,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(l10n.recoveryCodeExplain, style: text.bodyMedium),
        const SizedBox(height: 8),
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          value: written,
          onChanged: (v) => onWritten(v ?? false),
          title: Text(l10n.recoveryCodeWritten, style: text.titleSmall),
        ),
      ],
    );
  }
}
