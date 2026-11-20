import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/ui/illustrations.dart';
import '../../../core/ui/motion.dart';

/// How long each picture of the guide stays before the next one.
const _slideTime = Duration(seconds: 5);

class _Slide {
  const _Slide(this.picture, this.title, this.line, this.say);

  final Illustration picture;
  final String Function(AppLocalizations) title;
  final String Function(AppLocalizations) line;

  /// What the participant reads in the "Show to participant" view.
  final String Function(AppLocalizations) say;
}

final _slides = [
  _Slide(Illustrations.coughSit, (l) => l.guideTitle1, (l) => l.guideLine1, (l) => l.guideSay1),
  _Slide(Illustrations.coughPhone, (l) => l.guideTitle2, (l) => l.guideLine2, (l) => l.guideSay2),
  _Slide(Illustrations.coughQuiet, (l) => l.guideTitle3, (l) => l.guideLine3, (l) => l.guideSay3),
  _Slide(Illustrations.coughStrong, (l) => l.guideTitle4, (l) => l.guideLine4, (l) => l.guideSay4),
];

/// The cough how-to: four animated pictures that play by themselves (story-style bars),
/// with arrows, "Skip guide", "Show to participant" and "I've explained it · Next".
class CoughGuide extends StatefulWidget {
  const CoughGuide({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  State<CoughGuide> createState() => _CoughGuideState();
}

class _CoughGuideState extends State<CoughGuide> with SingleTickerProviderStateMixin {
  late final AnimationController _timer = AnimationController(vsync: this, duration: _slideTime)
    ..addStatusListener((status) {
      if (status == AnimationStatus.completed && !_still && _index < _slides.length - 1) _go(_index + 1);
    });
  int _index = 0;

  /// Animations are off: the pictures only change with the arrows.
  bool _still = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = Motion.off(context);
    if (_still) {
      _timer.value = 1;
    } else if (!_timer.isAnimating && _timer.value == 0) {
      _timer.forward();
    }
  }

  @override
  void dispose() {
    _timer.dispose();
    super.dispose();
  }

  void _go(int i) {
    setState(() => _index = i.clamp(0, _slides.length - 1));
    if (Motion.off(context)) {
      _timer.value = 1;
    } else {
      _timer.forward(from: 0);
    }
  }

  Future<void> _showParticipant() async {
    _timer.stop();
    final index = await Navigator.of(context).push<int>(
      PageRouteBuilder(
        opaque: true,
        transitionDuration: Motion.off(context) ? Duration.zero : Motion.page,
        pageBuilder: (_, _, _) => ParticipantGuide(start: _index),
        transitionsBuilder: (_, a, _, child) => FadeTransition(opacity: a, child: child),
      ),
    );
    if (mounted) _go(index ?? _index);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final slide = _slides[_index];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(l10n.guideHeading, style: text.titleMedium?.copyWith(color: AppColors.primary))),
            TextButton(onPressed: widget.onDone, child: Text(l10n.guideSkip)),
          ],
        ),
        const SizedBox(height: 4),
        IllustrationCard(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                child: _StoryBars(index: _index, progress: _timer),
              ),
              GestureDetector(
                onTap: () => _go(_index),
                child: IllustrationView(slide.picture, playKey: _index, semanticLabel: slide.title(l10n)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        PageSlide(
          index: _index,
          child: Column(
            key: ValueKey(_index),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.guideStepOf('${_index + 1}', '${_slides.length}'), style: text.labelMedium?.copyWith(color: AppColors.primary)),
              const SizedBox(height: 4),
              Text(slide.title(l10n), style: text.headlineSmall),
              const SizedBox(height: 6),
              Text(slide.line(l10n), style: text.bodyLarge?.copyWith(color: AppColors.inkSoft)),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _RoundArrow(icon: Icons.chevron_left_rounded, label: l10n.guidePrevious, onTap: _index > 0 ? () => _go(_index - 1) : null),
            Expanded(
              child: Text(
                Motion.off(context) ? '' : l10n.guidePlaysItself,
                textAlign: TextAlign.center,
                style: text.bodySmall,
              ),
            ),
            _RoundArrow(
              icon: Icons.chevron_right_rounded,
              label: l10n.guideNextPicture,
              onTap: _index < _slides.length - 1 ? () => _go(_index + 1) : null,
            ),
          ],
        ),
        const SizedBox(height: 14),
        OutlinedButton.icon(
          onPressed: _showParticipant,
          icon: const Icon(Icons.screen_rotation_alt_rounded),
          label: Text(l10n.guideShowParticipant),
        ),
        const SizedBox(height: 10),
        FilledButton.icon(
          onPressed: widget.onDone,
          icon: const Icon(Icons.arrow_forward_rounded),
          iconAlignment: IconAlignment.end,
          label: Text(l10n.guideDone),
        ),
      ],
    );
  }
}

