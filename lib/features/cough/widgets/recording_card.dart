import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/audio/audio_providers.dart';
import '../../../core/i18n/app_localizations.dart';
import '../../../core/storage/recording_files.dart';
import '../cough_prototype_controller.dart';
import '../recording_facts.dart';
import '../recording_info.dart';

class RecordingCard extends ConsumerWidget {
  const RecordingCard({super.key, required this.info});

  final RecordingInfo info;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final busy = ref.watch(coughPrototypeProvider.select((s) => s.busy));
    final playing = ref.watch(playbackProvider) == info.file.path;
    final recordedAt = info.recordedAt;
    final facts = RecordingFacts.fromInfo(info);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(info.name, style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(
              [
                info.type == RecordingType.ambient ? l10n.typeAmbient : l10n.typeSolicited,
                if (recordedAt != null)
                  l10n.recordedAt(DateFormat('dd-MM-yyyy HH:mm:ss', 'en').format(recordedAt)),
              ].join(' · '),
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            FormatStatusLine(facts: facts),
            const SizedBox(height: 8),
            RecordingFactsTable(facts: facts),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: busy ? null : () => ref.read(playbackProvider.notifier).toggle(info.file.path),
                    icon: Icon(playing ? Icons.stop : Icons.play_arrow),
                    label: Text(playing ? l10n.stopPlayback : l10n.play),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: busy
                        ? null
                        : () => SharePlus.instance.share(
                            ShareParams(files: [XFile(info.file.path, mimeType: 'audio/wav')]),
                          ),
                    icon: const Icon(Icons.share),
                    label: Text(l10n.share),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
