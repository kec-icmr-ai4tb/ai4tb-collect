import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../context/app_context.dart';
import '../i18n/app_localizations.dart';
import '../i18n/language_switch.dart';
import '../theme/app_theme.dart';

/// The frame every screen uses: top bar with the language switch, and the red
/// test-data banner while the phone is not registered.
class AppScaffold extends ConsumerWidget {
  const AppScaffold({super.key, required this.body, this.title, this.showBack = true});

  final Widget body;
  final Widget? title;
  final bool showBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isTest = ref.watch(appContextProvider).value?.isTest ?? false;
    return Scaffold(
      appBar: AppBar(
        title: title,
        automaticallyImplyLeading: showBack,
        titleSpacing: showBack ? null : 4,
        actions: const [LanguageSwitch()],
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (isTest) const _TestDataBanner(),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }
}

class _TestDataBanner extends StatelessWidget {
  const _TestDataBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.testBanner,
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.gutter, vertical: 6),
      child: Text(
        AppLocalizations.of(context).testDataBanner,
        textAlign: TextAlign.center,
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16),
      ),
    );
  }
}
