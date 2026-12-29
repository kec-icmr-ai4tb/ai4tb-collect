import 'dart:io';

import 'package:ai4tb_collect/core/scan/patient_id_check.dart';
import 'package:ai4tb_collect/core/scan/report_terms.dart';
import 'package:ai4tb_collect/core/scan/report_text.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final terms = ReportTerms.parse(File('assets/forms/lab_report_terms_v1.json').readAsStringSync());

  PatientIdMatch check(String id, List<String> lines, {double confidence = 1}) => checkPatientId([
    for (final (i, line) in lines.indexed)
      TextPiece(line, confidence: confidence, left: 0, right: 300, top: i * 40, bottom: i * 40 + 30),
  ], id, terms);

  test('the same ID, however it is written', () {
    expect(check('OPD/77-A', ['Name: X', 'OP No.: OPD/77-A', 'AFB smear 2+']), PatientIdMatch.same);
    expect(check('OPD/77-A', ['OP No : opd / 77 - a  Age 40']), PatientIdMatch.same);
    expect(check('123450', ['UHID:12345O']), PatientIdMatch.same, reason: 'O and 0 look alike');
    expect(check('77', ['UHID 77']), PatientIdMatch.same);
    expect(check('1234567', ['1234567   Male']), PatientIdMatch.same, reason: 'a long ID needs no label');
  });

  test('another ID after a label is different', () {
    expect(check('123456', ['UHID: 987654', 'MTB detected']), PatientIdMatch.different);
    expect(check('123456', ['Hospital No 1234567']), PatientIdMatch.different, reason: 'one digit more');
  });

  test('two IDs on the report: one of them is enough', () {
    expect(check('123456', ['IP No: 555111', 'UHID: 123456']), PatientIdMatch.same);
  });

  test('nothing certain is said without a clear ID', () {
    expect(check('123456', ['AFB smear', 'No AFB seen']), PatientIdMatch.notFound);
    expect(check('123456', ['UHID:', 'Lab No: 987654']), PatientIdMatch.notFound);
    expect(check('123456', ['UHID: 987654'], confidence: .3), PatientIdMatch.notFound, reason: 'read doubtfully');
    expect(check('77', ['Age 77', 'Phone 9977123456']), PatientIdMatch.notFound, reason: 'a short number could be anything');
    expect(check('123456', ['Phone 9912345678']), PatientIdMatch.notFound, reason: 'part of a longer number');
  });
}
