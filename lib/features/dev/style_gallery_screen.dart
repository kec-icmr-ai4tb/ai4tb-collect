import 'package:material_ui/material_ui.dart';

import '../../core/i18n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui/app_icons.dart';
import '../../core/ui/app_scaffold.dart';
import '../../core/ui/illustrations.dart';
import '../../core/ui/motion.dart';

/// Hidden screen (Developer tools) showing the new look for approval before it
/// goes into the real screens: pictures, movements, colours, text and controls.
class StyleGalleryScreen extends StatelessWidget {
  const StyleGalleryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return DefaultTabController(
      length: 4,
      child: AppScaffold(
        title: Text(l10n.devStyleGallery),
        body: Column(
          children: [
            Material(
              color: AppColors.surface,
              child: TabBar(
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                labelStyle: Theme.of(context).textTheme.labelLarge,
                tabs: [
                  Tab(text: l10n.styleTabPictures),
                  Tab(text: l10n.styleTabMovements),
                  Tab(text: l10n.styleTabLook),
                  Tab(text: l10n.styleTabControls),
                ],
              ),
            ),
            const Expanded(child: TabBarView(children: [_Pictures(), _Movements(), _Look(), _Controls()])),
          ],
        ),
      ),
    );
  }
}

String pictureTitle(AppLocalizations l10n, Illustration picture) => switch (picture.id) {
  'cough_sit' => l10n.picCoughSit,
  'cough_phone' => l10n.picCoughPhone,
  'cough_quiet' => l10n.picCoughQuiet,
  'cough_strong' => l10n.picCoughStrong,
  'quality_too_loud' => l10n.picTooLoud,
  'quality_too_quiet' => l10n.picTooQuiet,
  'quality_noise' => l10n.picNoise,
  'silence' => l10n.picSilence,
  'xray_pick_file' => l10n.picXrayFile,
  'xray_photo_film' => l10n.picXrayPhoto,
  'finish_write_id' => l10n.picWriteId,
  'home_start' => l10n.picHomeStart,
  'setup_welcome' => l10n.picWelcome,
  'empty_unfinished' => l10n.picEmptyUnfinished,
  'empty_records' => l10n.picEmptyRecords,
  'empty_labs' => l10n.picEmptyLabs,
  'empty_export' => l10n.picEmptyExport,
  'permission_mic' => l10n.picMicOff,
  'permission_camera' => l10n.picCameraOff,
  _ => picture.id,
};

class _Pictures extends StatelessWidget {
  const _Pictures();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListView(
      key: const ValueKey('style_pictures'),
      padding: const EdgeInsets.all(AppSizes.gutter),
      children: [
        Text(l10n.stylePicturesHint, style: Theme.of(context).textTheme.bodyMedium),
        if (Motion.off(context)) ...[const SizedBox(height: 12), _Note(l10n.styleAnimationsOff)],
        for (final (i, picture) in Illustrations.all.indexed) ...[
          const SizedBox(height: 20),
          Rise(index: i, child: _PictureCard(picture)),
        ],
      ],
    );
  }
}

class _PictureCard extends StatefulWidget {
  const _PictureCard(this.picture);

  final Illustration picture;

  @override
  State<_PictureCard> createState() => _PictureCardState();
}

class _PictureCardState extends State<_PictureCard> {
  int _plays = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final title = pictureTitle(l10n, widget.picture);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GestureDetector(
          onTap: () => setState(() => _plays++),
          child: IllustrationCard(child: IllustrationView(widget.picture, playKey: _plays, semanticLabel: title)),
        ),
        const SizedBox(height: 8),
        Text(title, style: Theme.of(context).textTheme.titleSmall),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () => setState(() => _plays++),
            icon: const Icon(Icons.replay_rounded),
            label: Text(l10n.stylePlayAgain),
          ),
        ),
      ],
    );
  }
}

class _Note extends StatelessWidget {
  const _Note(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(color: AppColors.warningSoft, borderRadius: BorderRadius.circular(14)),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(AppIcons.named('info'), color: AppColors.warning),
        const SizedBox(width: 10),
        Expanded(child: Text(text, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.warning))),
      ],
    ),
  );
}

/// A titled card in the Movements tab with a "Try it" button that replays the demo.
class _Demo extends StatelessWidget {
  const _Demo({required this.title, required this.child, this.onTry});

  final String title;
  final Widget child;
  final VoidCallback? onTry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            child,
            if (onTry != null) ...[
              const SizedBox(height: 12),
              OutlinedButton.icon(onPressed: onTry, icon: const Icon(Icons.play_arrow_rounded), label: Text(l10n.styleTryIt)),
            ],
          ],
        ),
      ),
    );
  }
}

