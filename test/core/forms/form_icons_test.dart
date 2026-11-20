import 'dart:io';

import 'package:ai4tb_collect/core/forms/form_definition.dart';
import 'package:ai4tb_collect/core/forms/form_providers.dart';
import 'package:ai4tb_collect/core/ui/app_icons.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final asset in [visitFormAsset, labFormAsset]) {
    test('every icon named in $asset exists in the app\'s icon catalogue', () {
      final form = FormDefinition.parse(File(asset).readAsStringSync());
      final names = {
        for (final step in form.steps) ?step.icon,
        for (final q in form.questions.values) ...[?q.icon, for (final c in q.choices) ?c.icon],
      };
      expect(names, isNotEmpty);
      expect(names.difference(AppIcons.catalogue.keys.toSet()), isEmpty);
      expect(form.steps.every((s) => s.icon != null), isTrue, reason: 'every step shows an icon in the progress row');
    });
  }
}
