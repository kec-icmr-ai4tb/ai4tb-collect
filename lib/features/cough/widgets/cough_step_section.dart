import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import '../../../core/audio/audio_providers.dart';
import '../../../core/audio/cough_quality.dart';
import '../../../core/db/app_database.dart';
import '../../../core/db/audio_repository.dart';
import '../../../core/forms/form_definition.dart';
import '../../../core/i18n/app_localizations.dart';
import '../../../core/storage/media_dirs.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/ui/empty_state.dart';
import '../../../core/ui/illustrations.dart';
import '../../../core/ui/message_banner.dart';
import '../../../core/ui/motion.dart';
import '../../visit/visit_controller.dart';
import '../../visit/widgets/visit_parts.dart';
import '../cough_step_controller.dart';
import '../recording_facts.dart';
import 'cough_guide.dart';
import 'cough_live.dart';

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
  QualityFlags.interrupted => l10n.flagInterrupted,
  _ => flag,
};

List<String> _flags(AudioAttemptRow row) => (row.qualityFlags ?? '').split(',').where((f) => f.isNotEmpty).toList();

String _rejectReasonText(AppLocalizations l10n, String? reason) => switch (reason) {
  RejectReasons.reRecorded => l10n.reasonReRecorded,
  RejectReasons.replaced => l10n.reasonReplaced,
  RejectReasons.workerRetry || null => l10n.reasonWorkerRetry,
  final flags => flags.split(',').map((f) => _flagText(l10n, f)).join(' '),
};

/// The cough step: the picture guide (before the first attempt), the "before you
/// start" checklist, the record button (3 s of silence, then the cough), the live
/// recording, the result with its traffic light, and every recording made.
class CoughStepSection extends ConsumerStatefulWidget {
  const CoughStepSection({
    super.key,
    required this.visitId,
    required this.state,
    required this.checklist,
    required this.beforeRecord,
  });

  final String visitId;
  final VisitState state;

  /// The step's questions (room quiet, fan off, mask, talking, place), already built.
  final List<Widget> checklist;

  /// Waits until the checklist answers are saved.
  final Future<void> Function() beforeRecord;

  @override
  ConsumerState<CoughStepSection> createState() => _CoughStepSectionState();
}

class _CoughStepSectionState extends ConsumerState<CoughStepSection> {
  /// Null: open before the first attempt only. True/false: the worker opened or closed it.
  bool? _guide;

  /// The worker wants another recording although one is already in use.
  bool _again = false;

  bool _showAll = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final s = widget.state;
    final cough = ref.watch(coughStepProvider(widget.visitId));
    final controller = ref.read(coughStepProvider(widget.visitId).notifier);
    final settings = s.currentStep.cough!;
    final ready = s.status.missing.isEmpty && s.status.invalid.isEmpty;
    final attempts = s.attempts;
    final solicited = [for (final a in attempts) if (a.type == AttemptType.solicited) a];
    final pending = solicited.where((a) => a.status == AttemptStatus.pending).lastOrNull;
    final used = attemptInUse(attempts, AttemptType.solicited);
    final sexKey = s.form.questionWithRole(QuestionRoles.sex)?.key;
    final pictures = Illustrations.forSex(sexKey == null ? null : s.values[sexKey]);
    final guideOpen = _guide ?? solicited.isEmpty;
    String secs(double v) => v == v.roundToDouble() ? v.toInt().toString() : v.toString();

    Future<void> start() async {
      await widget.beforeRecord();
      setState(() => _again = false);
      await controller.recordBoth(
        ambientSeconds: settings.ambientSeconds,
        coughSeconds: settings.coughSeconds,
        environment: {for (final q in s.currentStep.questions) q.key: s.values[q.key]},
        formVersion: s.form.version,
      );
    }

