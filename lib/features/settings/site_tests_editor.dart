import 'package:material_ui/material_ui.dart';

import '../../core/forms/form_definition.dart';
import '../../core/i18n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../visit/widgets/question_tile.dart';

/// The tests a hospital can choose from: the visit form's tests question without "None of these yet".
List<Choice> siteTestChoices(FormDefinition form) => [
  for (final c in form.questionWithRole(QuestionRoles.testsPlanned)?.activeChoices ?? const <Choice>[])
    if (!c.exclusive) c,
];

/// The tests' names in form order, e.g. "CBNAAT, AFB smear".
String siteTestsText(AppLocalizations l10n, String lang, FormDefinition form, Set<String> codes) {
  final names = [
    for (final c in siteTestChoices(form))
      if (codes.contains(c.value)) choiceLabel(l10n, c, lang),
  ];
  return names.isEmpty ? l10n.siteTestsNone : names.join(', ');
}

/// Picture cards to tick the tests done at a hospital.
class SiteTestsPicker extends StatelessWidget {
  const SiteTestsPicker({super.key, required this.form, required this.chosen, required this.onChanged});

  final FormDefinition form;
  final Set<String> chosen;
  final ValueChanged<Set<String>> onChanged;

  @override
  Widget build(BuildContext context) => PictureChoices(
    choices: siteTestChoices(form),
    multi: true,
    isChosen: (c) => chosen.contains(c.value),
    onTap: (c) => onChanged(chosen.contains(c.value) ? ({...chosen}..remove(c.value)) : {...chosen, c.value}),
  );
}

/// Settings: change the tests done at [siteLabel]. Returns the codes in form order, or null.
Future<List<String>?> editSiteTests(BuildContext context, FormDefinition form, String siteLabel, Set<String> current) {
  final l10n = AppLocalizations.of(context);
  var chosen = {...current};
  return showDialog<List<String>>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        title: Text(l10n.siteTestsTitle(siteLabel)),
        content: SizedBox(
          width: 420,
          child: SingleChildScrollView(
            child: SiteTestsPicker(form: form, chosen: chosen, onChanged: (v) => setState(() => chosen = v)),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
          FilledButton(
            key: const ValueKey('site_tests_save'),
            onPressed: () => Navigator.pop(context, [
              for (final c in siteTestChoices(form))
                if (chosen.contains(c.value)) c.value,
            ]),
            style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
            child: Text(l10n.save),
          ),
        ],
      ),
    ),
  );
}
