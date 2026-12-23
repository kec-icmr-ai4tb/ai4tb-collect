import 'dart:io';

import 'package:ai4tb_collect/core/forms/form_definition.dart';
import 'package:ai4tb_collect/core/forms/form_logic.dart';
import 'package:ai4tb_collect/core/forms/form_providers.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final form = FormDefinition.parse(File(labFormAsset).readAsStringSync());
  final logic = FormLogic(form, clock: () => DateTime(2026, 12, 22, 15));
  final visit = FormDefinition.parse(File(visitFormAsset).readAsStringSync());

  List<String> offered(String key, Map<String, String?> values) =>
      [for (final c in logic.offeredChoices(form.questions[key]!, values)) c.value];

  test('the lab form loads, with a per-test step and the roles the app needs', () {
    expect(form.formId, 'labs');
    expect(form.version, isNotEmpty);
    expect(form.stepWithRole(StepRoles.labTest), 0);
    expect(form.questionWithRole(QuestionRoles.labTestType)?.key, 'lab_test_type');
    expect(form.questionWithRole(QuestionRoles.finalClassification)?.key, 'final_classification');
    expect(form.questions.values.where((q) => q.store == AnswerStore.identifiers), isEmpty);
    expect(form.stepWithTestCode('chest_xray'), 1);
  });

  test('the visit form marks the audio consent question for the export', () {
    expect(visit.questionWithRole(QuestionRoles.consentAudio)?.key, 'consent_audio_storage');
  });

  test('every test of the visit has a place in the lab form', () {
    final types = {for (final c in form.questions['lab_test_type']!.activeChoices) c.value};
    for (final c in visit.questionWithRole(QuestionRoles.testsPlanned)!.choices) {
      if (c.exclusive) continue;
      expect(types.contains(c.value) || form.stepWithTestCode(c.value) != null, isTrue, reason: c.value);
    }
  });

  test('CBNAAT / TrueNat: Positive, Negative, Invalid; rifampicin only when positive', () {
    final naat = {'lab_test_type': 'cbnaat'};
    expect(offered('lab_result', naat), ['mtb_detected', 'mtb_not_detected', 'no_valid_result', 'not_done']);
    var shown = logic.visibility({...naat, 'lab_result': 'mtb_detected'});
    expect(shown['lab_rif_resistance'], isTrue);
    expect(shown['lab_result_date'], isTrue);
    expect(shown['lab_smear_grade'], isFalse);
    expect(offered('lab_rif_resistance', naat), ['detected', 'not_detected', 'not_written']);
    shown = logic.visibility({...naat, 'lab_result': 'mtb_not_detected'});
    expect(shown['lab_rif_resistance'], isFalse);
    final positive = form.questions['lab_result']!.choice('mtb_detected')!;
    expect(positive.labelFor(naat)!.en, 'Positive (MTB detected)');
  });

  test('AFB smear: only Positive and Negative, a grade when positive, the smear wording', () {
    final smear = {'lab_test_type': 'afb_smear'};
    expect(offered('lab_result', smear), ['mtb_detected', 'mtb_not_detected', 'not_done']);
    expect(logic.visibility({...smear, 'lab_result': 'mtb_detected'})['lab_smear_grade'], isTrue);
    expect(logic.visibility({...smear, 'lab_result': 'mtb_not_detected'})['lab_smear_grade'], isFalse);
    expect(offered('lab_smear_grade', smear), ['scanty', '1plus', '2plus', '3plus', 'not_written']);
    expect(form.questions['lab_result']!.choice('mtb_detected')!.labelFor(smear)!.en, 'Positive');
  });

  test('culture: one stored code, with Positive opening the type row', () {
    final culture = logic.visibility({'lab_test_type': 'culture', 'lab_culture_result': 'positive_ntm'});
    expect(culture['lab_result'], isFalse);
    expect(culture['lab_culture_result'], isTrue);
    expect(culture['lab_result_date'], isTrue);
    final q = form.questions['lab_culture_result']!;
    expect(q.groups.keys, ['positive']);
    expect([for (final c in q.activeChoices) if (c.group == 'positive') c.value],
        ['positive_mtb', 'positive_ntm', 'positive_type_not_written']);
    expect(q.choice('positive_mtb')!.tbPositive, isTrue);
    expect(q.choice('positive_ntm')!.tbPositive, isFalse);
  });

  test('every test: sputum pre-selected, report date today, a "not done" button', () {
    expect(logic.initialValue(form.questions['lab_sample_type']!), 'sputum');
    expect(logic.initialValue(form.questions['lab_result_date']!), '2026-12-22');
    expect(offered('lab_sample_type', {}), ['sputum', 'bal']);
    for (final key in ['lab_result', 'lab_culture_result', 'xray_read']) {
      expect(form.questions[key]!.choices.where((c) => c.notDone), hasLength(1), reason: key);
    }
  });

  test('removed from the lab entry: sample date, other test or sample, notes', () {
    for (final key in ['lab_sample_date', 'lab_test_other', 'lab_sample_other', 'lab_notes', 'final_notes', 'final_not_tb_other']) {
      expect(form.questions[key]!.isRetired, isTrue, reason: key);
      expect(logic.visibility({'lab_test_type': 'other', 'lab_sample_type': 'other'})[key], isFalse, reason: key);
    }
    final asked = [for (final q in form.questions.values) if (!q.isRetired && q.type == QuestionType.text) q.key];
    expect(asked, isEmpty);
  });

  test('old entries keep their codes: retired choices still have labels', () {
    final type = form.questions['lab_test_type']!;
    for (final code in ['zn_smear', 'fluorescent_smear', 'culture_lj', 'culture_mgit', 'other']) {
      expect(type.choice(code)!.isRetired, isTrue);
      expect(type.choice(code)!.label!.ta, isNotEmpty);
    }
    expect(form.questions['lab_result']!.choice('pending')!.isRetired, isTrue);
    final oldPending = logic.visibility({'lab_test_type': 'cbnaat', 'lab_result': 'pending'});
    expect(oldPending['lab_result_date'], isFalse);
    expect(
      FormLogic.labExportValue(form.questions['lab_rif_resistance']!, 'no_mtb', shown: false, savedWith: '1.1.0-draft'),
      'no_mtb',
    );
  });

  test('"not TB" asks what it is instead', () {
    expect(logic.visibility({'final_classification': 'confirmed_ptb'})['final_not_tb_condition'], isFalse);
    final notTb = logic.visibility({'final_classification': 'not_tb', 'final_not_tb_condition': 'other'});
    expect(notTb['final_not_tb_condition'], isTrue);
    expect(notTb['final_not_tb_other'], isFalse);
  });
}