    final Widget main;
    if (cough.busy) {
      main = LiveRecording(state: cough, onStop: controller.stop);
    } else if (guideOpen) {
      main = CoughGuide(pictures: pictures, onDone: () => setState(() => _guide = false));
    } else if (pending != null) {
      main = _ResultCard(
        visitId: widget.visitId,
        attempt: pending,
        pictures: pictures,
        solicitedCount: solicited.length,
        maxAttempts: settings.maxAttempts,
      );
    } else if (used != null && !_again) {
      main = _SavedCard(attempt: used, attempts: solicited, onAgain: () => setState(() => _again = true));
    } else {
      main = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.coughBeforeStart, style: theme.textTheme.titleMedium),
          const SizedBox(height: 10),
          ...widget.checklist,
          if (!ready)
            InfoBox(children: [Text(l10n.coughAnswerFirst, style: theme.textTheme.bodyMedium)])
          else
            RecordButton(onPressed: start, ambientSeconds: secs(settings.ambientSeconds), coughSeconds: secs(settings.coughSeconds)),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (cough.permission == MicPermission.denied || cough.permission == MicPermission.permanentlyDenied)
          EmptyState(
            picture: Illustrations.micOff,
            message: cough.permission == MicPermission.permanentlyDenied ? l10n.micPermissionBlocked : l10n.micPermissionOff,
            action: l10n.permissionTurnOn,
            actionIcon: Icons.mic_rounded,
            onAction: cough.permission == MicPermission.permanentlyDenied ? controller.openSettings : controller.requestPermission,
          ),
        if (cough.errorCode case final code?)
          MessageBanner(
            icon: Icons.error_outline_rounded,
            text: _errorText(l10n, code),
            actionLabel: l10n.dismiss,
            onTap: controller.dismissError,
          ),
        if (!cough.busy && !guideOpen)
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.attemptNumber('${solicited.length + (pending == null ? 1 : 0)}'),
                  style: theme.textTheme.titleSmall?.copyWith(color: AppColors.primary),
                ),
              ),
              TextButton.icon(
                onPressed: () => setState(() => _guide = true),
                icon: const Icon(Icons.play_circle_rounded),
                label: Text(l10n.guideSeeAgain),
              ),
            ],
          ),
        main,
        if (attempts.isNotEmpty && !cough.busy) ...[
          const SizedBox(height: 24),
          TextButton(
            onPressed: () => setState(() => _showAll = !_showAll),
            child: Row(
              children: [
                Icon(_showAll ? Icons.expand_less_rounded : Icons.expand_more_rounded),
                const SizedBox(width: 8),
                Expanded(child: Text('${l10n.allRecordings} (${attempts.length})')),
              ],
            ),
          ),
          Reveal(
            visible: _showAll,
            child: Column(
              children: [
                for (final a in attempts.reversed)
                  _AttemptTile(key: ValueKey(a.id), visitId: widget.visitId, attempt: a, busy: cough.busy),
              ],
            ),
          ),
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
    'external_mic' => l10n.errorExternalMic,
    'app_hidden' => l10n.errorAppHidden,
    'save_failed' => l10n.errorSaveFailed,
    _ => l10n.errorGeneric(code),
  };
}

/// The traffic light for one recording: word, icon and colour together.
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

/// What a result means in plain words, and which picture shows the fix.
({String title, String message, Illustration? picture}) _explain(AppLocalizations l10n, AudioAttemptRow a, CoughPictures pictures) {
  final flags = _flags(a);
  if (flags.contains(QualityFlags.formatInvalid)) return (title: l10n.resFormatTitle, message: l10n.resFormatMsg, picture: null);
  if (flags.contains(QualityFlags.interrupted)) {
    return (title: l10n.resInterruptedTitle, message: l10n.resInterruptedMsg, picture: null);
  }
  if (flags.contains(QualityFlags.clipping)) return (title: l10n.resLoudTitle, message: l10n.resLoudMsg, picture: pictures.tooLoud);
  if (flags.contains(QualityFlags.tooQuiet)) return (title: l10n.resQuietTitle, message: l10n.resQuietMsg, picture: pictures.tooQuiet);
  if (flags.contains(QualityFlags.fewCoughs)) return (title: l10n.resFewTitle, message: l10n.resFewMsg, picture: pictures.strong);
  if (flags.contains(QualityFlags.noisy)) return (title: l10n.resNoisyTitle, message: l10n.resNoisyMsg, picture: Illustrations.noise);
  return (title: l10n.resGoodTitle, message: l10n.resGoodMsg, picture: null);
}

/// The result of the latest cough recording: traffic light, plain message, a small
/// picture of the fix, coughs found, playback, and Keep / Record again.
class _ResultCard extends ConsumerWidget {
  const _ResultCard({
    required this.visitId,
    required this.attempt,
    required this.pictures,
    required this.solicitedCount,
    required this.maxAttempts,
  });

  final String visitId;
  final AudioAttemptRow attempt;
  final CoughPictures pictures;
  final int solicitedCount;
  final int maxAttempts;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final controller = ref.read(coughStepProvider(visitId).notifier);
    final failed = attempt.quality == QualityLevel.retry.name;
    final mayFlag = failed && solicitedCount >= maxAttempts;
    final (verdict, colour, soft, icon) = switch (attempt.quality) {
      'good' => (l10n.verdictGood, AppColors.good, AppColors.goodSoft, Icons.check_rounded),
      'check' => (l10n.verdictCheck, AppColors.warning, AppColors.warningSoft, Icons.priority_high_rounded),
      _ => (l10n.verdictRetry, AppColors.bad, AppColors.badSoft, Icons.close_rounded),
    };
    final why = _explain(l10n, attempt, pictures);
    final coughs = attempt.coughCount ?? 0;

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

