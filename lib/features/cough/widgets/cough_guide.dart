import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/ui/illustrations.dart';
import '../../../core/ui/motion.dart';
import '../../../core/ui/picture_story.dart';

/// The four pictures that show how to record a cough.
List<StorySlide> coughGuideSlides(CoughPictures pictures) => [
  StorySlide(pictures.sit, (l) => l.guideTitle1, (l) => l.guideLine1),
  StorySlide(pictures.phone, (l) => l.guideTitle2, (l) => l.guideLine2),
  StorySlide(Illustrations.coughQuiet, (l) => l.guideTitle3, (l) => l.guideLine3),
  StorySlide(pictures.strong, (l) => l.guideTitle4, (l) => l.guideLine4),
];

/// What the participant reads for each picture in the "Show to participant" view.
final _say = <String Function(AppLocalizations)>[(l) => l.guideSay1, (l) => l.guideSay2, (l) => l.guideSay3, (l) => l.guideSay4];

/// The cough how-to before the first recording: the four pictures, with "Skip guide",
/// "Show to participant" and "I've explained it · Next".
class CoughGuide extends StatelessWidget {
  const CoughGuide({super.key, required this.pictures, required this.onDone});

  /// With a man or a woman, like the participant.
  final CoughPictures pictures;
  final VoidCallback onDone;

  Future<void> _showParticipant(BuildContext context, PictureStoryState story) async {
    story.pause();
    final index = await Navigator.of(context).push<int>(
      PageRouteBuilder(
        opaque: true,
        transitionDuration: Motion.off(context) ? Duration.zero : Motion.page,
        pageBuilder: (_, _, _) => ParticipantGuide(pictures: pictures, start: story.index),
        transitionsBuilder: (_, a, _, child) => FadeTransition(opacity: a, child: child),
      ),
    );
    if (story.mounted) story.go(index ?? story.index);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(l10n.guideHeading, style: text.titleMedium?.copyWith(color: AppColors.primary)),
            ),
            TextButton(onPressed: onDone, child: Text(l10n.guideSkip)),
          ],
        ),
        const SizedBox(height: 4),
        PictureStory(
          slides: coughGuideSlides(pictures),
          actions: (context, story) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              OutlinedButton.icon(
                onPressed: () => _showParticipant(context, story),
                icon: const Icon(Icons.screen_rotation_alt_rounded),
                label: Text(l10n.guideShowParticipant),
              ),
              const SizedBox(height: 10),
              FilledButton.icon(
                onPressed: onDone,
                icon: const Icon(Icons.arrow_forward_rounded),
                iconAlignment: IconAlignment.end,
                label: Text(l10n.guideDone),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// "Show to participant": a dark full-screen view with the picture and large text,
/// in the app's language. Pops with the picture shown last.
class ParticipantGuide extends StatefulWidget {
  const ParticipantGuide({super.key, required this.pictures, required this.start});

  final CoughPictures pictures;
  final int start;

  @override
  State<ParticipantGuide> createState() => _ParticipantGuideState();
}

class _ParticipantGuideState extends State<ParticipantGuide> {
  late int _index = widget.start;
  late final _slides = coughGuideSlides(widget.pictures);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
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
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: OutlinedButton.icon(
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
              ),
              const SizedBox(height: 20),
              IllustrationCard(
                child: IllustrationView(slide.picture, playKey: _index, semanticLabel: slide.title(l10n)),
              ),
              const SizedBox(height: 24),
              Text(
                _say[_index](l10n),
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
                  _DarkArrow(icon: Icons.chevron_right_rounded, onTap: _index < _slides.length - 1 ? () => setState(() => _index++) : null),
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
    style: IconButton.styleFrom(
      minimumSize: const Size(64, 64),
      side: const BorderSide(color: Colors.white38, width: 2),
    ),
    icon: Icon(icon),
  );
}
