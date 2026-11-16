import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import '../../../core/audio/audio_providers.dart';
import '../../../core/audio/cough_quality.dart';
import '../../../core/db/app_database.dart';
import '../../../core/db/audio_repository.dart';
import '../../../core/i18n/app_localizations.dart';
import '../../../core/storage/media_dirs.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/ui/message_banner.dart';
import '../../visit/visit_controller.dart';
import '../../visit/widgets/visit_parts.dart';
import '../cough_step_controller.dart';
import '../recording_facts.dart';
import 'recorder_panel.dart';

/// Flag reasons for using a recording that failed the check. Stored as codes.
abstract final class FlagReasons {
  static const cannotCough = 'cannot_cough_more';
  static const weakCough = 'weak_cough';
  static const noQuietPlace = 'no_quiet_place';
  static const other = 'other';
}

String _flagReasonText(AppLocalizations l10n, String? code) => switch (code) {
  FlagReasons.cannotCough => l10n.flagReasonCannotCough,
  FlagReasons.weakCough => l10n.flagReasonWeakCough,
  FlagReasons.noQuietPlace => l10n.flagReasonNoQuietPlace,
  _ => l10n.flagReasonOther,
};

String _flagText(AppLocalizations l10n, String flag) => switch (flag) {
  QualityFlags.clipping => l10n.flagClipping,
  QualityFlags.tooQuiet => l10n.flagTooQuiet,
  QualityFlags.fewCoughs => l10n.flagFewCoughs,
  QualityFlags.noisy => l10n.flagNoisy,
  QualityFlags.formatInvalid => l10n.flagFormat,
  _ => flag,
};

List<String> _flags(AudioAttemptRow row) =>
    (row.qualityFlags ?? '').split(',').where((f) => f.isNotEmpty).toList();

String _rejectReasonText(AppLocalizations l10n, String? reason) => switch (reason) {
  RejectReasons.reRecorded => l10n.reasonReRecorded,
  RejectReasons.replaced => l10n.reasonReplaced,
  RejectReasons.workerRetry || null => l10n.reasonWorkerRetry,
  final flags => flags.split(',').map((f) => _flagText(l10n, f)).join(' '),
};

/// The cough step: instructions, the quiet-room sample, the cough recording with its
/// quality check, and every recording made for this participant.
class CoughStepSection extends ConsumerWidget {
  const CoughStepSection({super.key, required this.visitId, required this.state, required this.beforeRecord});

  final String visitId;
  final VisitState state;

  /// Waits until the checklist answers are saved.
  final Future<void> Function() beforeRecord;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cough = ref.watch(coughStepProvider(visitId));
    final controller = ref.read(coughStepProvider(visitId).notifier);
    final step = state.currentStep;
    final settings = step.cough!;
    final ready = state.status.missing.isEmpty && state.status.invalid.isEmpty;
    final attempts = state.attempts;
    final ambient = attemptInUse(attempts, AttemptType.ambient);
    final solicited = [for (final a in attempts) if (a.type == AttemptType.solicited) a];
    final pending = solicited.where((a) => a.status == AttemptStatus.pending).lastOrNull;
    final used = attemptInUse(attempts, AttemptType.solicited);
    String secs(double s) => s == s.roundToDouble() ? s.toInt().toString() : s.toString();

    Future<void> record(String type) async {
      await beforeRecord();
      await controller.record(
        type: type,
        maxSeconds: type == AttemptType.ambient ? settings.ambientSeconds : settings.coughSeconds,
        environment: {for (final q in step.questions) q.key: state.values[q.key]},
        formVersion: state.form.version,
      );
    }

