import 'package:material_ui/material_ui.dart';

import '../../core/db/app_database.dart';
import '../../core/i18n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import 'recording_info.dart';

/// The measured details of one saved WAV, from a file on disk or from the database.
class RecordingFacts {
  const RecordingFacts({
    required this.sizeBytes,
    required this.sha256,
    required this.formatOk,
    required this.levelsMeasured,
    this.headerError,
    this.formatName,
    this.sampleRate,
    this.bitsPerSample,
    this.channels,
    this.durationSeconds,
    this.audioSource,
    this.autoGain,
    this.noiseSuppression,
    this.echoCancellation,
    this.peakDbfs,
    this.rmsDbfs,
    this.clippingPercent,
    this.stopReason,
  });

  factory RecordingFacts.fromInfo(RecordingInfo info) {
    final header = info.header;
    final levels = info.levels;
    final start = info.start;
    double? finite(double? v) => v != null && v.isFinite ? v : null;
    return RecordingFacts(
      sizeBytes: info.sizeBytes,
      sha256: info.sha256,
      formatOk: info.formatOk,
      levelsMeasured: levels != null,
      headerError: header == null ? (info.headerError ?? '') : null,
      formatName: header?.formatName,
      sampleRate: header?.sampleRate,
      bitsPerSample: header?.bitsPerSample,
      channels: header?.channels,
      durationSeconds: header?.durationSeconds,
      audioSource: start?.audioSource,
      autoGain: start?.effects['autoGain'],
      noiseSuppression: start?.effects['noiseSuppressor'],
      echoCancellation: start?.effects['echoCanceler'],
      peakDbfs: finite(levels?.peakDbfs),
      rmsDbfs: finite(levels?.rmsDbfs),
      clippingPercent: levels?.clippingPercent,
      stopReason: info.stopReason,
    );
  }

  factory RecordingFacts.fromRow(AudioAttemptRow row) => RecordingFacts(
    sizeBytes: row.fileSizeBytes,
    sha256: row.sha256,
    formatOk: row.formatOk,
    levelsMeasured: row.clippingPercent != null,
    headerError: row.sampleRate == null ? (row.headerError ?? '') : null,
    formatName: row.audioFormat,
    sampleRate: row.sampleRate,
    bitsPerSample: row.bitsPerSample,
    channels: row.channels,
    durationSeconds: row.durationSeconds,
    audioSource: row.audioSource,
    autoGain: row.autoGain,
    noiseSuppression: row.noiseSuppression,
    echoCancellation: row.echoCancellation,
    peakDbfs: row.peakDbfs,
    rmsDbfs: row.rmsDbfs,
    clippingPercent: row.clippingPercent,
    stopReason: row.stopReason,
  );

  final int sizeBytes;
  final String sha256;
  final bool formatOk;

  /// True when peak, RMS and clipping were measured. A null peak then means digital silence.
  final bool levelsMeasured;

  /// Non-null when the header could not be read.
  final String? headerError;
  final String? formatName;
  final int? sampleRate;
  final int? bitsPerSample;
  final int? channels;
  final double? durationSeconds;
  final String? audioSource;
  final String? autoGain;
  final String? noiseSuppression;
  final String? echoCancellation;
  final double? peakDbfs;
  final double? rmsDbfs;
  final double? clippingPercent;
  final String? stopReason;
}

/// "✓ Correct format" (or the problem), in colour and words.
class FormatStatusLine extends StatelessWidget {
  const FormatStatusLine({super.key, required this.facts});

  final RecordingFacts facts;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (text, color) = switch (facts) {
      RecordingFacts(headerError: final error?) => (l10n.headerUnreadable(error), AppColors.bad),
      RecordingFacts(formatOk: true) => (l10n.formatOk, AppColors.good),
      _ => (l10n.formatBad, AppColors.bad),
    };
    return Text(
      text,
      style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: color, fontWeight: FontWeight.w700),
    );
  }
}

/// All the stored details of a recording, one per row.
class RecordingFactsTable extends StatelessWidget {
  const RecordingFactsTable({super.key, required this.facts, this.extraRows = const []});

  final RecordingFacts facts;

  /// Rows added at the end, e.g. the quality-check results.
  final List<(String, String)> extraRows;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final f = facts;

    String effect(String? value) => switch (value) {
      'off' => l10n.effectOff,
      'not_present' => l10n.effectNotPresent,
      'still_on' => l10n.effectStillOn,
      _ => l10n.effectUnknown,
    };

    String db(double? value) => value == null ? l10n.silent : l10n.valueDb(value.toStringAsFixed(1));

    final rows = <(String, String)>[
      if (f.headerError == null) ...[
        (l10n.labelFormat, f.formatName ?? l10n.unknownValue),
        (l10n.labelSampleRate, l10n.valueHz('${f.sampleRate}')),
        (l10n.labelBits, l10n.valueBits('${f.bitsPerSample}')),
        (l10n.labelChannels, f.channels == 1 ? l10n.channelsMono : l10n.channelsOther('${f.channels}')),
        (l10n.labelDuration, l10n.valueSeconds((f.durationSeconds ?? 0).toStringAsFixed(2))),
      ],
      (l10n.labelSize, l10n.valueKb((f.sizeBytes / 1024).toStringAsFixed(1))),
      (
        l10n.labelSource,
        switch (f.audioSource) {
          'UNPROCESSED' => l10n.sourceUnprocessed,
          'VOICE_RECOGNITION' => l10n.sourceVoiceRecognition,
          _ => l10n.unknownValue,
        },
      ),
      (l10n.labelAutoGain, effect(f.autoGain)),
      (l10n.labelNoise, effect(f.noiseSuppression)),
      (l10n.labelEcho, effect(f.echoCancellation)),
      if (f.levelsMeasured) ...[
        (l10n.labelPeak, db(f.peakDbfs)),
        (l10n.labelRms, db(f.rmsDbfs)),
        (l10n.labelClipping, l10n.valuePercent((f.clippingPercent ?? 0).toStringAsFixed(2))),
      ],
      (
        l10n.labelStopped,
        switch (f.stopReason) {
          'max_duration' => l10n.stopMaxDuration,
          'stopped' => l10n.stopManual,
          'error' => l10n.stopError,
          'app_hidden' => l10n.stopAppHidden,
          _ => l10n.unknownValue,
        },
      ),
      (l10n.labelChecksum, '${f.sha256.substring(0, 16)}…'),
      ...extraRows,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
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
                  child: Text(value, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
