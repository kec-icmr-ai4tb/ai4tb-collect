import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/i18n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui/app_icons.dart';
import '../../core/ui/app_scaffold.dart';
import '../../core/ui/illustrations.dart';
import '../../core/ui/motion.dart';
import '../../core/ui/picture_story.dart';
import 'how_to_topics.dart';

/// "How to use this app": the topics, in the order the work is done.
class HowToScreen extends StatelessWidget {
  const HowToScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return AppScaffold(
      title: Text(l10n.howToTitle),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppSizes.gutter, 16, AppSizes.gutter, 24),
        children: [
          IllustrationCard(child: IllustrationView(Illustrations.welcome, semanticLabel: l10n.picWelcome)),
          const SizedBox(height: 14),
          Text(l10n.howToIntro, style: text.bodyLarge?.copyWith(color: AppColors.inkSoft)),
          const SizedBox(height: 16),
          for (final (i, topic) in howToTopics.indexed)
            Rise(
              index: i,
              child: _TopicRow(number: i + 1, topic: topic, onTap: () => context.push('/how-to/${topic.id}')),
            ),
        ],
      ),
    );
  }
}

class _TopicRow extends StatelessWidget {
  const _TopicRow({required this.number, required this.topic, required this.onTap});

  final int number;
  final HowToTopic topic;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.button),
          side: const BorderSide(color: AppColors.line),
        ),
        child: InkWell(
          key: ValueKey('how_to_${topic.id}'),
          borderRadius: BorderRadius.circular(AppRadii.button),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(color: AppColors.primarySoft, borderRadius: BorderRadius.circular(14)),
                  child: Icon(AppIcons.named(topic.icon), color: AppColors.primary, size: 28),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('$number. ${topic.title(l10n)}', style: text.titleMedium),
                      Text(l10n.howToPictures('${topic.slides.length}'), style: text.bodySmall),
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.play_circle_rounded, color: AppColors.primary, size: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One topic, played as moving pictures, with a button to the next topic.
class HowToTopicScreen extends StatelessWidget {
  const HowToTopicScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final found = howToTopics.indexWhere((t) => t.id == id);
    final at = found < 0 ? 0 : found;
    final topic = howToTopics[at];
    final next = at + 1 < howToTopics.length ? howToTopics[at + 1] : null;
    return AppScaffold(
      title: Text(topic.title(l10n)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppSizes.gutter, 16, AppSizes.gutter, 24),
        children: [
          PictureStory(
            key: ValueKey(topic.id),
            slides: topic.slides,
            actions: (context, _) => next == null
                ? FilledButton.icon(
                    key: const ValueKey('how_to_done'),
                    onPressed: () => context.pop(),
                    icon: const Icon(Icons.check_rounded),
                    label: Text(l10n.howToDone),
                  )
                : OutlinedButton.icon(
                    key: const ValueKey('how_to_next'),
                    onPressed: () => context.pushReplacement('/how-to/${next.id}'),
                    icon: const Icon(Icons.arrow_forward_rounded),
                    iconAlignment: IconAlignment.end,
                    label: Text(l10n.howToNext(next.title(l10n))),
                  ),
          ),
        ],
      ),
    );
  }
}