    final List<Widget> recorder;
    if (cough.phase == CoughPhase.analyzing) {
      recorder = [
        const SizedBox(height: 24),
        const Center(child: CircularProgressIndicator()),
        const SizedBox(height: 12),
        Text(l10n.saving, textAlign: TextAlign.center, style: theme.textTheme.titleMedium),
      ];
    } else if (cough.busy) {
      final remaining = math.max(0.0, cough.maxSeconds - cough.elapsedSeconds);
      recorder = [
        Text(
          cough.activeType == AttemptType.ambient ? l10n.ambientPrompt : l10n.coughPrompt,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleLarge,
        ),
        const SizedBox(height: 20),
        Center(child: CountdownRing(fraction: remaining / cough.maxSeconds, secondsLeft: remaining)),
        const SizedBox(height: 20),
        LevelBar(peak: cough.level),
        const SizedBox(height: 20),
        FilledButton.icon(
          style: FilledButton.styleFrom(backgroundColor: AppColors.bad),
          onPressed: controller.stop,
          icon: const Icon(Icons.stop),
          label: Text(l10n.stop),
        ),
      ];
    } else if (!ready) {
      recorder = [InfoBox(children: [Text(l10n.coughAnswerFirst, style: theme.textTheme.bodyMedium)])];
    } else {
      recorder = [
        Text(l10n.ambientSection(secs(settings.ambientSeconds)), style: theme.textTheme.titleMedium),
        const SizedBox(height: 4),
        if (ambient == null) ...[
          Text(l10n.ambientSectionHint, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () => record(AttemptType.ambient),
            icon: const Icon(Icons.graphic_eq),
            label: Text(l10n.recordAmbientSeconds(secs(settings.ambientSeconds))),
          ),
        ] else ...[
          Text(l10n.ambientRecorded, style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.good, fontWeight: FontWeight.w700)),
          if (_flags(ambient).isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(l10n.ambientNoisy, style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.warning, fontWeight: FontWeight.w600)),
            ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => record(AttemptType.ambient),
              icon: const Icon(Icons.refresh),
              label: Text(l10n.recordAmbientAgain),
            ),
          ),
          const SizedBox(height: 16),
          Text(l10n.coughSection(secs(settings.coughSeconds)), style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          if (pending != null)
            _PendingResult(
              visitId: visitId,
              attempt: pending,
              solicitedCount: solicited.length,
              maxAttempts: settings.maxAttempts,
            )
          else ...[
            if (used != null)
              InfoBox(
                color: const Color(0xFFE6F2E9),
                border: AppColors.good,
                children: [
                  Text(
                    used.status == AttemptStatus.acceptedFlagged
                        ? l10n.coughAcceptedFlagged(_flagReasonText(l10n, used.statusReason))
                        : l10n.coughAccepted,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: used.status == AttemptStatus.acceptedFlagged ? AppColors.warning : AppColors.good,
                    ),
                  ),
                  Text(used.fileName, style: theme.textTheme.bodySmall),
                ],
              )
            else
              Text(l10n.coughSectionHint, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 16),
            if (used != null)
              OutlinedButton.icon(
                onPressed: () => record(AttemptType.solicited),
                icon: const Icon(Icons.mic),
                label: Text(l10n.recordAgain),
              )
            else
              _BigRecordButton(
                label: l10n.recordCoughSeconds(secs(settings.coughSeconds)),
                attempt: solicited.length + 1,
                onPressed: () => record(AttemptType.solicited),
              ),
          ],
        ],
      ];
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (cough.permission == MicPermission.denied || cough.permission == MicPermission.permanentlyDenied)
          MessageBanner(
            icon: Icons.mic_off,
            text: cough.permission == MicPermission.permanentlyDenied ? l10n.micPermissionBlocked : l10n.micPermissionOff,
            onTap: cough.permission == MicPermission.permanentlyDenied ? controller.openSettings : controller.requestPermission,
          ),
        if (cough.errorCode case final code?)
          MessageBanner(
            icon: Icons.error_outline,
            text: _errorText(l10n, code),
            actionLabel: l10n.dismiss,
            onTap: controller.dismissError,
          ),
        ...recorder,
        if (attempts.isNotEmpty) ...[
          const SizedBox(height: 32),
          Text(l10n.allRecordings, style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          for (final a in attempts.reversed) _AttemptTile(key: ValueKey(a.id), visitId: visitId, attempt: a, busy: cough.busy),
        ],
      ],
    );
  }

  static String _errorText(AppLocalizations l10n, String code) => switch (code) {
    'no_permission' => l10n.errorNoPermission,
    'mic_busy' => l10n.errorMicBusy,
    'mic_unavailable' => l10n.errorMicUnavailable,
    'unsupported_format' => l10n.errorUnsupported,
    'file_exists' => l10n.errorFileExists,
    'record_failed' => l10n.errorRecordFailed,
    'save_failed' => l10n.errorSaveFailed,
    _ => l10n.errorGeneric(code),
  };
}