class _Movements extends StatefulWidget {
  const _Movements();

  @override
  State<_Movements> createState() => _MovementsState();
}

class _MovementsState extends State<_Movements> {
  int _rise = 0;
  String? _answer;
  int _answerTaps = 0;
  bool _followUp = false;
  int _shake = 0;
  int _glow = 0;
  int _tick = 0;
  int _count = 12;
  int _page = 1;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return ListView(
      key: const ValueKey('style_movements'),
      padding: const EdgeInsets.all(AppSizes.gutter),
      children: [
        if (Motion.off(context)) ...[_Note(l10n.styleAnimationsOff), const SizedBox(height: 16)],
        _Demo(
          title: l10n.motionRise,
          onTry: () => setState(() => _rise++),
          child: KeyedSubtree(
            key: ValueKey(_rise),
            child: Column(
              children: [
                for (var i = 0; i < 3; i++)
                  Rise(
                    index: i,
                    child: Card(
                      color: AppColors.primaryWash,
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: Icon(AppIcons.named('records'), color: AppColors.primary),
                        title: Text(l10n.styleSampleCard('${i + 1}')),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        _Demo(
          title: l10n.motionPop,
          child: Row(
            children: [
              for (final (value, label) in [('yes', l10n.answerYes), ('no', l10n.answerNo), ('dont_know', l10n.answerDontKnow)]) ...[
                Expanded(
                  child: Pop(
                    trigger: _answer == value ? _answerTaps : null,
                    child: _AnswerButton(
                      icon: AppIcons.named(value),
                      label: label,
                      selected: _answer == value,
                      onTap: () => setState(() {
                        _answer = value;
                        _answerTaps++;
                      }),
                    ),
                  ),
                ),
                if (value != 'dont_know') const SizedBox(width: 8),
              ],
            ],
          ),
        ),
        _Demo(
          title: l10n.motionOpen,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: _followUp,
                onChanged: (v) => setState(() => _followUp = v),
                title: Text(l10n.styleShowFollowUp),
              ),
              Reveal(
                visible: _followUp,
                child: Card(
                  color: AppColors.primaryWash,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Text(l10n.styleFollowUpSample, style: text.titleSmall),
                  ),
                ),
              ),
            ],
          ),
        ),
        _Demo(
          title: l10n.motionShake,
          onTry: () => setState(() => _shake++),
          child: Shake(
            trigger: _shake,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < 4; i++)
                  Container(
                    width: 22,
                    height: 22,
                    margin: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: _shake > 0 ? AppColors.bad : AppColors.primary, shape: BoxShape.circle),
                  ),
              ],
            ),
          ),
        ),
        _Demo(
          title: l10n.motionGlow,
          onTry: () => setState(() => _glow++),
          child: Glow(
            trigger: _glow,
            child: Card(
              margin: EdgeInsets.zero,
              child: ListTile(
                leading: Icon(AppIcons.named('warning'), color: AppColors.warning),
                title: Text(l10n.styleMissingSample),
              ),
            ),
          ),
        ),
        _Demo(
          title: l10n.motionTick,
          onTry: () => setState(() => _tick++),
          child: Center(child: DrawTick(trigger: _tick, size: 72)),
        ),
        _Demo(
          title: l10n.motionCountUp,
          onTry: () => setState(() => _count = _count == 12 ? 37 : 12),
          child: Center(
            child: CountUp(value: _count, style: text.headlineLarge?.copyWith(color: AppColors.primary, fontSize: 44)),
          ),
        ),
        _Demo(
          title: l10n.motionPage,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ClipRect(
                child: PageSlide(
                  index: _page,
                  child: Card(
                    color: AppColors.primaryWash,
                    margin: EdgeInsets.zero,
                    child: SizedBox(
                      height: 90,
                      child: Center(child: Text(l10n.styleStepSample('$_page'), style: text.titleLarge)),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _page > 1 ? () => setState(() => _page--) : null,
                      child: Text(l10n.back),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: _page < 7 ? () => setState(() => _page++) : null,
                      child: Text(l10n.next),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        _Demo(
          title: l10n.motionBreathe,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Breathe(
                child: Container(
                  width: 112,
                  height: 112,
                  decoration: const BoxDecoration(color: AppColors.bad, shape: BoxShape.circle),
                  child: Icon(AppIcons.named('mic'), color: Colors.white, size: 52),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The planned Yes / No / Don't know button (part 5d): the chosen one fills
/// with the primary colour; the colour is the same for every answer.
class _AnswerButton extends StatelessWidget {
  const _AnswerButton({required this.icon, required this.label, required this.selected, required this.onTap});

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? Colors.white : AppColors.primary;
    return Material(
      color: selected ? AppColors.primary : AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.button),
        side: const BorderSide(color: AppColors.primary, width: 2),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.button),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 72),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: fg, size: 28),
                const SizedBox(height: 2),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(color: fg),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Look extends StatelessWidget {
  const _Look();

  static const _colours = <(String, Color)>[
    ('primary', AppColors.primary),
    ('primaryDark', AppColors.primaryDark),
    ('primarySoft', AppColors.primarySoft),
    ('ground', AppColors.ground),
    ('surface', AppColors.surface),
    ('ink', AppColors.ink),
    ('inkSoft', AppColors.inkSoft),
    ('line', AppColors.line),
    ('lineStrong', AppColors.lineStrong),
    ('good', AppColors.good),
    ('goodSoft', AppColors.goodSoft),
    ('warning', AppColors.warning),
    ('warningSoft', AppColors.warningSoft),
    ('bad', AppColors.bad),
    ('badSoft', AppColors.badSoft),
    ('labs', AppColors.labs),
    ('labsSoft', AppColors.labsSoft),
    ('testBanner', AppColors.testBanner),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final styles = <(String, TextStyle?)>[
      ('headlineSmall 24/800', text.headlineSmall),
      ('titleLarge 22/800', text.titleLarge),
      ('titleMedium 20/700', text.titleMedium),
      ('bodyLarge 20', text.bodyLarge),
      ('bodyMedium 18', text.bodyMedium),
      ('bodySmall 16', text.bodySmall),
    ];
    return ListView(
      key: const ValueKey('style_look'),
      padding: const EdgeInsets.all(AppSizes.gutter),
      children: [
        Text(l10n.styleColours, style: text.titleLarge),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final (name, colour) in _colours)
              SizedBox(
                width: 104,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 52,
                      decoration: BoxDecoration(
                        color: colour,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.line),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(name, style: text.labelSmall),
                    Text(
                      '#${colour.toARGB32().toRadixString(16).substring(2).toUpperCase()}',
                      style: text.labelSmall?.copyWith(color: AppColors.inkSoft, fontWeight: FontWeight.w400),
                    ),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: 28),
        Text(l10n.styleTextSizes, style: text.titleLarge),
        for (final (name, style) in styles) ...[
          const SizedBox(height: 14),
          Text(name, style: text.labelSmall?.copyWith(color: AppColors.inkSoft)),
          Text(name.startsWith('body') ? l10n.styleSampleBody : l10n.homeStart, style: style),
        ],
        const SizedBox(height: 14),
        Text(l10n.styleSampleSmall, style: text.bodySmall),
      ],
    );
  }
}

class _Controls extends StatefulWidget {
  const _Controls();

  @override
  State<_Controls> createState() => _ControlsState();
}

class _ControlsState extends State<_Controls> {
  String _choice = 'yes';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return ListView(
      key: const ValueKey('style_controls'),
      padding: const EdgeInsets.all(AppSizes.gutter),
      children: [
        Text(l10n.styleButtons, style: text.titleLarge),
        const SizedBox(height: 12),
        FilledButton.icon(onPressed: () {}, icon: Icon(AppIcons.named('step_participant')), label: Text(l10n.homeStart)),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: OutlinedButton(onPressed: () {}, child: Text(l10n.back))),
            const SizedBox(width: 12),
            Expanded(child: FilledButton(onPressed: () {}, child: Text(l10n.next))),
          ],
        ),
        const SizedBox(height: 12),
        FilledButton(onPressed: null, child: Text(l10n.styleNotAvailable)),
        const SizedBox(height: 4),
        TextButton(onPressed: () {}, child: Text(l10n.saveAndExit)),
        const SizedBox(height: 24),
        Text(l10n.styleChoices, style: text.titleLarge),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (name, label) in [('yes', l10n.answerYes), ('no', l10n.answerNo), ('dont_know', l10n.answerDontKnow)])
              Pop(
                trigger: _choice == name,
                child: ChoiceChip(
                  avatar: Icon(AppIcons.named(name), color: _choice == name ? AppColors.primary : AppColors.inkSoft),
                  showCheckmark: false,
                  label: Text(label),
                  selected: _choice == name,
                  onSelected: (_) => setState(() => _choice = name),
                ),
              ),
          ],
        ),
        const SizedBox(height: 24),
        Text(l10n.styleIcons, style: text.titleLarge),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final MapEntry(key: name, value: icon) in AppIcons.catalogue.entries)
              SizedBox(
                width: 98,
                child: Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                    child: Column(
                      children: [
                        Icon(icon, color: AppColors.primary, size: 30),
                        const SizedBox(height: 4),
                        Text(name, textAlign: TextAlign.center, style: text.labelSmall?.copyWith(fontSize: 12)),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
