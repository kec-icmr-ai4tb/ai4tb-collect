import 'dart:io';

import 'package:ai4tb_collect/core/forms/form_definition.dart';
import 'package:ai4tb_collect/core/forms/form_logic.dart';
import 'package:ai4tb_collect/core/forms/form_providers.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late FormDefinition form;
  late FormLogic logic;

  setUpAll(() {
    form = FormDefinition.parse(File(visitFormAsset).readAsStringSync());
    logic = FormLogic(form, clock: () => DateTime(2026, 11, 16));
  });

  int step(String key) => form.steps.indexWhere((s) => s.key == key);
  Question q(String key) => form.questions[key]!;

  group('show-if', () {
    test('fever days only shows when fever is Yes', () {
      expect(logic.visibility({})['fever_days'], isFalse);
      expect(logic.visibility({'fever': 'no'})['fever_days'], isFalse);
      expect(logic.visibility({'fever': 'dont_know'})['fever_days'], isFalse);
      expect(logic.visibility({'fever': 'yes'})['fever_days'], isTrue);
    });

    test('smoking type shows for former and current smokers', () {
      expect(logic.visibility({'smoking': 'never'})['smoking_type'], isFalse);
      expect(logic.visibility({'smoking': 'former'})['smoking_type'], isTrue);
      expect(logic.visibility({'smoking': 'current'})['smoking_type'], isTrue);
    });

    test('a follow-up of a hidden question is also hidden', () {
      final values = {'cohort': 'C', 'c_condition': 'other'};
      expect(logic.visibility(values)['c_condition_other'], isTrue);
      expect(logic.visibility({...values, 'cohort': 'A'})['c_condition_other'], isFalse);
    });
  });

  group('number entry', () {
    test('accepts a value in range and cleans it up', () {
      expect(logic.checkInput(q('weight_kg'), ' 62.50 ').value, '62.5');
      expect(logic.checkInput(q('weight_kg'), '60.0').value, '60');
      expect(logic.checkInput(q('age_years'), '45').value, '45');
    });

    test('blocks impossible values', () {
      expect(logic.checkInput(q('weight_kg'), '1').problem, InputProblem.belowMin);
      expect(logic.checkInput(q('weight_kg'), '301').problem, InputProblem.aboveMax);
      expect(logic.checkInput(q('spo2'), '101').problem, InputProblem.aboveMax);
    });

    test('blocks text, negative numbers and extra decimals', () {
      expect(logic.checkInput(q('weight_kg'), 'abc').problem, InputProblem.notANumber);
      expect(logic.checkInput(q('weight_kg'), '-5').problem, InputProblem.notANumber);
      expect(logic.checkInput(q('weight_kg'), '62.55').problem, InputProblem.tooManyDecimals);
      expect(logic.checkInput(q('age_years'), '45.5').problem, InputProblem.tooManyDecimals);
    });

    test('empty is not an error', () {
      final check = logic.checkInput(q('weight_kg'), '  ');
      expect(check.value, isNull);
      expect(check.problem, isNull);
    });

    test('a year cannot be in the future', () {
      expect(logic.checkInput(q('prev_tb_year'), '2026').value, '2026');
      expect(logic.checkInput(q('prev_tb_year'), '2027').problem, InputProblem.aboveMax);
      expect(logic.checkInput(q('prev_tb_year'), '1949').problem, InputProblem.belowMin);
    });

    test('possible but unusual values get a soft warning', () {
      expect(logic.isUnusual(q('weight_kg'), '250'), isTrue);
      expect(logic.isUnusual(q('weight_kg'), '62'), isFalse);
      expect(logic.isUnusual(q('temperature_f'), '107'), isTrue);
      expect(logic.isUnusual(q('temperature_f'), '98.6'), isFalse);
    });
  });

  group('text entry', () {
    test('phone number must be 10 digits', () {
      expect(logic.checkInput(q('contact_phone'), '9876543210').value, '9876543210');
      expect(logic.checkInput(q('contact_phone'), '98765').problem, InputProblem.badFormat);
      expect(logic.checkInput(q('contact_phone'), '98765abcde').problem, InputProblem.badFormat);
    });
  });

  test('BMI is calculated from height and weight', () {
    expect(logic.computed({'height_cm': '170', 'weight_kg': '65'})['bmi'], '22.5');
    expect(logic.computed({'height_cm': '170'})['bmi'], isNull);
  });

  group('step status', () {
    test('lists the required questions still to answer', () {
      final status = logic.stepStatus(step('eligibility'), {'cohort': 'C'});
      expect(status.missing.map((q) => q.key), ['c_condition', 'recruitment_source']);
      expect(status.canProceed, isFalse);
    });

    test('ignores hidden questions', () {
      final status = logic.stepStatus(step('eligibility'), {'cohort': 'A', 'recruitment_source': 'opd'});
      expect(status.canProceed, isTrue);
    });

    test('"Not answered" does not count as an answer for a required question', () {
      final status = logic.stepStatus(step('eligibility'), {'cohort': 'A', 'recruitment_source': 'not_answered'});
      expect(status.missing.map((q) => q.key), ['recruitment_source']);
    });

    test('consent = No blocks the visit', () {
      final status = logic.stepStatus(step('consent'), {'consent_written': 'no'});
      expect(status.blockedBy?.key, 'consent_written');
      expect(status.canProceed, isFalse);
    });

    test('an invalid entry blocks Next', () {
      final status = logic.stepStatus(step('demographics'), {}, invalid: {'age_years'});
      expect(status.invalid.map((q) => q.key), ['age_years']);
      expect(status.missing.map((q) => q.key), isNot(contains('age_years')));
    });

    test('collects unusual values for the "Are you sure?" check', () {
      final values = {
        'height_cm': '170',
        'weight_kg': '250',
        'temperature_f': '98.6',
        'heart_rate': '80',
        'respiratory_rate': '16',
      };
      final status = logic.stepStatus(step('vitals'), {...values, ...logic.computed(values)});
      expect(status.canProceed, isTrue);
      expect(status.unusual.map((q) => q.key), ['weight_kg', 'bmi']);
    });

    test('optional questions left empty are listed for "not answered"', () {
      final values = {'height_cm': '170'};
      expect(logic.unansweredOptional(step('vitals'), values).map((q) => q.key), ['spo2']);
      expect(logic.unansweredOptional(step('vitals'), {'spo2': '97'}), isEmpty);
    });
  });

  group('skipped steps and dates', () {
    test('no audio consent skips the cough step and hides its questions', () {
      final cough = step('cough_recording');
      final withConsent = {'consent_written': 'yes', 'consent_audio_storage': 'yes'};
      final without = {'consent_written': 'yes', 'consent_audio_storage': 'no'};
      expect(logic.stepVisibility(withConsent)[cough], isTrue);
      expect(logic.stepVisibility(without)[cough], isFalse);
      expect(logic.visibility(without)['env_room_quiet'], isFalse);
      expect(logic.nextShownStep(cough - 1, without), step('xray'));
      expect(logic.previousShownStep(step('xray'), without), cough - 1);
      expect(logic.nextShownStep(cough - 1, withConsent), cough);
    });

    test('a skipped step asks for nothing', () {
      final without = {'consent_written': 'yes', 'consent_audio_storage': 'no'};
      expect(logic.stepStatus(step('cough_recording'), without).missing, isEmpty);
    });

    test('X-ray details are asked only when it is available', () {
      expect(logic.visibility({'xray_available': 'no'})['xray_date'], isFalse);
      expect(logic.visibility({'xray_available': 'pending'})['xray_date'], isTrue);
      expect(logic.visibility({'xray_available': 'pending'})['xray_source'], isFalse);
      expect(logic.visibility({'xray_available': 'yes'})['xray_view'], isTrue);
    });

    test('an X-ray older than 30 days needs a check', () {
      expect(logic.isUnusual(q('xray_date'), '2026-11-01'), isFalse);
      expect(logic.isUnusual(q('xray_date'), '2026-09-01'), isTrue);
      expect(logic.isUnusual(q('xray_date'), 'not_answered'), isFalse);
    });
  });
}