/// "Before you record": distance, posture, mask, quiet room.
class CoughPrepareCard extends StatelessWidget {
  const CoughPrepareCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: InfoBox(
        children: [
          Text(l10n.coughPrepTitle, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          TipLine(icon: Icons.straighten, text: l10n.coughPrepDistance),
          TipLine(icon: Icons.event_seat, text: l10n.coughPrepSeated),
          TipLine(icon: Icons.masks_outlined, text: l10n.coughPrepMask),
          TipLine(icon: Icons.volume_off, text: l10n.coughPrepQuiet),
        ],
      ),
    );
  }
}

class _BigRecordButton extends StatelessWidget {
  const _BigRecordButton({required this.label, required this.attempt, required this.onPressed});

  final String label;
  final int attempt;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Column(
      children: [
        Semantics(
          button: true,
          label: label,
          child: SizedBox.square(
            dimension: 150,
            child: FilledButton(
              style: FilledButton.styleFrom(
                shape: const CircleBorder(),
                backgroundColor: AppColors.bad,
                padding: EdgeInsets.zero,
              ),
              onPressed: onPressed,
              child: const Icon(Icons.mic, size: 64),
            ),
          ),
        ),
        const SizedBox(height: 8),
        ExcludeSemantics(
          child: GestureDetector(
            onTap: onPressed,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text(label, textAlign: TextAlign.center, style: theme.textTheme.titleMedium),
            ),
          ),
        ),
        Text(l10n.attemptNumber('$attempt'), style: theme.textTheme.bodySmall),
      ],
    );
  }
}

/// The traffic light for one recording.
class QualityBadge extends StatelessWidget {
  const QualityBadge({super.key, required this.quality});

  final String? quality;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (text, color) = switch (quality) {
      'good' => (l10n.qualityGood, AppColors.good),
      'check' => (l10n.qualityCheck, AppColors.warning),
      _ => (l10n.qualityRetry, AppColors.bad),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(20)),
      child: Text(text, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 18)),
    );
  }
}

/// The result of the latest cough recording, with Accept / Record again.
class _PendingResult extends ConsumerWidget {
  const _PendingResult({
    required this.visitId,
    required this.attempt,
    required this.solicitedCount,
    required this.maxAttempts,
  });

  final String visitId;
  final AudioAttemptRow attempt;
  final int solicitedCount;
  final int maxAttempts;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final controller = ref.read(coughStepProvider(visitId).notifier);
    final failed = attempt.quality == QualityLevel.retry.name;
    final mayFlag = failed && solicitedCount >= maxAttempts;
    final flags = _flags(attempt);

    Future<void> useFlagged() async {
      final reason = await pickReason(
        context,
        title: l10n.flaggedTitle,
        reasons: [
          (FlagReasons.cannotCough, l10n.flagReasonCannotCough),
          (FlagReasons.weakCough, l10n.flagReasonWeakCough),
          (FlagReasons.noQuietPlace, l10n.flagReasonNoQuietPlace),
          (FlagReasons.other, l10n.flagReasonOther),
        ],
      );
      if (reason != null) await controller.acceptFlagged(attempt.id, reason);
    }

    return Card(
      margin: const EdgeInsets.only(top: 8),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text(l10n.attemptNumber('${attempt.attempt}'), style: theme.textTheme.titleMedium)),
                QualityBadge(quality: attempt.quality),
              ],
            ),
            const SizedBox(height: 8),
            if (attempt.coughCount != null)
              Text(l10n.coughsDetected('${attempt.coughCount}'), style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700)),
            for (final f in flags)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  '${QualityFlags.red.contains(f) ? '✕' : '⚠'} ${_flagText(l10n, f)}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: QualityFlags.red.contains(f) ? AppColors.bad : AppColors.warning,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            const SizedBox(height: 8),
            _PlayButton(fileName: attempt.fileName),
            _Details(attempt: attempt),
            const SizedBox(height: 8),
            if (!failed) ...[
              FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: AppColors.good),
                onPressed: () => controller.accept(attempt.id),
                icon: const Icon(Icons.check),
                label: Text(l10n.acceptRecording),
              ),
              const SizedBox(height: 8),
            ],
            OutlinedButton.icon(
              onPressed: () => controller.recordAgain(attempt.id),
              icon: const Icon(Icons.refresh),
              label: Text(l10n.recordAgain),
            ),
            if (mayFlag) ...[
              const SizedBox(height: 12),
              Text(l10n.useFlaggedHint('$maxAttempts'), style: theme.textTheme.bodySmall),
              const SizedBox(height: 6),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.warning,
                  side: const BorderSide(color: AppColors.warning, width: 2),
                ),
                onPressed: useFlagged,
                icon: const Icon(Icons.flag_outlined),
                label: Text(l10n.useFlagged),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// One line in "All recordings for this participant".