class _StoryBars extends StatelessWidget {
  const _StoryBars({required this.index, required this.progress});

  final int index;
  final Animation<double> progress;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: progress,
    builder: (context, _) => Row(
      children: [
        for (var i = 0; i < _slides.length; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(
                value: i < index ? 1 : (i == index ? progress.value : 0),
                minHeight: 5,
                color: AppColors.primary,
                backgroundColor: AppColors.primary.withValues(alpha: 0.18),
              ),
            ),
          ),
        ],
      ],
    ),
  );
}

class _RoundArrow extends StatelessWidget {
  const _RoundArrow({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    child: Material(
      color: AppColors.surface,
      shape: CircleBorder(side: BorderSide(color: onTap == null ? AppColors.line : AppColors.primary, width: 2)),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox.square(
          dimension: 56,
          child: Icon(icon, size: 32, color: onTap == null ? AppColors.lineStrong : AppColors.primary),
        ),
      ),
    ),
  );
}

/// "Show to participant": a dark full-screen view with the picture and large text,
/// in Tamil or English whatever the app's language. Pops with the picture shown last.
class ParticipantGuide extends StatefulWidget {
  const ParticipantGuide({super.key, required this.start});

  final int start;

  @override
  State<ParticipantGuide> createState() => _ParticipantGuideState();
}

class _ParticipantGuideState extends State<ParticipantGuide> {
  late int _index = widget.start;
  String? _lang;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = _lang ?? Localizations.localeOf(context).languageCode;
    final say = lookupAppLocalizations(Locale(lang));
    final slide = _slides[_index];
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.of(context).pop(_index);
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF0B2F52),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Row(
                children: [
                  for (final (code, label) in [('ta', 'தமிழ்'), ('en', 'English')]) ...[
                    ChoiceChip(
                      label: Text(label),
                      selected: lang == code,
                      onSelected: (_) => setState(() => _lang = code),
                    ),
                    const SizedBox(width: 8),
                  ],
                  const Spacer(),
                  OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).pop(_index),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white70, width: 2),
                      minimumSize: const Size(48, 48),
                    ),
                    icon: const Icon(Icons.close_rounded),
                    label: Text(l10n.guideBackToWorker),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              IllustrationCard(child: IllustrationView(slide.picture, playKey: _index, semanticLabel: slide.title(say))),
              const SizedBox(height: 24),
              Text(
                slide.say(say),
                locale: Locale(lang),
                style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w700, height: 1.45),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _DarkArrow(icon: Icons.chevron_left_rounded, onTap: _index > 0 ? () => setState(() => _index--) : null),
                  Text(
                    '${_index + 1} / ${_slides.length}',
                    style: const TextStyle(color: Colors.white70, fontSize: 20, fontWeight: FontWeight.w700),
                  ),
                  _DarkArrow(
                    icon: Icons.chevron_right_rounded,
                    onTap: _index < _slides.length - 1 ? () => setState(() => _index++) : null,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DarkArrow extends StatelessWidget {
  const _DarkArrow({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => IconButton(
    onPressed: onTap,
    iconSize: 40,
    color: Colors.white,
    disabledColor: Colors.white24,
    style: IconButton.styleFrom(minimumSize: const Size(64, 64), side: const BorderSide(color: Colors.white38, width: 2)),
    icon: Icon(icon),
  );
}
