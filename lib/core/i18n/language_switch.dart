import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app_localizations.dart';
import 'locale_controller.dart';

/// The always-visible EN | தமிழ் toggle for the top bar.
class LanguageSwitch extends ConsumerWidget {
  const LanguageSwitch({super.key, this.onLight = false});

  /// Drawn on a light background (login, setup) instead of the blue top bar.
  final bool onLight;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final current = ref.watch(localeProvider).languageCode;

    Widget option(String code, String label) {
      final selected = current == code;
      return Semantics(
        selected: selected,
        button: true,
        child: InkWell(
          onTap: () => ref.read(localeProvider.notifier).set(Locale(code)),
          child: Container(
            constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: selected ? (onLight ? Theme.of(context).colorScheme.primary : Colors.white) : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: selected == onLight ? Colors.white : Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Container(
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          border: Border.all(color: onLight ? Theme.of(context).colorScheme.primary : Colors.white, width: 1.5),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [option('en', l10n.languageEnglish), option('ta', l10n.languageTamil)],
        ),
      ),
    );
  }
}
