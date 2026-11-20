import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/db/audio_repository.dart';
import '../../../core/i18n/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/ui/app_icons.dart';
import '../../../core/ui/motion.dart';
import '../cough_step_controller.dart';

/// The big round record button, breathing while it waits.
class RecordButton extends StatelessWidget {
  const RecordButton({super.key, required this.onPressed, required this.ambientSeconds, required this.coughSeconds});

  final VoidCallback onPressed;
  final String ambientSeconds;
  final String coughSeconds;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Column(
      children: [
        const SizedBox(height: 12),
        Semantics(
          button: true,
          label: l10n.coughTapToStart,
          child: Breathe(
            child: Material(
              color: AppColors.bad,
              shape: const CircleBorder(),
              elevation: 2,
              child: InkWell(
                key: const ValueKey('record_button'),
                customBorder: const CircleBorder(),
                onTap: onPressed,
                child: SizedBox.square(
                  dimension: 150,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(AppIcons.named('mic'), color: Colors.white, size: 56),
                      ExcludeSemantics(
                        child: Text(
                          l10n.coughTapToStart,
                          textAlign: TextAlign.center,
                          style: text.labelLarge?.copyWith(color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(l10n.coughTapExplain(ambientSeconds, coughSeconds), textAlign: TextAlign.center, style: text.bodyMedium),
      ],
    );
  }
}

/// What the screen shows while recording: the quiet-room sample (blue ring, muted
/// speaker, "Please stay quiet") or the cough (red ring, live sound bars, "Stop early").
/// No vibration or sound is made here.
class LiveRecording extends StatelessWidget {
  const LiveRecording({super.key, required this.state, required this.onStop});

  final CoughStepState state;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    if (state.phase == CoughPhase.analyzing) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Column(
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(l10n.coughChecking, textAlign: TextAlign.center, style: text.titleMedium),
          ],
        ),
      );
    }
    final ambient = state.activeType == AttemptType.ambient;
    final colour = ambient ? AppColors.primary : AppColors.bad;
    final left = math.max(0.0, state.maxSeconds - state.elapsedSeconds);
    final fraction = state.phase == CoughPhase.recording ? left / state.maxSeconds : 1.0;
    return Column(
      children: [
        const SizedBox(height: 8),
        SizedBox.square(
          dimension: 190,
          child: CustomPaint(
            painter: _Ring(fraction: fraction, colour: colour),
            child: Center(
              child: ambient
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(AppIcons.named('quiet'), color: colour, size: 44),
                        Text('${left.ceil()}', style: text.headlineMedium?.copyWith(color: colour)),
                      ],
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('${left.ceil()}', style: const TextStyle(fontSize: 56, fontWeight: FontWeight.w800, color: AppColors.bad)),
                        Text(l10n.secondsWord, style: text.bodyMedium),
                      ],
                    ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        if (ambient) ...[
          Text(l10n.coughStayQuiet, textAlign: TextAlign.center, style: text.headlineSmall),
          const SizedBox(height: 4),
          Text(l10n.coughStayQuietHint, textAlign: TextAlign.center, style: text.bodyMedium?.copyWith(color: AppColors.inkSoft)),
        ] else ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(width: 12, height: 12, decoration: const BoxDecoration(color: AppColors.bad, shape: BoxShape.circle)),
              const SizedBox(width: 8),
              Text(l10n.coughRecordingNow, style: text.titleMedium?.copyWith(color: AppColors.bad)),
            ],
          ),
          const SizedBox(height: 4),
          Text(l10n.coughAskFive, textAlign: TextAlign.center, style: text.headlineSmall),
        ],
        const SizedBox(height: 16),
        WaveBars(level: state.level, colour: colour),
        const SizedBox(height: 20),
        OutlinedButton.icon(
          onPressed: state.phase == CoughPhase.recording ? onStop : null,
          icon: const Icon(Icons.stop_rounded),
          label: Text(l10n.coughStopEarly),
        ),
      ],
    );
  }
}

class _Ring extends CustomPainter {
  _Ring({required this.fraction, required this.colour});

  final double fraction;
  final Color colour;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.shortestSide * 0.07;
    final rect = Offset.zero & size;
    final arc = rect.deflate(stroke / 2);
    canvas.drawArc(arc, 0, 2 * math.pi, false, Paint()
      ..color = colour.withValues(alpha: 0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke);
    canvas.drawArc(arc, -math.pi / 2, 2 * math.pi * fraction, false, Paint()
      ..color = colour
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = stroke);
  }

  @override
  bool shouldRepaint(_Ring old) => old.fraction != fraction || old.colour != colour;
}

/// A row of bars showing the last few seconds of the microphone level (peak, 0–1),
/// on a decibel scale so quiet sounds still show.
class WaveBars extends StatefulWidget {
  const WaveBars({super.key, required this.level, this.colour = AppColors.primary, this.count = 28});

  final double level;
  final Color colour;
  final int count;

  @override
  State<WaveBars> createState() => _WaveBarsState();
}

class _WaveBarsState extends State<WaveBars> {
  late List<double> _history = List.filled(widget.count, 0);

  static double _height(double peak) {
    if (peak <= 0) return 0.04;
    final db = 20 * math.log(peak) / math.ln10;
    return ((db + 60) / 60).clamp(0.04, 1.0);
  }

  @override
  void didUpdateWidget(WaveBars old) {
    super.didUpdateWidget(old);
    if (old.level != widget.level) _history = [..._history.skip(1), _height(widget.level)];
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      height: 56,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          for (final h in _history)
            Expanded(
              child: Center(
                child: Container(
                  width: 5,
                  height: 6 + 50 * h,
                  decoration: BoxDecoration(color: widget.colour.withValues(alpha: 0.35 + 0.65 * h), borderRadius: BorderRadius.circular(3)),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}
