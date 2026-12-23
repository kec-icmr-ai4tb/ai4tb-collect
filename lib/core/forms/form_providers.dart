import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../db/db_providers.dart';
import 'form_definition.dart';

const visitFormAsset = 'assets/forms/visit_form_v1.json';
const labFormAsset = 'assets/forms/lab_form_v1.json';

final visitFormProvider = FutureProvider<FormDefinition>(
  (ref) async => FormDefinition.parse(await rootBundle.loadString(visitFormAsset)),
);

final labFormProvider = FutureProvider<FormDefinition>(
  (ref) async => FormDefinition.parse(await rootBundle.loadString(labFormAsset)),
);

/// The tests offered at [site] on the visit's tests step: the admin's choice, or the form's
/// defaults for the site. Null when the form has no tests question.
Set<String>? siteTestCodes(FormDefinition form, String site, Set<String>? chosen) {
  final q = form.questionWithRole(QuestionRoles.testsPlanned);
  if (q == null) return null;
  return chosen ?? (q.siteDefaults[site] ?? [for (final c in q.activeChoices) if (!c.exclusive) c.value]).toSet();
}

final siteTestsProvider = FutureProvider.family<Set<String>?, String>((ref, site) async {
  final form = await ref.watch(visitFormProvider.future);
  final chosen = await ref.watch(phoneSettingsRepositoryProvider).siteTests(site);
  return siteTestCodes(form, site, chosen);
});
