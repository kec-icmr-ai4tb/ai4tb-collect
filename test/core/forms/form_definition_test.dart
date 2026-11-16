import 'dart:convert';
import 'dart:io';

import 'package:ai4tb_collect/core/forms/form_definition.dart';
import 'package:ai4tb_collect/core/forms/form_providers.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, Object?> _form(List<Map<String, Object?>> questions, {String? role}) => {
  'formId': 'test',
  'version': '0.1',
  'steps': [
    {
      'key': 'one',
      'role': ?role,
      'title': {'en': 'One', 'ta': 'ஒன்று'},
      'questions': questions,
    },
  ],
};

Map<String, Object?> _q(String key, String type, [Map<String, Object?> extra = const {}]) => {
  'key': key,
  'type': type,
  'label': {'en': key, 'ta': key},
  ...extra,
};

FormDefinition _parse(Map<String, Object?> json) => FormDefinition.parse(jsonEncode(json));

void main() {
  group('the real visit form file', () {
    late FormDefinition form;

    setUpAll(() => form = FormDefinition.parse(File(visitFormAsset).readAsStringSync()));

    test('parses, with 7 steps and a version', () {
      expect(form.steps, hasLength(7));
      expect(form.version, isNotEmpty);
      expect(form.registrationStep, 2);
    });

    test('identifiers are only on the registration step', () {
      final identifierKeys = form.questions.values.where((q) => q.store == AnswerStore.identifiers).map((q) => q.key);
      expect(identifierKeys, unorderedEquals(['hospital_reg_no', 'nikshay_id', 'contact_phone']));
      for (final key in identifierKeys) {
        expect(form.questions[key]!.stepIndex, form.registrationStep);
      }
    });

    test('has the cohort and consent roles', () {
      expect(form.questionWithRole(QuestionRoles.cohort)?.key, 'cohort');
      expect(form.questionWithRole(QuestionRoles.consentObtained)?.mustEqual, 'yes');
    });

    test('symptoms use Yes / No / Don\'t know', () {
      final cough = form.questions['cough']!;
      expect(cough.choices.map((c) => c.value), ['yes', 'no', 'dont_know']);
    });
  });

  group('form file checks', () {
    test('rejects a duplicate key', () {
      expect(() => _parse(_form([_q('a', 'text'), _q('a', 'text')])), throwsFormatException);
    });

    test('rejects missing Tamil text', () {
      final q = _q('a', 'text')..['label'] = {'en': 'A'};
      expect(() => _parse(_form([q])), throwsFormatException);
    });

    test('rejects a show-if that points at a later question', () {
      final json = _form([
        _q('a', 'yes_no', {
          'showIf': {'field': 'b', 'equals': 'yes'},
        }),
        _q('b', 'yes_no'),
      ]);
      expect(() => _parse(json), throwsFormatException);
    });

    test('rejects a number without limits', () {
      expect(() => _parse(_form([_q('a', 'number')])), throwsFormatException);
    });

    test('rejects limits in the wrong order', () {
      final q = _q('a', 'number', {'min': 0, 'max': 10, 'softMin': 20});
      expect(() => _parse(_form([q])), throwsFormatException);
    });

    test('rejects a reserved code as a choice', () {
      final q = _q('a', 'single_choice', {
        'choices': [
          {
            'value': 'not_answered',
            'label': {'en': 'x', 'ta': 'x'},
          },
        ],
      });
      expect(() => _parse(_form([q])), throwsFormatException);
    });

    test('rejects an identifier before the registration step', () {
      final q = _q('phone', 'text', {'store': 'identifiers'});
      expect(() => _parse(_form([q])), throwsFormatException);
      expect(_parse(_form([q], role: 'registration')).questions['phone']!.store, AnswerStore.identifiers);
    });
  });
}