    return Rise(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: soft,
              borderRadius: BorderRadius.circular(AppRadii.card),
              border: Border.all(color: colour, width: 2),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(color: colour, shape: BoxShape.circle),
                      child: Icon(icon, color: Colors.white, size: 34),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(verdict, style: theme.textTheme.titleLarge?.copyWith(color: colour, letterSpacing: 1)),
                          Text(why.title, style: theme.textTheme.titleMedium),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(why.message, style: theme.textTheme.bodyLarge),
                if (why.picture case final picture?) ...[
                  const SizedBox(height: 12),
                  IllustrationCard(child: IllustrationView(picture, semanticLabel: why.title)),
                ],
                const SizedBox(height: 12),
                Row(
                  children: [
                    for (var i = 0; i < 5; i++)
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: Icon(
                          i < coughs ? Icons.circle : Icons.circle_outlined,
                          size: 18,
                          color: i < coughs ? AppColors.primary : AppColors.lineStrong,
                        ),
                      ),
                    const SizedBox(width: 6),
                    Expanded(child: Text(l10n.coughsDetected('$coughs'), style: theme.textTheme.titleSmall)),
                  ],
                ),
                for (final f in _flags(attempt))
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
              ],
            ),
          ),
          const SizedBox(height: 12),
          _PlayButton(fileName: attempt.fileName),
          _Details(attempt: attempt),
          const SizedBox(height: 4),
          if (failed) ...[
            Row(
              children: [
                const Icon(Icons.inventory_2_rounded, size: 20, color: AppColors.inkSoft),
                const SizedBox(width: 8),
                Expanded(child: Text(l10n.attemptKeptRejected, style: theme.textTheme.bodySmall)),
              ],
            ),
            const SizedBox(height: 10),
            FilledButton.icon(
              onPressed: () => controller.recordAgain(attempt.id),
              icon: const Icon(Icons.refresh_rounded),
              label: Text(l10n.recordAgain),
            ),
          ] else ...[
            FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: AppColors.good),
              onPressed: () => controller.accept(attempt.id),
              icon: const Icon(Icons.check_rounded),
              label: Text(l10n.acceptRecording),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => controller.recordAgain(attempt.id),
              icon: const Icon(Icons.refresh_rounded),
              label: Text(l10n.recordAgain),
            ),
          ],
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
              icon: const Icon(Icons.flag_rounded),
              label: Text(l10n.useFlagged),
            ),
          ],
        ],
      ),
    );
  }
}

/// The recording in use: a drawn tick, how many attempts were kept and set aside.
class _SavedCard extends StatelessWidget {
  const _SavedCard({required this.attempt, required this.attempts, required this.onAgain});

  final AudioAttemptRow attempt;
  final List<AudioAttemptRow> attempts;
  final VoidCallback onAgain;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final flagged = attempt.status == AttemptStatus.acceptedFlagged;
    final rejected = attempts.where((a) => a.status == AttemptStatus.rejected).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: flagged ? AppColors.warningSoft : AppColors.goodSoft,
            borderRadius: BorderRadius.circular(AppRadii.card),
            border: Border.all(color: flagged ? AppColors.warning : AppColors.good, width: 2),
          ),
          child: Column(
            children: [
              DrawTick(size: 72, color: flagged ? AppColors.warning : AppColors.good),
              const SizedBox(height: 10),
              Text(l10n.coughSavedTitle, textAlign: TextAlign.center, style: theme.textTheme.headlineSmall),
              const SizedBox(height: 4),
              Text(
                flagged ? l10n.coughAcceptedFlagged(_flagReasonText(l10n, attempt.statusReason)) : l10n.coughAccepted,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: flagged ? AppColors.warning : AppColors.good,
                ),
              ),
              const SizedBox(height: 4),
              Text(l10n.coughSavedCounts('${attempts.length}', '$rejected'), textAlign: TextAlign.center, style: theme.textTheme.bodyMedium),
              Text(attempt.fileName, textAlign: TextAlign.center, style: theme.textTheme.bodySmall),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _PlayButton(fileName: attempt.fileName),
        const SizedBox(height: 8),
        OutlinedButton.icon(onPressed: onAgain, icon: const Icon(Icons.mic_rounded), label: Text(l10n.recordAgain)),
      ],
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
