import 'dart:async';

import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../i18n/app_localizations.dart';
import '../theme/app_theme.dart';
import 'illustrations.dart';
import 'motion.dart';

/// How long each picture stays before the next one: one full round of coughs.
const _slideTime = Duration(seconds: 6);

class StorySlide {
  const StorySlide(this.picture, this.title, this.line);

  final Illustration picture;
  final String Function(AppLocalizations) title;
  final String Function(AppLocalizations) line;
}

/// Moving pictures that explain something, one after the other (story-style bars), each
/// with a title and a line of text, and arrows. With animations off the pictures only
/// change with the arrows.
class PictureStory extends StatefulWidget {
  const PictureStory({super.key, required this.slides, this.actions});

  final List<StorySlide> slides;

  /// Buttons below the arrows.
  final Widget Function(BuildContext context, PictureStoryState story)? actions;

  @override
  State<PictureStory> createState() => PictureStoryState();
}

class PictureStoryState extends State<PictureStory> with SingleTickerProviderStateMixin {
  late final AnimationController _timer = AnimationController(vsync: this, duration: _slideTime)
    ..addStatusListener((status) {
      if (status == AnimationStatus.completed && !_still && !isLast) go(index + 1);
    });
  bool _still = false;

  int get index => _index;
  int _index = 0;

  bool get isLast => _index == widget.slides.length - 1;

  @override
  void initState() {
    super.initState();
    // Read every file now, so the next picture is there the moment it is needed.
    for (final asset in {for (final slide in widget.slides) ...slide.picture.layers.map((l) => l.asset)}) {
      final loader = SvgAssetLoader(asset);
      unawaited(svg.cache.putIfAbsent(loader.cacheKey(null), () => loader.loadBytes(null)).then<void>((_) {}, onError: (_) {}));
    }
  }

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

  void pause() => _timer.stop();

  void go(int i) {
    setState(() => _index = i.clamp(0, widget.slides.length - 1));
    if (_still) {
      _timer.value = 1;
    } else {
      _timer.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final slide = widget.slides[_index];
    final count = widget.slides.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        IllustrationCard(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                child: _StoryBars(index: _index, count: count, progress: _timer),
              ),
              GestureDetector(
                onTap: () => go(_index),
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
              Text(l10n.guideStepOf('${_index + 1}', '$count'), style: text.labelMedium?.copyWith(color: AppColors.primary)),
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
            _RoundArrow(icon: Icons.chevron_left_rounded, label: l10n.guidePrevious, onTap: _index > 0 ? () => go(_index - 1) : null),
            Expanded(
              child: Text(Motion.off(context) ? '' : l10n.guidePlaysItself, textAlign: TextAlign.center, style: text.bodySmall),
            ),
            _RoundArrow(icon: Icons.chevron_right_rounded, label: l10n.guideNextPicture, onTap: isLast ? null : () => go(_index + 1)),
          ],
        ),
        if (widget.actions case final actions?) ...[const SizedBox(height: 14), actions(context, this)],
      ],
    );
  }
}

class _StoryBars extends StatelessWidget {
  const _StoryBars({required this.index, required this.count, required this.progress});

  final int index;
  final int count;
  final Animation<double> progress;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: progress,
    builder: (context, _) => Row(
      children: [
        for (var i = 0; i < count; i++) ...[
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
        child: SizedBox.square(dimension: 56, child: Icon(icon, size: 32, color: onTap == null ? AppColors.lineStrong : AppColors.primary)),
      ),
    ),
  );
}
