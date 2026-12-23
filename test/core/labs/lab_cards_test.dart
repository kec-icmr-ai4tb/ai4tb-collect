import 'dart:convert';
import 'dart:io';

import 'package:ai4tb_collect/core/db/app_database.dart';
import 'package:ai4tb_collect/core/db/lab_repository.dart';
import 'package:ai4tb_collect/core/forms/form_definition.dart';
import 'package:ai4tb_collect/core/forms/form_providers.dart';
import 'package:ai4tb_collect/core/labs/lab_cards.dart';
import 'package:flutter_test/flutter_test.dart';

final _at = DateTime.utc(2026, 12, 22);

LabResultRow _entry(
  int n,
  Map<String, String> answers, {
  String status = LabStatus.kept,
  String version = '1.2.0-draft',
}) => LabResultRow(
  id: 'l$n',
  studyId: 'TEST-HUB-0001',
  testNumber: n,
  formId: 'labs',
  formVersion: version,
  answers: jsonEncode(answers),
  status: status,
  createdAt: _at,
  createdBy: 'W-01',
  updatedAt: _at,
  deviceId: 'd',
  appVersion: '1',
  isTest: true,
);

AddedTestRow _added(String code, {String status = LabStatus.kept}) => AddedTestRow(
  id: 'a-$code',
  studyId: 'TEST-HUB-0001',
  testCode: code,
  status: status,
  addedAt: _at,
  addedBy: 'W-01',
  deviceId: 'd',
  appVersion: '1',
  formVersion: '1.2.0-draft',
  isTest: true,
);

void main() {
  final labs = LabCards(
    labForm: FormDefinition.parse(File(labFormAsset).readAsStringSync()),
    visitForm: FormDefinition.parse(File(visitFormAsset).readAsStringSync()),
  );

  List<(String, LabCardStatus)> cards(LabOverview o) => [for (final c in o.cards) (c.testCode, c.status)];

  test('one Waiting card per chosen test, in the form order; "None of these yet" makes no card', () {
    final o = labs.build(planned: 'cbnaat;culture;chest_xray');
    expect(cards(o), [
      ('cbnaat', LabCardStatus.waiting),
      ('culture', LabCardStatus.waiting),
      ('chest_xray', LabCardStatus.waiting),
    ]);
    expect(labs.build(planned: 'none').cards, isEmpty);
    expect(o.warnings.single.kind, LabWarningKind.testsWaiting);
    expect(o.warnings.single.cards.map((c) => c.testCode), ['cbnaat', 'culture', 'chest_xray']);
  });

  test('Entered, Not done and Waiting come from the result; set-aside entries do not count', () {
    final o = labs.build(
      planned: 'cbnaat;afb_smear;culture;chest_xray',
      tests: [
        _entry(1, {'lab_test_type': 'cbnaat', 'lab_result': 'mtb_detected', 'lab_rif_resistance': 'not_written'}),
        _entry(2, {'lab_test_type': 'afb_smear', 'lab_result': 'not_done'}),
        _entry(3, {'lab_test_type': 'culture', 'lab_culture_result': 'negative'}, status: LabStatus.rejected),
      ],
      classification: {'xray_read': 'not_read'},
    );
    expect(cards(o), [
      ('cbnaat', LabCardStatus.entered),
      ('afb_smear', LabCardStatus.notDone),
      ('culture', LabCardStatus.waiting),
      ('chest_xray', LabCardStatus.notDone),
    ]);
  });

  test(
    'old entries join the card of their test: ZN smear → AFB smear, LJ culture → culture; "not ready yet" is Waiting',
    () {
      final o = labs.build(
        tests: [
          _entry(1, {
            'lab_test_type': 'zn_smear',
            'lab_result': 'mtb_detected',
            'lab_smear_grade': '2plus',
          }, version: '1.1.0-draft'),
          _entry(2, {'lab_test_type': 'culture_lj', 'lab_culture_result': 'pending'}, version: '1.1.0-draft'),
          _entry(3, {
            'lab_test_type': 'other',
            'lab_test_other': 'LPA',
            'lab_result': 'invalid',
          }, version: '1.1.0-draft'),
        ],
      );
      expect(cards(o), [
        ('afb_smear', LabCardStatus.entered),
        ('culture', LabCardStatus.waiting),
        ('other', LabCardStatus.entered),
      ]);
      expect(o.cards.first.entries.single.id, 'l1');
    },
  );

  test('a test added later gets a card; a set-aside one does not; every test of the form can be added', () {
    final o = labs.build(
      planned: 'cbnaat',
      added: [
        _added('truenat'),
        _added('culture', status: LabStatus.rejected),
      ],
    );
    expect(cards(o), [('cbnaat', LabCardStatus.waiting), ('truenat', LabCardStatus.waiting)]);
    expect(o.cards.last.added?.testCode, 'truenat');
    expect(labs.addableTests(o.cards.map((c) => c.testCode)).map((c) => c.value), [
      'afb_smear',
      'culture',
      'chest_xray',
    ]);
  });

  test('the latest entry decides the card (a repeat CBNAAT after an invalid one)', () {
    final o = labs.build(
      planned: 'cbnaat',
      tests: [
        _entry(1, {'lab_test_type': 'cbnaat', 'lab_result': 'no_valid_result'}),
        _entry(2, {'lab_test_type': 'cbnaat', 'lab_result': 'mtb_not_detected'}),
      ],
    );
    expect(o.cards.single.entries.map((e) => e.testNumber), [1, 2]);
    expect(o.cards.single.status, LabCardStatus.entered);
  });

  group('warnings (never blocking)', () {
    List<LabWarningKind> kinds(LabOverview o) => [for (final w in o.warnings) w.kind];

    test('a positive test with "Not TB"', () {
      for (final positive in [
        {'lab_test_type': 'cbnaat', 'lab_result': 'mtb_detected'},
        {'lab_test_type': 'afb_smear', 'lab_result': 'mtb_detected'},
        {'lab_test_type': 'culture', 'lab_culture_result': 'positive_mtb'},
        {'lab_test_type': 'culture', 'lab_culture_result': 'positive_type_not_written'},
      ]) {
        final o = labs.build(tests: [_entry(1, positive)], classification: {'final_classification': 'not_tb'});
        expect(kinds(o), [LabWarningKind.positiveButNotTb], reason: '$positive');
      }
    });

    test('NTM does not count as TB-positive', () {
      final ntm = [
        _entry(1, {'lab_test_type': 'culture', 'lab_culture_result': 'positive_ntm'}),
      ];
      expect(kinds(labs.build(tests: ntm, classification: {'final_classification': 'not_tb'})), isEmpty);
      expect(kinds(labs.build(tests: ntm, classification: {'final_classification': 'confirmed_ptb'})), [
        LabWarningKind.confirmedWithoutPositive,
      ]);
    });

    test('"Confirmed TB" with a positive test, or other classifications, give no warning', () {
      final positive = [
        _entry(1, {'lab_test_type': 'cbnaat', 'lab_result': 'mtb_detected'}),
      ];
      expect(kinds(labs.build(tests: positive, classification: {'final_classification': 'confirmed_ptb'})), isEmpty);
      expect(kinds(labs.build(classification: {'final_classification': 'clinical_tb'})), isEmpty);
    });
  });
}
