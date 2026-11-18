import 'package:ai4tb_collect/core/i18n/app_localizations.dart';
import 'package:ai4tb_collect/core/theme/app_theme.dart';
import 'package:ai4tb_collect/core/ui/illustrations.dart';
import 'package:ai4tb_collect/features/dev/style_gallery_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/motion_off.dart';

Widget _gallery(Locale locale) => ProviderScope(
  child: MaterialApp(
    theme: buildAppTheme(),
    locale: locale,
    supportedLocales: const [Locale('en'), Locale('ta')],
    localizationsDelegates: const [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
    home: const StyleGalleryScreen(),
  ),
);

/// Scrolls the open tab's list until [finder] is on screen.
Future<void> _scrollTo(WidgetTester t, String tab, Finder finder) async {
  final list = find.descendant(of: find.byKey(ValueKey('style_$tab')), matching: find.byType(Scrollable));
  await t.scrollUntilVisible(finder, 500, scrollable: list.first);
  await t.pumpAndSettle();
  expect(t.takeException(), isNull);
}

Future<void> _openTab(WidgetTester t, String label) async {
  await t.ensureVisible(find.text(label));
  await t.pumpAndSettle();
  await t.tap(find.text(label));
  await t.pumpAndSettle();
  expect(t.takeException(), isNull);
}

void main() {
  for (final locale in const [Locale('en'), Locale('ta')]) {
    testWidgets('every tab of the style gallery opens (${locale.languageCode}, largest font)', (t) async {
      t.view.physicalSize = const Size(1080, 2400);
      t.view.devicePixelRatio = 2.6;
      t.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(t.view.reset);
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      turnOffAnimations(t);

      await t.pumpWidget(_gallery(locale));
      await t.pumpAndSettle();
      final l10n = await AppLocalizations.delegate.load(locale);

      expect(find.text(l10n.stylePicturesHint), findsOneWidget);
      expect(find.text(l10n.styleAnimationsOff), findsOneWidget);
      await _scrollTo(t, 'pictures', find.text(pictureTitle(l10n, Illustrations.welcome)));
      expect(find.byType(IllustrationView), findsWidgets);
      expect(t.takeException(), isNull);

      await _openTab(t, l10n.styleTabMovements);
      await _scrollTo(t, 'movements', find.text(l10n.styleShowFollowUp));
      await t.tap(find.text(l10n.styleShowFollowUp));
      await t.pumpAndSettle();
      expect(find.text(l10n.styleFollowUpSample), findsOneWidget);
      await _scrollTo(t, 'movements', find.text(l10n.motionBreathe));

      await _openTab(t, l10n.styleTabLook);
      expect(find.text('primary'), findsOneWidget);

      await _openTab(t, l10n.styleTabControls);
      expect(find.text(l10n.styleButtons), findsOneWidget);
      await _scrollTo(t, 'controls', find.text('language'));
      await t.pumpWidget(const SizedBox());
    });
  }
}
