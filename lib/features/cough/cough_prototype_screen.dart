import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/i18n/app_localizations.dart';
import '../../core/i18n/language_switch.dart';
import '../../core/theme/app_theme.dart';
import 'cough_prototype_controller.dart';
import 'widgets/recorder_panel.dart';
import 'widgets/recording_card.dart';

class CoughPrototypeScreen extends ConsumerWidget {
  const CoughPrototypeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final s = ref.watch(coughPrototypeProvider);
    final controller = ref.read(coughPrototypeProvider.notifier);
    final caps = s.capabilities;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.prototypeTitle),
        actions: const [LanguageSwitch()],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSizes.gutter),
          children: [
            if (caps != null) ...[
              Text(
                l10n.deviceLine(caps.manufacturer, caps.model, caps.androidVersion),
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 4),
              Text(
                caps.unprocessedSupported ? l10n.unprocessedYes : l10n.unprocessedNo,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: caps.unprocessedSupported ? AppColors.good : AppColors.warning,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),
            ],
            if (s.permission == MicPermission.denied || s.permission == MicPermission.permanentlyDenied)
              _Banner(
                icon: Icons.mic_off,
                text: s.permission == MicPermission.permanentlyDenied
                    ? l10n.micPermissionBlocked
                    : l10n.micPermissionOff,
                onTap: s.permission == MicPermission.permanentlyDenied
                    ? controller.openSettings
                    : controller.requestPermission,
              ),
            if (s.errorCode != null)
              _Banner(
                icon: Icons.error_outline,
                text: _errorText(l10n, s.errorCode!),
                actionLabel: l10n.dismiss,
                onTap: controller.dismissError,
              ),
            const RecorderPanel(),
            const SizedBox(height: 32),
            Text(l10n.recordingsTitle, style: theme.textTheme.titleLarge),
            const SizedBox(height: 12),
            if (s.recordings.isEmpty)
              Text(l10n.noRecordings, style: theme.textTheme.bodyMedium)
            else
              for (final info in s.recordings) RecordingCard(key: ValueKey(info.file.path), info: info),
          ],
        ),
      ),
    );
  }

  static String _errorText(AppLocalizations l10n, String code) => switch (code) {
    'no_permission' => l10n.errorNoPermission,
    'mic_busy' => l10n.errorMicBusy,
    'mic_unavailable' => l10n.errorMicUnavailable,
    'unsupported_format' => l10n.errorUnsupported,
    'file_exists' => l10n.errorFileExists,
    'record_failed' => l10n.errorRecordFailed,
    _ => l10n.errorGeneric(code),
  };
}

class _Banner extends StatelessWidget {
  const _Banner({required this.icon, required this.text, required this.onTap, this.actionLabel});

  final IconData icon;
  final String text;
  final VoidCallback onTap;
  final String? actionLabel;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Material(
        color: const Color(0xFFFDECEA),
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: AppColors.bad, width: 2),
          borderRadius: BorderRadius.circular(12),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSizes.touchTarget),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Icon(icon, color: AppColors.bad, size: 32),
                  const SizedBox(width: 12),
                  Expanded(child: Text(text, style: Theme.of(context).textTheme.bodyMedium)),
                  if (actionLabel != null) ...[
                    const SizedBox(width: 8),
                    Text(
                      actionLabel!,
                      style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.bad),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