class _AttemptTile extends ConsumerWidget {
  const _AttemptTile({super.key, required this.visitId, required this.attempt, required this.busy});

  final String visitId;
  final AudioAttemptRow attempt;
  final bool busy;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final a = attempt;
    final (statusText, statusColor) = switch (a.status) {
      AttemptStatus.pending => (l10n.statusPending, Colors.black87),
      AttemptStatus.accepted => ('✓ ${l10n.statusAccepted}', AppColors.good),
      AttemptStatus.acceptedFlagged => ('⚠ ${l10n.statusFlagged}: ${_flagReasonText(l10n, a.statusReason)}', AppColors.warning),
      _ => (l10n.statusRejected(_rejectReasonText(l10n, a.statusReason)), Colors.black54),
    };

    Future<void> delete() async {
      final ok = await confirmDanger(
        context,
        title: l10n.deleteRecordingTitle,
        body: l10n.deleteRecordingBody,
        action: l10n.delete,
      );
      if (ok) await ref.read(coughStepProvider(visitId).notifier).deleteTestAttempt(a);
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text(a.fileName, style: theme.textTheme.titleMedium)),
                if (a.type == AttemptType.solicited) QualityBadge(quality: a.quality),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              [
                a.type == AttemptType.ambient ? l10n.typeAmbient : l10n.typeSolicited,
                if (a.coughCount != null && a.type == AttemptType.solicited) l10n.coughsDetected('${a.coughCount}'),
              ].join(' · '),
              style: theme.textTheme.bodySmall,
            ),
            Text(statusText, style: theme.textTheme.bodyMedium?.copyWith(color: statusColor, fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(child: _PlayButton(fileName: a.fileName, enabled: !busy)),
                if (a.isTest) ...[
                  const SizedBox(width: 8),
                  IconButton(
                    tooltip: l10n.deleteTestItem,
                    onPressed: busy ? null : delete,
                    icon: const Icon(Icons.delete_outline, color: AppColors.bad, size: 30),
                  ),
                ],
              ],
            ),
            _Details(attempt: a),
          ],
        ),
      ),
    );
  }
}

class _PlayButton extends ConsumerWidget {
  const _PlayButton({required this.fileName, this.enabled = true});

  final String fileName;
  final bool enabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final dirs = ref.watch(mediaDirsProvider).value;
    final path = dirs == null ? null : p.join(dirs.recordings.path, fileName);
    final playing = path != null && ref.watch(playbackProvider) == path;
    return OutlinedButton.icon(
      onPressed: !enabled || path == null ? null : () => ref.read(playbackProvider.notifier).toggle(path),
      icon: Icon(playing ? Icons.stop : Icons.play_arrow),
      label: Text(playing ? l10n.stopPlayback : l10n.play),
    );
  }
}

/// "Show all details": every stored measurement of the recording.
class _Details extends StatefulWidget {
  const _Details({required this.attempt});

  final AudioAttemptRow attempt;

  @override
  State<_Details> createState() => _DetailsState();
}

class _DetailsState extends State<_Details> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final a = widget.attempt;
    final facts = RecordingFacts.fromRow(a);
    final time = DateFormat('dd-MM-yyyy HH:mm:ss', 'en').format(a.recordedAt.toLocal());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () => setState(() => _open = !_open),
            icon: Icon(_open ? Icons.expand_less : Icons.expand_more),
            label: Text(_open ? l10n.hideDetails : l10n.showDetails),
          ),
        ),
        if (_open) ...[
          FormatStatusLine(facts: facts),
          const SizedBox(height: 6),
          RecordingFactsTable(
            facts: facts,
            extraRows: [
              (l10n.labelRecordedAt, time),
              if (a.noiseDbfs != null) (l10n.labelBackground, l10n.valueDb(a.noiseDbfs!.toStringAsFixed(1))),
              if (a.type == AttemptType.solicited) ...[
                (l10n.labelCoughs, '${a.coughCount ?? '–'}'),
                (l10n.labelQuality, qualityText(l10n, a.quality)),
              ],
            ],
          ),
        ],
      ],
    );
  }
}

String qualityText(AppLocalizations l10n, String? quality) => switch (quality) {
  'good' => l10n.qualityGood,
  'check' => l10n.qualityCheck,
  _ => l10n.qualityRetry,
};
