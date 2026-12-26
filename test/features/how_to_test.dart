import 'package:ai4tb_collect/core/context/app_context.dart';
import 'package:ai4tb_collect/core/i18n/app_localizations.dart';
import 'package:ai4tb_collect/core/theme/app_theme.dart';
import 'package:ai4tb_collect/core/ui/illustrations.dart';
import 'package:ai4tb_collect/features/how_to/how_to_screen.dart';
import 'package:ai4tb_collect/features/how_to/how_to_topics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/motion_off.dart';

Widget _app(Locale locale) => ProviderScope(
  overrides: [appContextProvider.overrideWith((ref) => throw StateError('not needed'))],
  child: MaterialApp.router(
    theme: buildAppTheme(),
    locale: locale,
    supportedLocales: const [Locale('en'), Locale('ta')],
    localizationsDelegates: const [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
    routerConfig: GoRouter(
      initialLocation: '/how-to',
      routes: [
        GoRoute(
          path: '/how-to',
          builder: (_, _) => const HowToScreen(),
          routes: [GoRoute(path: ':topic', builder: (_, state) => HowToTopicScreen(id: state.pathParameters['topic']!))],
        ),
      ],
    ),
  ),
);

Future<void> _show(WidgetTester t, Finder finder) async {
  await t.scrollUntilVisible(finder, 200, scrollable: find.byType(Scrollable).first);
  await t.pumpAndSettle();
}

String _picture(WidgetTester t) => t.widget<IllustrationView>(find.byType(IllustrationView)).illustration.id;

void main() {
  for (final locale in const [Locale('en'), Locale('ta')]) {
    testWidgets('every picture of every topic can be read (${locale.languageCode}, largest font, animations off)', (t) async {
      t.view.physicalSize = const Size(1080, 2400);
      t.view.devicePixelRatio = 2.6;
      t.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(t.view.reset);
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      turnOffAnimations(t);
      await t.pumpWidget(_app(locale));
      await t.pumpAndSettle();
      final l10n = await AppLocalizations.delegate.load(locale);

      await _show(t, find.byKey(const ValueKey('how_to_visit')));
      await t.tap(find.byKey(const ValueKey('how_to_visit')));
      await t.pumpAndSettle();
      for (final (i, topic) in howToTopics.indexed) {
        for (final (n, slide) in topic.slides.indexed) {
          expect(_picture(t), slide.picture.id);
          await _show(t, find.text(slide.line(l10n)));
          expect(find.text(slide.title(l10n)), findsWidgets);
          expect(find.text(l10n.guideStepOf('${n + 1}', '${topic.slides.length}')), findsOneWidget);
          expect(t.takeException(), isNull);
          if (n == topic.slides.length - 1) continue;
          await _show(t, find.bySemanticsLabel(l10n.guideNextPicture));
          await t.tap(find.byIcon(Icons.chevron_right_rounded));
          await t.pumpAndSettle();
          await t.drag(find.byType(Scrollable).first, const Offset(0, 3000));
          await t.pumpAndSettle();
        }
        final button = find.byKey(ValueKey(i == howToTopics.length - 1 ? 'how_to_done' : 'how_to_next'));
        await _show(t, button);
        await t.tap(button);
        await t.pumpAndSettle();
      }
      expect(find.byType(HowToTopicScreen), findsNothing);
      expect(find.byType(HowToScreen), findsOneWidget, reason: 'Done goes back to the list of topics');
      await t.pumpWidget(const SizedBox());
    });
  }

  testWidgets('a topic plays by itself and stays on its last picture', (t) async {
    t.view.physicalSize = const Size(1080, 2400);
    t.view.devicePixelRatio = 2.6;
    addTearDown(t.view.reset);
    await t.pumpWidget(_app(const Locale('en')));
    await t.pump(const Duration(seconds: 1));
    await t.scrollUntilVisible(find.byKey(const ValueKey('how_to_after')), 200, scrollable: find.byType(Scrollable).first);
    await t.pump(const Duration(seconds: 1));
    await t.tap(find.byKey(const ValueKey('how_to_xray')));
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    expect(_picture(t), Illustrations.xrayFile.id);
    await t.pump(const Duration(seconds: 6));
    await t.pump();
    expect(_picture(t), Illustrations.noRecords.id);
    for (var i = 0; i < 3; i++) {
      await t.pump(const Duration(seconds: 6));
    }
    expect(_picture(t), Illustrations.noRecords.id);
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
  });
}
