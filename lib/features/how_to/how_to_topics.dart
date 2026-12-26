import '../../core/i18n/app_localizations.dart';
import '../../core/ui/illustrations.dart';
import '../../core/ui/picture_story.dart';
import '../cough/widgets/cough_guide.dart';

/// One part of the work, explained with the app's own moving pictures.
class HowToTopic {
  const HowToTopic({required this.id, required this.icon, required this.title, required this.slides});

  final String id;

  /// A name in AppIcons.
  final String icon;
  final String Function(AppLocalizations) title;
  final List<StorySlide> slides;
}

/// In the order the work is done.
final howToTopics = [
  HowToTopic(
    id: 'visit',
    icon: 'people',
    title: (l) => l.howToVisit,
    slides: [
      StorySlide(Illustrations.homeStart, (l) => l.homeStart, (l) => l.howToStartLine),
      StorySlide(Illustrations.collect, (l) => l.howToAnswer, (l) => l.howToAnswerLine),
      StorySlide(Illustrations.woman.strong, (l) => l.howToRecord, (l) => l.howToRecordLine),
      StorySlide(Illustrations.xrayFile, (l) => l.howToXrayAdd, (l) => l.howToXrayAddLine),
      StorySlide(Illustrations.writeId, (l) => l.howToFinish, (l) => l.howToFinishLine),
    ],
  ),
  HowToTopic(
    id: 'cough',
    icon: 'step_cough',
    title: (l) => l.howToCough,
    slides: [
      ...coughGuideSlides(Illustrations.man).take(3),
      StorySlide(Illustrations.man.silence, (l) => l.howToSilence, (l) => l.howToSilenceLine),
      coughGuideSlides(Illustrations.man).last,
    ],
  ),
  HowToTopic(
    id: 'again',
    icon: 'warning',
    title: (l) => l.howToAgain,
    slides: [
      StorySlide(Illustrations.woman.tooLoud, (l) => l.resLoudTitle, (l) => l.resLoudMsg),
      StorySlide(Illustrations.woman.tooQuiet, (l) => l.resQuietTitle, (l) => l.resQuietMsg),
      StorySlide(Illustrations.woman.strong, (l) => l.resFewTitle, (l) => l.resFewMsg),
      StorySlide(Illustrations.noise, (l) => l.resNoisyTitle, (l) => l.resNoisyMsg),
    ],
  ),
  HowToTopic(
    id: 'xray',
    icon: 'step_xray',
    title: (l) => l.howToXray,
    slides: [
      StorySlide(Illustrations.xrayFile, (l) => l.howToXrayFile, (l) => l.howToXrayFileLine),
      StorySlide(Illustrations.noRecords, (l) => l.howToXrayLater, (l) => l.howToXrayLaterLine),
    ],
  ),
  HowToTopic(
    id: 'after',
    icon: 'labs',
    title: (l) => l.howToAfter,
    slides: [
      StorySlide(Illustrations.allDone, (l) => l.homeContinue, (l) => l.howToContinueLine),
      StorySlide(Illustrations.noLabsPending, (l) => l.homeLabs, (l) => l.howToLabsLine),
      StorySlide(Illustrations.noRecords, (l) => l.homeRecords, (l) => l.howToRecordsLine),
      StorySlide(Illustrations.nothingToExport, (l) => l.homeUpload, (l) => l.howToUploadLine),
    ],
  ),
];
