import 'dart:io';

import 'package:ai4tb_collect/core/forms/form_definition.dart';
import 'package:ai4tb_collect/core/forms/form_providers.dart';
import 'package:ai4tb_collect/core/scan/report_parser.dart';
import 'package:ai4tb_collect/core/scan/report_terms.dart';
import 'package:ai4tb_collect/core/scan/report_text.dart';
import 'package:flutter_test/flutter_test.dart';

const _termsFile = 'assets/forms/lab_report_terms_v1.json';

/// One piece per line; ` | ` separates pieces standing side by side.
List<TextPiece> page(String text, {double confidence = 1}) => [
  for (final (row, line) in text.trim().split('\n').indexed)
    for (final (column, part) in line.split(' | ').indexed)
      TextPiece(
        part.trim(),
        confidence: confidence,
        left: column * 400,
        right: column * 400 + 380,
        top: row * 40,
        bottom: row * 40 + 30,
      ),
];

void main() {
  final terms = ReportTerms.parse(File(_termsFile).readAsStringSync());
  final form = FormDefinition.parse(File(labFormAsset).readAsStringSync());
  final parser = ReportParser(terms);

  ReportReading read(String test, String text, {double confidence = 1}) => parser.parse(
    page(text, confidence: confidence),
    testCode: test,
    today: DateTime(2026, 12, 28),
    minDate: DateTime(2020),
  );

  /// The main result: the code, or `unclear` / `missing`.
  String result(String test, String text, {double confidence = 1}) {
    final r = read(test, text, confidence: confidence);
    final f = r[test == 'culture' ? ReportField.culture : ReportField.result];
    return f.value ?? f.status.name;
  }

  String field(ReportReading r, ReportField f) => r[f].value ?? r[f].status.name;

  test('every answer the scanner can give is offered by the lab form', () {
    final offeredTests = form.questionWithRole(QuestionRoles.labTestType)!.activeChoices.map((c) => c.value).toSet();
    expect(terms.tests.keys.toSet(), offeredTests);
    expect(terms.fields.keys.toSet(), ReportField.values.toSet());
    for (final target in terms.fields.values) {
      final q = form.questions[target.question];
      expect(q, isNotNull, reason: target.question);
      final offered = q!.activeChoices.map((c) => c.value).toSet();
      expect(offered, containsAll(target.values.values), reason: target.question);
    }
  });

  group('CBNAAT and TrueNat', () {
    final cases = {
      'GeneXpert MTB/RIF\nMTB Detected\nRif Resistance Not Detected': ('mtb_detected', 'not_detected'),
      'CBNAAT\nMTB DETECTED LOW, RIF Resistance NOT DETECTED': ('mtb_detected', 'not_detected'),
      'CBNAAT\nMTB : Detected (Medium) ; Rifampicin resistance : Detected': ('mtb_detected', 'detected'),
      'Xpert MTB/RIF Ultra | Result\nMTB | NOT DETECTED': ('mtb_not_detected', 'missing'),
      'CBNAAT: MTB not detected': ('mtb_not_detected', 'missing'),
      'CBNAAT - Negative': ('mtb_not_detected', 'missing'),
      'CBNAAT: -ve': ('mtb_not_detected', 'missing'),
      'CBNAAT +ve\nRif sensitive': ('mtb_detected', 'not_detected'),
      'CBNAAT Positive\nRif Resistant': ('mtb_detected', 'detected'),
      'CB-NAAT\nMTB\nDetected\nRifampicin Resistance\nNot detected': ('mtb_detected', 'not_detected'),
      'CBNAAT\nInvalid': ('no_valid_result', 'missing'),
      'CBNAAT\nError 5007': ('no_valid_result', 'missing'),
      'CBNAAT\nMTBNOTDETECTED': ('mtb_not_detected', 'missing'),
      'CBNAAT\nMTBDETECTED\nRifResistanceNotDetected': ('mtb_detected', 'not_detected'),
      'CBNAAT\nMTB n0t detected': ('mtb_not_detected', 'missing'),
      'CBNAAT\nMTB not detectod': ('mtb_not_detected', 'missing'),
      'CBNAAT\nMycobacterium tuberculosis complex not detected': ('mtb_not_detected', 'missing'),
      'CBNAAT\nHIV status: Positive\nMTB not detected': ('mtb_not_detected', 'missing'),
      'CBNAAT\nPrevious sputum smear positive\nMTB not detected': ('mtb_not_detected', 'missing'),
    };
    for (final MapEntry(:key, :value) in cases.entries) {
      test(key.replaceAll('\n', ' / '), () {
        final r = read('cbnaat', key);
        expect((field(r, ReportField.result), field(r, ReportField.rif)), value);
      });
    }

    test('the rifampicin result never stands in for the TB result', () {
      final r = read('truenat', 'TrueNat MTB-RIF Dx\nRif resistance: Not detected');
      expect(field(r, ReportField.result), 'missing');
      expect(field(r, ReportField.rif), 'not_detected');
    });

    test('details the form has no answer for are not forced into another answer', () {
      final trace = read('cbnaat', 'CBNAAT\nMTB detected - Trace\nRif resistance indeterminate');
      expect(field(trace, ReportField.result), 'unclear');
      expect(field(trace, ReportField.rif), 'unclear');
      expect(trace.notices, {ReportNotice.trace, ReportNotice.rifIndeterminate});
    });
  });

  group('messy handwriting, as the reader gave it back', () {
    test('results', () {
      final r = read('cbnaat', 'CBNAAT (GeneXpert) REPORT\nSpecimen | Sputrem\nMTB | Detetecl\nRifampicin resistance | Not detecteal');
      expect(field(r, ReportField.result), 'mtb_detected');
      expect(field(r, ReportField.rif), 'not_detected');
      expect(field(r, ReportField.sample), 'sputum');
      expect(result('truenat', 'TRUENAT REPORT\nMTB | Not dete tod\nRifampicin resistance'), 'mtb_not_detected');
      expect(result('culture', 'AFB CULTURE REPORT\nCulture result | No grewth'), 'negative');
      expect(result('afb_smear', 'AFB smear | Posituve'), 'mtb_detected');
    });

    test('a badly spelled word needs to stand next to what it is about', () {
      expect(result('cbnaat', 'CBNAAT\nDetetecl'), 'unclear');
    });

    test('a word that may hide "not" is not mended', () {
      for (final word in ['ndetetecl', 'nol detetecl', 'nt dete tod', 'undetetecl', 'no: detetecl', 'nat dtected']) {
        expect(result('cbnaat', 'CBNAAT\nMTB $word'), isNot('mtb_detected'), reason: word);
      }
    });

    test('two misread letters in "not detected" never give Positive', () {
      const line = 'mtb not detected';
      const letters = 'adeilnotcu01 .:';
      Iterable<String> misread(String s, int from) sync* {
        for (var i = from; i < s.length; i++) {
          yield s.replaceRange(i, i + 1, '');
          for (final c in letters.split('')) {
            yield s.replaceRange(i, i + 1, c);
            yield s.replaceRange(i, i, c);
          }
        }
      }

      final seen = <String>{};
      final wrong = <String>[];
      for (final once in misread(line, 4)) {
        for (final twice in misread(once, 4).where((v) => v.length < 5 || seen.add(v))) {
          if (result('cbnaat', 'CBNAAT\n$twice') == 'mtb_detected') wrong.add(twice);
        }
      }
      expect(wrong, isEmpty);
    });
  });

  group('never a wrong Positive or Negative', () {
    final empty = {
      'an unread word may have been "not"': ('cbnaat', 'CBNAAT\nMTB nol detected'),
      '"not" run into the next word': ('cbnaat', 'CBNAAT\nMTB ndetected'),
      '"not" alone at the end of a line': ('cbnaat', 'CBNAAT\nMTB not\ndetected'),
      '"no" without a known phrase': ('cbnaat', 'CBNAAT\nMTB no detected'),
      'the subject of "not detected" was not read': ('cbnaat', 'CBNAAT\nRxfxmpxcxn Rxsxst: Not detected'),
      'both answers are printed to be ticked': ('cbnaat', 'CBNAAT\nMTB: Detected / Not detected'),
      'two samples with different results': ('afb_smear', 'AFB smear\nSample A | Negative\nSample B | 2+'),
      'two answers in a culture report': ('culture', 'Culture\nNo growth / Positive'),
      'a table header above both answers': ('cbnaat', 'CBNAAT\nMTB | Rif resistance\nDetected | Not detected'),
      'only a grading table': ('afb_smear', 'AFB smear\nNegative | Scanty | 1+ | 2+ | 3+'),
      'culture: only TB ruled out': ('culture', 'Culture\nMTB not isolated'),
    };
    for (final MapEntry(:key, :value) in empty.entries) {
      test(key, () => expect(result(value.$1, value.$2), isIn(['unclear', 'missing'])));
    }

    test('nothing on the report is not "negative"', () {
      for (final t in terms.tests.keys) {
        expect(result(t, 'Government Hospital\nName: K. Selvam'), 'missing', reason: t);
        expect(result(t, ''), 'missing', reason: t);
      }
    });

    test('text the reader was not sure of is not used', () {
      expect(result('cbnaat', 'CBNAAT\nMTB detected', confidence: 0.4), 'unclear');
      expect(result('afb_smear', 'AFB smear 2+', confidence: 0.4), isIn(['unclear', 'missing']));
      expect(result('culture', 'Culture: no growth', confidence: 0.4), 'unclear');
    });

    test('one misread letter anywhere in "not detected" never gives Positive', () {
      const line = 'mtb not detected';
      const letters = 'abcdefghijklmnopqrstuvwxyz015 .';
      final wrong = <String>[];
      for (var i = 0; i < line.length; i++) {
        final variants = {
          line.replaceRange(i, i + 1, ''),
          for (final c in letters.split('')) ...[line.replaceRange(i, i + 1, c), line.replaceRange(i, i, c)],
        };
        for (final v in variants) {
          if (result('cbnaat', 'CBNAAT\n$v') == 'mtb_detected') wrong.add(v);
        }
      }
      expect(wrong, isEmpty);
    });

    test('one misread letter anywhere in "no afb seen" never gives Positive', () {
      const line = 'no afb seen';
      const letters = 'abcdefghijklmnopqrstuvwxyz015 .';
      final wrong = <String>[];
      for (var i = 0; i < line.length; i++) {
        final variants = {
          line.replaceRange(i, i + 1, ''),
          for (final c in letters.split('')) ...[line.replaceRange(i, i + 1, c), line.replaceRange(i, i, c)],
        };
        for (final v in variants) {
          if (result('afb_smear', 'Sputum smear\n$v') == 'mtb_detected') wrong.add(v);
        }
      }
      expect(wrong, isEmpty);
    });
  });

  group('AFB smear', () {
    final cases = {
      'Sputum for AFB: No AFB seen': ('mtb_not_detected', 'missing'),
      'AFB smear\nNo acid fast bacilli were seen in 100 fields': ('mtb_not_detected', 'missing'),
      'ZN stain: AFB not seen': ('mtb_not_detected', 'missing'),
      'AFB: Negative': ('mtb_not_detected', 'missing'),
      'AFB: Nil': ('mtb_not_detected', 'missing'),
      'AFB Positive 2+': ('mtb_detected', '2plus'),
      'AFB smear 3+': ('mtb_detected', '3plus'),
      'AFB smear +++': ('mtb_detected', '3plus'),
      'AFB smear + +': ('mtb_detected', '2plus'),
      'AFB smear +': ('mtb_detected', '1plus'),
      'AFB smear 1 +': ('mtb_detected', '1plus'),
      'AFB smear Scanty 4': ('mtb_detected', 'scanty'),
      'AFB +ve': ('mtb_detected', 'missing'),
      'AFB seen': ('mtb_detected', 'missing'),
      'AFB positive 1t': ('mtb_detected', 'unclear'),
      'AFB positive l+': ('mtb_detected', 'unclear'),
      'AFB positive 4+': ('mtb_detected', 'unclear'),
      'AFB smear\nSample | Grade\n2 | +': ('mtb_detected', '1plus'),
      'AFB smear: Negative\nPus cells seen': ('mtb_not_detected', 'missing'),
      'AFB smear: 1+\n1-9 AFB per 100 fields | Scanty\n10-99 AFB per 100 fields | 1+\n1-10 AFB per field | 2+\n>10 AFB per field | 3+': (
        'mtb_detected',
        '1plus',
      ),
    };
    for (final MapEntry(:key, :value) in cases.entries) {
      test(key.replaceAll('\n', ' / '), () {
        final r = read('afb_smear', key);
        expect((field(r, ReportField.result), field(r, ReportField.grade)), value);
      });
    }
  });

  group('culture', () {
    final cases = {
      'AFB culture: No growth': 'negative',
      'Culture for Mycobacterium tuberculosis\nNo growth seen after 8 weeks': 'negative',
      'MGIT culture: Negative': 'negative',
      'MGIT culture\nMycobacterium tuberculosis complex isolated': 'positive_mtb',
      'Culture\nPositive for MTB': 'positive_mtb',
      'Culture: Positive - NTM': 'positive_ntm',
      'Culture\nGrowth of non-tuberculous mycobacteria': 'positive_ntm',
      'Culture\nNTM isolated. MTB not isolated': 'positive_ntm',
      'LJ culture: Contaminated': 'contaminated',
      'Culture: No growth. No contamination': 'negative',
      'Culture & DST by MGIT\nNo growth': 'negative',
    };
    for (final MapEntry(:key, :value) in cases.entries) {
      test(key.replaceAll('\n', ' / '), () => expect(result('culture', key), value));
    }

    test('positive without the type stays empty, with a note', () {
      final r = read('culture', 'Culture: Positive');
      expect(field(r, ReportField.culture), 'unclear');
      expect(r.notices, {ReportNotice.cultureTypeUnread});
    });
  });

  group('which test', () {
    test('a report about another test fills in nothing', () {
      final r = read('cbnaat', 'TrueNat MTB\nMTB detected\nReport date: 05/12/2026');
      expect(r.notices, {ReportNotice.wrongTest});
      expect(r.fields.values.map((f) => f.status).toSet(), {FieldStatus.missing});
    });

    test('a report with several tests gives each test its own result', () {
      const report = 'AFB smear: Negative\nCBNAAT: MTB detected, Rif resistance not detected\nCulture: No growth';
      expect(result('afb_smear', report), 'mtb_not_detected');
      expect(result('cbnaat', report), 'mtb_detected');
      expect(result('culture', report), 'negative');
      const oneLine = 'AFB smear: Negative  Culture: Positive for MTB';
      expect(result('afb_smear', oneLine), 'mtb_not_detected');
      expect(result('culture', oneLine), 'positive_mtb');
    });

    test('a list of tests to tick does not decide whose result follows', () {
      const form = 'Smear / Culture / CBNAAT / TrueNat\nMTB detected';
      for (final t in terms.tests.keys) {
        expect(result(t, form), 'missing', reason: t);
      }
    });

    test('explanations at the end of a report are not results', () {
      const report = 'CBNAAT\nMTB not detected\nInterpretation:\nMTB detected means the sample contains TB bacteria';
      expect(result('cbnaat', report), 'mtb_not_detected');
    });

    test('without a test name the result is read, with a note', () {
      final r = read('truenat', 'MTB not detected');
      expect(field(r, ReportField.result), 'mtb_not_detected');
      expect(r.notices, {ReportNotice.testNotNamed});
    });
  });

  group('sample and date', () {
    String sample(String line) => field(read('cbnaat', 'CBNAAT\n$line'), ReportField.sample);
    String date(String lines) => field(read('cbnaat', 'CBNAAT\n$lines'), ReportField.date);

    test('sample', () {
      expect(sample('Specimen: Sputum'), 'sputum');
      expect(sample('Specimen: Bronchoalveolar lavage'), 'bal');
      expect(sample('Specimen: Sputum / BAL'), 'unclear');
      expect(sample('MTB not detected'), 'missing');
      final other = read('cbnaat', 'CBNAAT\nSpecimen: Pleural fluid');
      expect(field(other, ReportField.sample), 'unclear');
      expect(other.notices, {ReportNotice.otherSample});
    });

    test('the report date, day first', () {
      expect(date('Report date: 05/12/2026'), '2026-12-05');
      expect(date('Reported on 5.12.26'), '2026-12-05');
      expect(date('Date of report | 05-Dec-2026'), '2026-12-05');
      expect(date('Reported: 2026-12-05'), '2026-12-05');
      expect(date('Date of report\n05/12/2026'), '2026-12-05');
      expect(date('Collected on 01/12/2026\nReported on 05/12/2026'), '2026-12-05');
      expect(date('Collected 01/12/2026 Reported 05/12/2026'), '2026-12-05');
      expect(date('Date: 05/12/2026'), '2026-12-05');
      expect(date('Report date05/12/26'), '2026-12-05');
    });

    test('any doubt about the date leaves it empty', () {
      expect(date('Sample date: 05/12/2026'), 'unclear');
      expect(date('Date: 05/12/2026\nDate: 07/12/2026'), 'unclear');
      expect(date('05/12/2026'), 'unclear');
      expect(date('Report date: 1/12/2026'), 'unclear');
      expect(date('Report date: 12/25/2026'), 'unclear');
      expect(date('Report date: 31/02/2026'), 'unclear');
      expect(date('Report date: 05/12/2027'), 'unclear');
      expect(date('Report date: 05/12/2002'), 'unclear');
      expect(date('Report date: 05/12/202'), isIn(['missing', 'unclear']));
      expect(date('MTB not detected'), 'missing');
    });
  });

  test('slightly slanted pieces still form lines, left to right', () {
    final lines = groupLines(const [
      TextPiece('detected', left: 300, right: 400, top: 108, bottom: 138),
      TextPiece('MTB', left: 0, right: 80, top: 100, bottom: 130),
      TextPiece('CBNAAT', left: 0, right: 100, top: 40, bottom: 70),
      TextPiece('not', left: 200, right: 260, top: 105, bottom: 135),
    ]);
    expect([for (final l in lines) l.map((p) => p.text).join(' ')], ['CBNAAT', 'MTB not detected']);
  });
}
