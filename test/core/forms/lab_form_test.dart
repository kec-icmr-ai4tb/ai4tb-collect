import 'dart:io';

import 'package:ai4tb_collect/core/forms/form_definition.dart';
import 'package:ai4tb_collect/core/forms/form_logic.dart';
import 'package:ai4tb_collect/core/forms/form_providers.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final form = FormDefinition.parse(File(labFormAsset).readAsStringSync());
  final logic = FormLogic(form);

  test('the lab form loads, with a per-test step and the roles the app needs', () {
    expect(form.formId, 'labs');
    expect(form.version, isNotEmpty);
    expect(form.stepWithRole(StepRoles.labTest), 0);
    expect(form.questionWithRole(QuestionRoles.labTestType)?.key, 'lab_test_type');
    expect(form.questionWithRole(QuestionRoles.finalClassification)?.key, 'final_classification');
    expect(form.questions.values.where((q) => q.store == AnswerStore.identifiers), isEmpty);
  });

  test('the visit form marks the audio consent question for the export', () {
    final visit = FormDefinition.parse(File(visitFormAsset).readAsStringSync());
    expect(visit.questionWithRole(QuestionRoles.consentAudio)?.key, 'consent_audio_storage');
  });

  test('NAAT tests ask for rifampicin resistance once there is a result; a pending result needs no date', () {
    var shown = logic.visibility({'lab_test_type': 'cbnaat', 'lab_result': 'pending'});
    expect(shown['lab_rif_resistance'], isFalse);
    expect(shown['lab_result_date'], isFalse);
    expect(shown['lab_culture_result'], isFalse);

    shown = logic.visibility({'lab_test_type': 'cbnaat', 'lab_result': 'mtb_detected'});
    expect(shown['lab_rif_resistance'], isTrue);
    expect(shown['lab_result_date'], isTrue);
    expect(shown['lab_smear_grade'], isFalse);
  });

  test('smears ask for a grade, cultures have their own result', () {
    expect(logic.visibility({'lab_test_type': 'zn_smear', 'lab_result': 'mtb_detected'})['lab_smear_grade'], isTrue);
    final culture = logic.visibility({'lab_test_type': 'culture_mgit', 'lab_culture_result': 'positive_ntm'});
    expect(culture['lab_result'], isFalse);
    expect(culture['lab_culture_result'], isTrue);
    expect(culture['lab_result_date'], isTrue);
    expect(culture['lab_rif_resistance'], isFalse);
  });

  test('"not TB" asks what it is instead', () {
    expect(logic.visibility({'final_classification': 'confirmed_ptb'})['final_not_tb_condition'], isFalse);
    final notTb = logic.visibility({'final_classification': 'not_tb', 'final_not_tb_condition': 'other'});
    expect(notTb['final_not_tb_condition'], isTrue);
    expect(notTb['final_not_tb_other'], isTrue);
  });
}
