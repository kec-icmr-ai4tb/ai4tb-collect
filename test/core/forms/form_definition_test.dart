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

    test('parses, with 11 steps and a version', () {
      expect(form.steps, hasLength(11));
      expect(form.steps.map((s) => s.kind).skip(7), [StepKind.cough, StepKind.xray, StepKind.review, StepKind.finish]);
      expect(form.steps[7].cough!.maxAttempts, 3);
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

    Map<String, Object?> step(String key, String kind, [Map<String, Object?> extra = const {}]) => {
      'key': key,
      'kind': kind,
      'title': {'en': key, 'ta': key},
      ...extra,
    };

    Map<String, Object?> steps(List<Map<String, Object?>> list) => {'formId': 'test', 'version': '0.1', 'steps': list};

    final first = step('one', 'questions', {
      'questions': [_q('audio_ok', 'yes_no')],
    });

    test('accepts review and finish at the end, without questions', () {
      final form = _parse(steps([first, step('review', 'review'), step('finish', 'finish')]));
      expect(form.stepOfKind(StepKind.finish), 2);
    });

    test('rejects finish that is not last, or review not right before it', () {
      expect(() => _parse(steps([first, step('finish', 'finish'), step('review', 'review')])), throwsFormatException);
      expect(() => _parse(steps([step('review', 'review'), first, step('finish', 'finish')])), throwsFormatException);
    });

    test('a cough step needs its recording settings', () {
      final cough = step('cough', 'cough', {
        'questions': [_q('quiet', 'yes_no')],
      });
      expect(() => _parse(steps([first, cough])), throwsFormatException);
      cough['settings'] = {'ambientSeconds': 3, 'coughSeconds': 10, 'maxAttempts': 3};
      expect(_parse(steps([first, cough])).steps[1].cough!.coughSeconds, 10);
    });

    test('a step can only be skipped based on an earlier step', () {
      final skippable = step('two', 'questions', {
        'showIf': {'field': 'audio_ok', 'equals': 'yes'},
        'questions': [_q('later', 'yes_no')],
      });
      expect(_parse(steps([first, skippable])).steps[1].showIf, isNotNull);
      final selfRef = step('two', 'questions', {
        'showIf': {'field': 'later', 'equals': 'yes'},
        'questions': [_q('later', 'yes_no')],
      });
      expect(() => _parse(steps([first, selfRef])), throwsFormatException);
    });

    test('a date needs its earliest date', () {
      expect(() => _parse(_form([_q('d', 'date')])), throwsFormatException);
      final form = _parse(_form([_q('d', 'date', {'minDate': '2020-01-01', 'softMaxDaysAgo': 30})]));
      expect(form.questions['d']!.minDate, DateTime(2020));
    });

    test('rejects an unknown step kind', () {
      expect(() => _parse(steps([step('x', 'video', {'questions': [_q('a', 'yes_no')]})])), throwsFormatException);
    });

    test('rejects an identifier before the registration step', () {
      final q = _q('phone', 'text', {'store': 'identifiers'});
      expect(() => _parse(_form([q])), throwsFormatException);
      expect(_parse(_form([q], role: 'registration')).questions['phone']!.store, AnswerStore.identifiers);
    });
  });
}
