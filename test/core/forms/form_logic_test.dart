import 'dart:io';

import 'package:ai4tb_collect/core/forms/form_definition.dart';
import 'package:ai4tb_collect/core/forms/form_logic.dart';
import 'package:ai4tb_collect/core/forms/form_providers.dart';
import 'package:ai4tb_collect/core/forms/show_if.dart';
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
      final values = {'smoking': 'current'};
      expect(logic.visibility(values)['smoking_type'], isTrue);
      expect(logic.visibility({...values, 'smoking': 'never'})['smoking_type'], isFalse);
      final earlier = {'prev_tb_treatment': 'yes'};
      expect(logic.visibility(earlier)['prev_tb_site'], isTrue);
      expect(logic.visibility({'prev_tb_treatment': 'no'})['prev_tb_site'], isFalse);
    });

    test('retired questions are never asked, but still count when reading old entries', () {
      final values = {'cohort': 'C', 'c_condition': 'other'};
      expect(logic.visibility(values)['c_condition_other'], isFalse);
      expect(logic.visibility(values, historical: true)['c_condition_other'], isTrue);
      expect(logic.visibility(values, historical: true)['education'], isTrue);
      expect(logic.visibility({})['nikshay_id'], isFalse);
      expect(logic.visibility({})['contact_phone'], isFalse);
      expect(logic.visibility({})['hospital_reg_no'], isTrue);
    });
  });

  group('Stage 7 form changes', () {
    test('Nikshay ID and phone are no longer asked; the hospital ID is typed twice, in capitals', () {
      final registration = form.steps[form.registrationStep!];
      final asked = [for (final q in registration.questions) if (!q.isRetired) q.key];
      expect(asked, ['hospital_reg_no']);
      final id = q('hospital_reg_no');
      expect(id.role, QuestionRoles.hospitalId);
      expect(id.confirmTwice, isTrue);
      expect(id.required, isTrue);
      expect(logic.checkInput(id, '  op-123/a ').value, 'OP-123/A');
      expect(logic.checkInput(id, 'OP 123').problem, InputProblem.badFormat);
      expect(logic.checkInput(id, 'OP_123').problem, InputProblem.badFormat);
      for (final site in ['HUB', 'OTY', 'CHN']) {
        expect(id.labelAt(site).en, isNotEmpty);
      }
    });

    test('no typed "other" boxes are asked any more, except the hospital ID and consent serial', () {
      final typed = [
        for (final q in form.questions.values)
          if (q.type == QuestionType.text && !q.isRetired) q.key,
      ];
      expect(typed, unorderedEquals(['consent_serial', 'hospital_reg_no']));
    });

    test('the tests step is just before Review, with site defaults from the form', () {
      final tests = form.questionWithRole(QuestionRoles.testsPlanned)!;
      expect(tests.type, QuestionType.multiChoice);
      expect(tests.stepIndex, form.stepOfKind(StepKind.review)! - 1);
      expect(tests.choices.map((c) => c.value), ['cbnaat', 'truenat', 'afb_smear', 'culture', 'chest_xray', 'none']);
      expect(tests.siteDefaults['HUB'], ['cbnaat', 'afb_smear', 'culture', 'chest_xray']);
      expect(tests.siteDefaults['OTY'], ['cbnaat', 'truenat', 'afb_smear', 'culture', 'chest_xray']);
      expect(tests.addedIn, '1.3.0-draft');
    });

    test('ticking tests: stored in form order, "None of these yet" clears the others', () {
      final tests = q('tests_planned');
      var v = logic.toggle(tests, null, 'culture');
      v = logic.toggle(tests, v, 'cbnaat');
      expect(v, 'cbnaat;culture');
      expect(logic.toggle(tests, v, 'none'), 'none');
      expect(logic.toggle(tests, 'none', 'afb_smear'), 'afb_smear');
      expect(logic.toggle(tests, 'afb_smear', 'afb_smear'), isNull);
      expect(splitCodes('cbnaat;culture'), ['cbnaat', 'culture']);
    });

    test('the site filters the tests offered; "None" is always offered', () {
      final tests = q('tests_planned');
      final offered = logic.offeredChoices(tests, {}, allowed: {'cbnaat', 'chest_xray'});
      expect(offered.map((c) => c.value), ['cbnaat', 'chest_xray', 'none']);
    });

    test('"includes" show-if on a multi-choice answer', () {
      final rule = Includes('tests_planned', 'chest_xray');
      expect(rule.matches({'tests_planned': 'cbnaat;chest_xray'}), isTrue);
      expect(rule.matches({'tests_planned': 'cbnaat'}), isFalse);
      expect(rule.matches({}), isFalse);
    });

    test('optional details are folded under "More"; the must-have questions stay required', () {
      for (final key in ['respiratory_rate', 'spo2', 'chest_pain', 'alcohol', 'tb_contact', 'xray_place']) {
        expect(q(key).more, isTrue, reason: key);
        expect(q(key).required, isFalse, reason: key);
      }
      for (final key in [
        'cohort', 'consent_written', 'consent_audio_storage', 'age_years', 'sex', 'height_cm', 'weight_kg',
        'temperature_f', 'heart_rate', 'cough', 'cough_days', 'haemoptysis', 'fever', 'night_sweats', 'weight_loss',
        'prev_tb_treatment', 'on_tb_treatment', 'on_tb_treatment_days', 'diabetes', 'hiv_status', 'xray_available',
        'smoked_7d', 'prev_tb_site', 'tests_planned',
      ]) {
        expect(q(key).required, isTrue, reason: key);
        expect(q(key).more, isFalse, reason: key);
      }
      for (final key in ['education', 'ses_category', 'other_symptoms', 'occupation', 'residence', 'xray_source']) {
        expect(q(key).isRetired, isTrue, reason: key);
      }
    });

    test('new questions are "not asked" for older entries; retired ones from their version on', () {
      expect(q('smoked_7d').notAskedIn('1.2.0-draft'), isTrue);
      expect(q('smoked_7d').notAskedIn('1.3.0-draft'), isFalse);
      expect(q('education').notAskedIn('1.2.0-draft'), isFalse);
      expect(q('education').notAskedIn('1.3.0-draft'), isTrue);
      expect(q('residence').notAskedIn('1.3.0-draft'), isFalse);
      expect(q('residence').notAskedIn('1.4.0-draft'), isTrue);
      expect(compareFormVersions('1.10.0-draft', '1.9.0'), 1);
      expect(compareFormVersions('1.2.0-draft', '1.2.0'), 0);
    });

    test('export codes: not applicable, not asked and not answered stay distinct', () {
      expect(FormLogic.visitExportValue(q('smoked_7d'), null, shown: true, savedWith: '1.2.0-draft'), 'not_asked');
      expect(FormLogic.visitExportValue(q('smoked_7d'), null, shown: true, savedWith: '1.3.0-draft'), 'not_answered');
      expect(FormLogic.visitExportValue(q('smoked_7d'), 'no', shown: true, savedWith: '1.3.0-draft'), 'no');
      expect(FormLogic.visitExportValue(q('prev_tb_site'), null, shown: false, savedWith: '1.3.0-draft'), 'not_applicable');
      expect(FormLogic.visitExportValue(q('education'), 'primary', shown: true, savedWith: '1.2.0-draft'), 'primary');
      expect(FormLogic.visitExportValue(q('education'), null, shown: true, savedWith: '1.3.0-draft'), 'not_asked');
      expect(FormLogic.visitExportValue(q('occupation'), 'office', shown: true, savedWith: '1.3.0-draft'), 'office');
      expect(FormLogic.visitExportValue(q('occupation'), null, shown: true, savedWith: '1.3.0-draft'), 'not_answered');
      expect(FormLogic.visitExportValue(q('occupation'), null, shown: true, savedWith: '1.4.0-draft'), 'not_asked');
    });

    test('a finished old visit does not count new questions as missing', () {
      final tests = step('tests');
      expect(logic.stepStatus(tests, {}).missing.map((q) => q.key), ['tests_planned']);
      expect(logic.stepStatus(tests, {}, savedWith: '1.2.0-draft').missing, isEmpty);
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
    test('a pattern is checked (old phone question, kept for old entries)', () {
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
      expect(status.missing.map((q) => q.key), ['c_condition']);
      expect(status.canProceed, isFalse);
    });

    test('ignores hidden questions', () {
      final status = logic.stepStatus(step('eligibility'), {'cohort': 'A'});
      expect(status.canProceed, isTrue);
    });

    test('"Not answered" does not count as an answer for a required question', () {
      final status = logic.stepStatus(step('eligibility'), {'cohort': 'C', 'c_condition': 'not_answered'});
      expect(status.missing.map((q) => q.key), ['c_condition']);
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
      expect(logic.unansweredOptional(step('vitals'), values).map((q) => q.key), ['respiratory_rate', 'spo2']);
      expect(logic.unansweredOptional(step('vitals'), {'spo2': '97', 'respiratory_rate': '16'}), isEmpty);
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
      expect(logic.visibility({'xray_available': 'yes'})['xray_source'], isFalse);
      expect(logic.visibility({'xray_available': 'yes'}, historical: true)['xray_source'], isTrue);
      expect(logic.visibility({'xray_available': 'yes'})['xray_view'], isTrue);
    });

    test('an X-ray older than 30 days needs a check', () {
      expect(logic.isUnusual(q('xray_date'), '2026-11-01'), isFalse);
      expect(logic.isUnusual(q('xray_date'), '2026-09-01'), isTrue);
      expect(logic.isUnusual(q('xray_date'), 'not_answered'), isFalse);
    });
  });
}
