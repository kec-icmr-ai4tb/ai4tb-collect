import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/app_localizations.dart';
import '../../../core/storage/recording_files.dart';
import '../../../core/theme/app_theme.dart';
import '../cough_prototype_controller.dart';

class RecorderPanel extends ConsumerWidget {
  const RecorderPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(coughPrototypeProvider);
    final controller = ref.read(coughPrototypeProvider.notifier);
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    if (s.phase == RecorderPhase.saving) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 48),
        child: Column(
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(l10n.saving, style: theme.textTheme.titleMedium),
          ],
        ),
      );
    }

    if (s.busy) {
      final remaining = math.max(0.0, s.maxSeconds - s.elapsedSeconds);
      final prompt = s.activeType == RecordingType.ambient ? l10n.ambientPrompt : l10n.coughPrompt;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(prompt, textAlign: TextAlign.center, style: theme.textTheme.titleLarge),
          const SizedBox(height: 24),
          Center(child: CountdownRing(fraction: remaining / s.maxSeconds, secondsLeft: remaining)),
          const SizedBox(height: 24),
          LevelBar(peak: s.level),
          const SizedBox(height: 24),
          FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: AppColors.bad),
            onPressed: controller.stop,
            icon: const Icon(Icons.stop),
            label: Text(l10n.stop),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.ambientHint, style: theme.textTheme.bodyMedium),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => controller.record(RecordingType.ambient),
          icon: const Icon(Icons.graphic_eq),
          label: Text(l10n.recordAmbient),
        ),
        const SizedBox(height: 32),
        Center(
          child: Semantics(
            button: true,
            label: l10n.recordCough,
            child: SizedBox.square(
              dimension: 168,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  shape: const CircleBorder(),
                  backgroundColor: AppColors.bad,
                  padding: EdgeInsets.zero,
                ),
                onPressed: () => controller.record(RecordingType.solicited),
                child: const Icon(Icons.mic, size: 72),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        ExcludeSemantics(
          child: Text(l10n.recordCough, textAlign: TextAlign.center, style: theme.textTheme.titleMedium),
        ),
      ],
    );
  }
}

class CountdownRing extends StatelessWidget {
  const CountdownRing({super.key, required this.fraction, required this.secondsLeft});

  final double fraction;
  final double secondsLeft;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SizedBox.square(
      dimension: 200,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CircularProgressIndicator(
            value: fraction.clamp(0.0, 1.0),
            strokeWidth: 14,
            backgroundColor: Colors.black12,
          ),
          Center(
            child: Text(
              l10n.secondsLeft(secondsLeft.ceil().toString()),
              style: Theme.of(context).textTheme.displaySmall?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

/// Live peak meter on a -60..0 dBFS scale.
class LevelBar extends StatelessWidget {
  const LevelBar({super.key, required this.peak});

  /// 0.0 to 1.0 of full scale.
  final double peak;

  static const _floorDb = -60.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final db = peak <= 0 ? _floorDb : 20 * math.log(peak) / math.ln10;
    final fraction = ((db - _floorDb) / -_floorDb).clamp(0.0, 1.0);
    final clipping = peak >= 0.99;
    final color = clipping
        ? AppColors.bad
        : db > -6
        ? AppColors.warning
        : AppColors.good;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(l10n.levelLabel)),
            if (clipping)
              Text(l10n.tooLoud, style: const TextStyle(color: AppColors.bad, fontWeight: FontWeight.w700)),
            const SizedBox(width: 12),
            Text(l10n.valueDb(math.max(db, _floorDb).toStringAsFixed(0))),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: fraction,
            minHeight: 24,
            color: color,
            backgroundColor: Colors.black12,
          ),
        ),
      ],
    );
  }
}
