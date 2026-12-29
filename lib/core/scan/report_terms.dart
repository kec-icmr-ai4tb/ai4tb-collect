import 'dart:convert';

enum ReportTestKind { naat, smear, culture }

/// The fields a scan can fill in. The names match `fields` in the terms file.
enum ReportField { result, culture, rif, grade, sample, date }

/// What a word or phrase on a report means. The names match `words` in the terms file.
enum Term {
  mtb,
  ntm,
  rif,

  /// The name of a test kit such as "MTB/RIF": says nothing about either result.
  assay,
  positive,

  /// "Detected", "seen", "growth"…: positive, unless something before it says otherwise.
  verb,
  negative,
  invalid,
  indeterminate,
  resistant,
  sensitive,
  trace,
  contaminated,
  notContaminated,
  scanty,
  negator,

  /// Something else on the report with its own result (HIV, pus cells, a control).
  otherSubject,
  resultLabel,

  /// A line about the patient's past or the request, not about this result.
  ignoreLine,

  /// From here on the report explains results in general.
  legend,
  sputum,
  bal,
  otherSample,
  reportDate,
  otherDate,
  date,

  /// Hides a finding that could not be read ("ndetected"). Made by the parser, not in the terms file.
  doubtfulWord,
}

/// Where a filled-in field goes: the lab form's question, and its answer for each meaning.
class FieldTarget {
  const FieldTarget(this.question, this.values);

  final String question;
  final Map<String, String> values;
}

/// A phrase and what it means: a [term], or a test's name ([test]; empty for a test the app does not collect).
class Phrase {
  const Phrase(this.words, {this.term, this.test});

  final List<String> words;
  final Term? term;
  final String? test;
}

/// The scanner's word list (`assets/forms/lab_report_terms_v1.json`).
class ReportTerms {
  ReportTerms._({
    required this.id,
    required this.version,
    required this.minConfidence,
    required this.tests,
    required this.phrases,
    required this.skip,
    required this.linking,
    required this.patientIdLabels,
    required this.fields,
  }) : vocabulary = {...skip, ...linking, for (final p in phrases) ...p.words},
       mendable = {
         for (final p in phrases)
           if (p.words.length == 1 && p.words.single.length >= 6 && _mendableTerms.contains(p.term)) p.words.single,
       };

  static const _mendableTerms = {Term.positive, Term.verb, Term.negative, Term.contaminated, Term.sputum};

  factory ReportTerms.parse(String source) {
    final json = jsonDecode(source) as Map<String, Object?>;
    List<String> strings(Object? list) => (list! as List).cast<String>();
    List<String> split(String phrase) => phrase.split(' ');

    final tests = <String, ReportTestKind>{};
    final phrases = <Phrase>[];
    for (final MapEntry(:key, :value) in (json['tests']! as Map<String, Object?>).entries) {
      final test = value! as Map<String, Object?>;
      tests[key] = ReportTestKind.values.byName(test['kind']! as String);
      phrases.addAll([for (final w in strings(test['words'])) Phrase(split(w), test: key)]);
    }
    phrases.addAll([for (final w in strings(json['otherTests'])) Phrase(split(w), test: '')]);
    for (final MapEntry(:key, :value) in (json['words']! as Map<String, Object?>).entries) {
      final term = Term.values.byName(key);
      phrases.addAll([for (final w in strings(value)) Phrase(split(w), term: term)]);
    }
    phrases.sort((a, b) => b.words.length.compareTo(a.words.length));

    return ReportTerms._(
      id: json['termsId']! as String,
      version: json['version']! as String,
      minConfidence: (json['minConfidence']! as num).toDouble(),
      tests: tests,
      phrases: phrases,
      skip: strings(json['skip']).toSet(),
      linking: strings(json['linking']).toSet(),
      patientIdLabels: strings(json['patientIdLabels'])..sort((a, b) => b.length.compareTo(a.length)),
      fields: {
        for (final MapEntry(:key, :value) in (json['fields']! as Map<String, Object?>).entries)
          ReportField.values.byName(key): FieldTarget(
            (value! as Map<String, Object?>)['question']! as String,
            ((value as Map<String, Object?>)['values']! as Map<String, Object?>).cast<String, String>(),
          ),
      },
    );
  }

  final String id;
  final String version;

  /// Words the reader was less sure of than this (0–1) are not trusted.
  final double minConfidence;
  final Map<String, ReportTestKind> tests;

  /// Longest first.
  final List<Phrase> phrases;

  /// Words without a meaning of their own that may stand between the others.
  final Set<String> skip;

  /// The only other words that may stand before "detected" or "seen" ("MTB was detected").
  final Set<String> linking;

  /// Words that stand before the hospital's own patient ID ("UHID"). Longest first.
  final List<String> patientIdLabels;
  final Map<ReportField, FieldTarget> fields;

  /// Every single word known, to take apart words the reader ran together.
  final Set<String> vocabulary;

  /// The words handwriting is mended to ("detetecl" is "detected"): results and samples only.
  final Set<String> mendable;
}
