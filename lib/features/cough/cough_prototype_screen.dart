import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/audio/audio_providers.dart';
import '../../core/i18n/app_localizations.dart';
import '../../core/i18n/language_switch.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui/message_banner.dart';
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
              MessageBanner(
                icon: Icons.mic_off,
                text: s.permission == MicPermission.permanentlyDenied
                    ? l10n.micPermissionBlocked
                    : l10n.micPermissionOff,
                onTap: s.permission == MicPermission.permanentlyDenied
                    ? controller.openSettings
                    : controller.requestPermission,
              ),
            if (s.errorCode != null)
              MessageBanner(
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
