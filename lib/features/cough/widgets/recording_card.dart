import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/i18n/app_localizations.dart';
import '../../../core/storage/recording_files.dart';
import '../../../core/theme/app_theme.dart';
import '../cough_prototype_controller.dart';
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
    final header = info.header;
    final levels = info.levels;
    final start = info.start;
    final recordedAt = info.recordedAt;

    String effect(String key) => switch (start?.effects[key]) {
      'off' => l10n.effectOff,
      'not_present' => l10n.effectNotPresent,
      'still_on' => l10n.effectStillOn,
      _ => l10n.effectUnknown,
    };

    String db(double value) => value.isFinite ? l10n.valueDb(value.toStringAsFixed(1)) : l10n.silent;

    final rows = <(String, String)>[
      if (header != null) ...[
        (l10n.labelFormat, header.formatName),
        (l10n.labelSampleRate, l10n.valueHz(header.sampleRate.toString())),
        (l10n.labelBits, l10n.valueBits(header.bitsPerSample.toString())),
        (
          l10n.labelChannels,
          header.channels == 1 ? l10n.channelsMono : l10n.channelsOther(header.channels.toString()),
        ),
        (l10n.labelDuration, l10n.valueSeconds(header.durationSeconds.toStringAsFixed(2))),
      ],
      (l10n.labelSize, l10n.valueKb((info.sizeBytes / 1024).toStringAsFixed(1))),
      (
        l10n.labelSource,
        switch (start?.audioSource) {
          'UNPROCESSED' => l10n.sourceUnprocessed,
          'VOICE_RECOGNITION' => l10n.sourceVoiceRecognition,
          _ => l10n.unknownValue,
        },
      ),
      (l10n.labelAutoGain, effect('autoGain')),
      (l10n.labelNoise, effect('noiseSuppressor')),
      (l10n.labelEcho, effect('echoCanceler')),
      if (levels != null) ...[
        (l10n.labelPeak, db(levels.peakDbfs)),
        (l10n.labelRms, db(levels.rmsDbfs)),
        (l10n.labelClipping, l10n.valuePercent(levels.clippingPercent.toStringAsFixed(2))),
      ],
      (
        l10n.labelStopped,
        switch (info.stopReason) {
          'max_duration' => l10n.stopMaxDuration,
          'stopped' => l10n.stopManual,
          'error' => l10n.stopError,
          _ => l10n.unknownValue,
        },
      ),
      (l10n.labelChecksum, '${info.sha256.substring(0, 16)}…'),
    ];

    final (statusText, statusColor) = switch ((header, info.formatOk)) {
      (null, _) => (l10n.headerUnreadable(info.headerError ?? ''), AppColors.bad),
      (_, true) => (l10n.formatOk, AppColors.good),
      (_, false) => (l10n.formatBad, AppColors.bad),
    };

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
            Text(
              statusText,
              style: theme.textTheme.bodyLarge?.copyWith(color: statusColor, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            for (final (label, value) in rows)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 5, child: Text(label, style: theme.textTheme.bodySmall)),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 6,
                      child: Text(
                        value,
                        style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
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
