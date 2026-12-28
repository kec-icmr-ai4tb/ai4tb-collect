import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/i18n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui/app_scaffold.dart';

/// Hidden screen (tap the version on Home 7 times) for checking the phone itself.
class DevToolsScreen extends StatelessWidget {
  const DevToolsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppScaffold(
      title: Text(l10n.devToolsTitle),
      body: ListView(
        padding: const EdgeInsets.all(AppSizes.gutter),
        children: [
          Text(l10n.devToolsHint, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () => context.push('/dev/cough-test'),
            icon: const Icon(Icons.mic),
            label: Text(l10n.homeCoughTest),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => context.push('/dev/style'),
            icon: const Icon(Icons.palette_rounded),
            label: Text(l10n.devStyleGallery),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => context.push('/dev/scan-test'),
            icon: const Icon(Icons.document_scanner_rounded),
            label: Text(l10n.devScanTest),
          ),
        ],
      ),
    );
  }
}
