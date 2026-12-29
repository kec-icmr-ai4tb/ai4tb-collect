import 'dart:math' as math;

import 'report_terms.dart';
import 'report_text.dart';

enum FieldStatus {
  /// Read clearly: [FieldReading.value] can be filled in.
  read,

  /// Something was found, but it is doubtful or contradicts itself. Left empty.
  unclear,

  /// Nothing found. Left empty; never taken as "negative".
  missing,
}

class FieldReading {
  const FieldReading(this.status, [this.value]);

  static const missing = FieldReading(FieldStatus.missing);
  static const unclear = FieldReading(FieldStatus.unclear);

  final FieldStatus status;

  /// The lab form's answer code (a date as `yyyy-mm-dd`). Only when [status] is read.
  final String? value;

  @override
  String toString() => value == null ? status.name : 'read: $value';
}

enum ReportNotice {
  /// The report names another test, not this one. Nothing is filled in.
  wrongTest,

  /// No test name could be read.
  testNotNamed,

  /// "MTB detected – trace": the form has no answer for it yet.
  trace,

  /// Rifampicin "indeterminate": the form has no answer for it.
  rifIndeterminate,

  /// The culture is positive, but not which bacteria.
  cultureTypeUnread,

  /// A sample the form does not offer (e.g. pleural fluid).
  otherSample,
}

/// What a scan understood of a report, for one test.
class ReportReading {
  const ReportReading({required this.fields, required this.notices});

  /// The fields that belong to the test, each with what was read.
  final Map<ReportField, FieldReading> fields;
  final Set<ReportNotice> notices;

  FieldReading operator [](ReportField field) => fields[field] ?? FieldReading.missing;
}

/// Understands the text of a lab report by rules (STAGE8_PLAN section 4): the same text always gives
/// the same answer, and anything doubtful is left empty for the user to fill in.
class ReportParser {
  ReportParser(this.terms);

  final ReportTerms terms;

  /// Reads the result of [testCode] from [pieces]. A date outside [minDate]–[today] is not accepted.
  ReportReading parse(
    Iterable<TextPiece> pieces, {
    required String testCode,
    required DateTime today,
    DateTime? minDate,
  }) {
    final kind = terms.tests[testCode];
    if (kind == null) throw ArgumentError.value(testCode, 'testCode', 'not in the terms file');
    final fieldsOfKind = [
      if (kind == ReportTestKind.culture) ReportField.culture else ReportField.result,
      if (kind == ReportTestKind.naat) ReportField.rif,
      if (kind == ReportTestKind.smear) ReportField.grade,
      ReportField.sample,
      ReportField.date,
    ];

    final lines = [for (final line in groupLines(pieces)) _Line.of(line, terms)];
    final sections = _Sections.of(lines);
    final named = sections.tests;
    if (named.isNotEmpty && !named.contains(testCode)) {
      return ReportReading(
        fields: {for (final f in fieldsOfKind) f: FieldReading.missing},
        notices: const {ReportNotice.wrongTest},
      );
    }

    final mine = sections.linesOf(testCode);
    final notices = <ReportNotice>{if (named.isEmpty) ReportNotice.testNotNamed};
    final found = switch (kind) {
      ReportTestKind.naat => _naat(mine, notices),
      ReportTestKind.smear => _smear(mine),
      ReportTestKind.culture => _culture(mine, notices),
    };
    found[ReportField.sample] = _sample(lines, notices);
    found[ReportField.date] = _date(lines, today, minDate);
    return ReportReading(
      fields: {
        for (final f in fieldsOfKind)
          f: switch (found[f]) {
            FieldReading(status: FieldStatus.read, :final value?) when f != ReportField.date => FieldReading(
              FieldStatus.read,
              terms.fields[f]!.values[value]!,
            ),
            final reading => reading ?? FieldReading.missing,
          },
      },
      notices: notices,
    );
  }

  bool _sure(_Mark m) => m.confidence >= terms.minConfidence;

  Map<ReportField, FieldReading> _naat(List<List<_Mark>> lines, Set<ReportNotice> notices) {
    final result = _Votes();
    final rif = _Votes();
    var trace = false;

    Term? subject;
    var answered = false;
    for (final line in lines) {
      if (answered || subject == Term.otherSubject) subject = null;
      final guard = _Guard();
      for (final m in line) {
        guard.pass(m);
        switch (m.term) {
          case Term.mtb || Term.rif || Term.otherSubject:
            subject = m.term;
            answered = false;
            if (!_sure(m) && m.term == Term.rif) rif.doubt();
          case Term.assay:
            subject = null;
          case null when m.isTest:
            subject = null;
          case Term.trace:
            if (subject != Term.rif && subject != Term.otherSubject) trace = true;
          case Term.resistant || Term.sensitive:
            if (subject == Term.rif) {
              _sure(m) ? rif.add(m.term == Term.resistant ? 'detected' : 'notDetected') : rif.doubt();
              answered = true;
            }
          case Term.indeterminate:
            if (subject == Term.rif) {
              rif.doubt();
              notices.add(ReportNotice.rifIndeterminate);
            } else if (subject != Term.otherSubject) {
              result.doubt();
            }
            answered = true;
          case Term.invalid:
            if (subject == Term.rif) {
              rif.doubt();
            } else if (subject != Term.otherSubject) {
              _sure(m) ? result.add('invalid') : result.doubt();
            }
            answered = true;
          case Term.positive || Term.verb || Term.negative:
            if (subject == Term.otherSubject || guard.absorbed) break;
            final positive = m.term != Term.negative;
            final doubtful =
                !_sure(m) ||
                (m.term == Term.verb && guard.verbDoubtful) ||
                (subject == null && (guard.unknownBefore || m.mended));
            if (subject == Term.rif) {
              doubtful ? rif.doubt() : rif.add(positive ? 'detected' : 'notDetected');
            } else if (doubtful) {
              _sure(m) && subject == null && m.term != Term.verb ? result.maybe() : result.doubt();
            } else {
              result.add(positive ? 'positive' : 'negative');
            }
            answered = true;
          case Term.doubtfulWord:
            subject == Term.rif ? rif.doubt() : result.doubt();
            answered = true;
          default:
            break;
        }
        guard.after(m);
      }
    }
    if (trace) {
      result.doubt();
      notices.add(ReportNotice.trace);
    }
    return {ReportField.result: result.reading, ReportField.rif: rif.reading};
  }

  Map<ReportField, FieldReading> _smear(List<List<_Mark>> lines) {
    final result = _Votes();
    final grade = _Votes();
    for (final line in lines) {
      if (line.any((m) => m.isRange) && line.any((m) => m.grade != null || m.term == Term.scanty)) continue;
      final guard = _Guard();
      var other = false;
      for (final (i, m) in line.indexed) {
        guard.pass(m);
        if (m.isTest || m.term == Term.resultLabel) other = false;
        if (m.term == Term.otherSubject) other = true;
        if (other) {
          guard.after(m);
          continue;
        }
        if (m.grade case final g?) {
          if (g.isEmpty || !_sure(m)) {
            grade.doubt();
          } else {
            grade.add(g);
          }
        }
        switch (m.term) {
          case Term.scanty:
            if (line.skip(i + 1).where((n) => !n.isNumber).firstOrNull?.term == Term.otherSubject) break;
            _sure(m) ? grade.add('scanty') : grade.doubt();
          case Term.positive || Term.verb || Term.negative:
            if (guard.absorbed) break;
            if (!_sure(m) || (m.term == Term.verb && guard.verbDoubtful)) {
              result.doubt();
            } else if (guard.unknownBefore) {
              result.maybe();
            } else {
              result.add(m.term == Term.negative ? 'negative' : 'positive');
            }
          case Term.indeterminate || Term.doubtfulWord:
            result.doubt();
          default:
            break;
        }
        guard.after(m);
      }
    }
    final graded = grade.reading;
    if (graded.status == FieldStatus.read) result.add('positive');
    if (graded.status == FieldStatus.unclear && result.reading.value == 'negative') result.doubt();
    final read = result.reading;
    return {
      ReportField.result: read,
      ReportField.grade: read.status == FieldStatus.unclear && graded.status == FieldStatus.read
          ? FieldReading.unclear
          : graded,
    };
  }

  Map<ReportField, FieldReading> _culture(List<List<_Mark>> lines, Set<ReportNotice> notices) {
    final result = _Votes();
    final types = <Term>{};
    final excluded = <Term>{};
    for (final line in lines) {
      final guard = _Guard();
      Term? subject;
      var awaitsType = false;
      var other = false;
      for (final m in line) {
        guard.pass(m);
        if (m.isTest || m.term == Term.resultLabel) other = false;
        if (m.term == Term.otherSubject) other = true;
        if (other) {
          guard.after(m);
          continue;
        }
        switch (m.term) {
          case Term.mtb || Term.ntm:
            subject = m.term;
            if (awaitsType) {
              _sure(m) ? types.add(m.term!) : result.doubt();
              awaitsType = false;
            }
          case Term.contaminated:
            _sure(m) ? result.add('contaminated') : result.doubt();
          case Term.positive || Term.verb || Term.negative:
            if (guard.absorbed) break;
            if (!_sure(m) || (m.term == Term.verb && guard.verbDoubtful)) {
              result.doubt();
            } else if (guard.unknownBefore) {
              result.maybe();
            } else if (m.term == Term.negative) {
              subject == null ? result.add('negative') : excluded.add(subject);
              awaitsType = false;
            } else {
              result.add('positive');
              if (subject != null) types.add(subject);
              awaitsType = subject == null;
            }
            subject = null;
          case Term.indeterminate || Term.doubtfulWord:
            result.doubt();
          default:
            break;
        }
        guard.after(m);
      }
    }
    var read = result.reading;
    if (read.value == 'positive') {
      if (types.length == 1 && !excluded.contains(types.single)) {
        read = FieldReading(FieldStatus.read, types.single == Term.mtb ? 'positiveMtb' : 'positiveNtm');
      } else {
        read = FieldReading.unclear;
        notices.add(ReportNotice.cultureTypeUnread);
      }
    } else if (read.status == FieldStatus.missing && excluded.isNotEmpty) {
      read = FieldReading.unclear;
    }
    return {ReportField.culture: read};
  }

  FieldReading _sample(List<_Line> lines, Set<ReportNotice> notices) {
    final sample = _Votes();
    for (final line in lines) {
      for (final m in line.marks) {
        switch (m.term) {
          case Term.sputum || Term.bal:
            if (_sure(m)) sample.add(m.term!.name);
          case Term.otherSample:
            sample.doubt();
            notices.add(ReportNotice.otherSample);
          default:
            break;
        }
      }
    }
    return sample.reading;
  }

  FieldReading _date(List<_Line> lines, DateTime today, DateTime? minDate) {
    final onReport = _Votes();
    final plain = _Votes();
    var dates = 0;
    Term? above;
    for (final line in lines) {
      final labels = [
        for (final m in line.marks)
          if (m.term == Term.reportDate || m.term == Term.otherDate || m.term == Term.date) m,
      ];
      final here = _datesIn(line.text);
      dates += here.length;
      var from = 0;
      for (final d in here) {
        final before = labels.where((m) => m.start >= from && m.start < d.start).toList();
        // "Date of report: …" and "Report date: …" are phrases of their own; a plain "date" next to
        // another label ("Collected on, date: …") says less than that label.
        final label =
            before.where((m) => m.term != Term.date).lastOrNull?.term ??
            before.lastOrNull?.term ??
            (from == 0 ? above : null);
        final votes = switch (label) {
          Term.reportDate => onReport,
          Term.date => plain,
          _ => null,
        };
        final day = d.day;
        final fits = day != null && !day.isAfter(today) && (minDate == null || !day.isBefore(minDate));
        fits && line.confidenceAt(d.start, d.end) >= terms.minConfidence ? votes?.add(_code(day)) : votes?.doubt();
        from = d.end;
      }
      above = here.isEmpty ? labels.where((m) => m.term != Term.date).lastOrNull?.term ?? labels.lastOrNull?.term : null;
    }
    final reading = onReport.reading;
    if (reading.status != FieldStatus.missing) return reading;
    if (dates == 1 && plain.reading.status != FieldStatus.missing) return plain.reading;
    return dates == 0 ? FieldReading.missing : FieldReading.unclear;
  }
}

String _code(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// Collects what the report says about one field. Two different answers, or any doubt, make it unclear.
class _Votes {
  final _values = <String>{};
  bool _doubt = false;
  bool _maybe = false;

  void add(String value) => _values.add(value);

  void doubt() => _doubt = true;

  /// Something that may belong to another field: only counts when nothing clear was found.
  void maybe() => _maybe = true;

  FieldReading get reading {
    if (_doubt || _values.length > 1) return FieldReading.unclear;
    if (_values.length == 1) return FieldReading(FieldStatus.read, _values.single);
    return _maybe ? FieldReading.unclear : FieldReading.missing;
  }
}

/// Watches the words before a finding on the same line. An unread word before "detected" may have
/// been "not", and one before "AFB seen" may have been "no", so such a finding is not trusted.
class _Guard {
  bool _unknown = false;
  bool _maybeNot = false;
  bool _noPhrase = false;
  bool _afterNoPhrase = false;
  bool _justNot = false;

  /// Something unread stands between the last known word and this one.
  bool get unknownBefore => _unknown;

  /// Something that may have been "not" or "no" stands anywhere before this word, back to the last
  /// finding, label or colon.
  bool get verbDoubtful => _maybeNot;

  /// "No AFB were seen": "seen" belongs to the "no" already counted.
  bool get absorbed => _afterNoPhrase;

  void pass(_Mark m) {
    // "no: detected" and "no:1 detected" may be a misread "not detected".
    if (m.afterColon && !(_justNot && (m.isFinding || m.isNumber))) _maybeNot = false;
    _justNot = m.maybeNot || (_justNot && m.isNumber);
    _afterNoPhrase = _noPhrase && m.term == Term.verb;
    if (m.maybeNot || m.continuesNot) _maybeNot = true;
    if (m.isUnknown) _unknown = true;
  }

  void after(_Mark m) {
    if (m.isUnknown || m.isNumber || m.isSkipped || m.term == Term.negator) return;
    _unknown = false;
    _noPhrase = m.openNo;
    if (m.term == Term.resultLabel || m.isFinding) _maybeNot = false;
  }
}

/// One word or phrase of a line, with its meaning.
class _Mark {
  const _Mark({
    required this.start,
    required this.confidence,
    this.term,
    this.test,
    this.grade,
    this.isUnknown = false,
    this.isNumber = false,
    this.isRange = false,
    this.isSkipped = false,
    this.openNo = false,
    this.continuesNot = false,
    this.maybeNot = false,
    this.afterColon = false,
    this.mended = false,
  });

  final int start;
  final double confidence;
  final Term? term;

  /// A test's name (empty for a test the app does not collect).
  final String? test;

  /// A smear grade: '1', '2', '3', or empty when it could not be read surely.
  final String? grade;
  final bool isUnknown;
  final bool isNumber;

  /// "10-99": part of a grading table.
  final bool isRange;
  final bool isSkipped;

  /// A "no …" phrase ("no AFB"): a verb after it says nothing new.
  final bool openNo;

  /// The line before ended in "not".
  final bool continuesNot;

  /// "Not", "no", or anything unread that may have been one of them.
  final bool maybeNot;

  /// A colon stands before it: what comes before belongs to something else.
  final bool afterColon;

  /// Badly spelled, and taken for the nearest known word.
  final bool mended;

  bool get isTest => test != null;

  bool get isFinding =>
      grade != null ||
      const {
        Term.positive,
        Term.verb,
        Term.negative,
        Term.invalid,
        Term.indeterminate,
        Term.contaminated,
        Term.scanty,
        Term.doubtfulWord,
      }.contains(term);

  _Mark afterNot() => _Mark(
    start: start,
    confidence: confidence,
    term: term,
    test: test,
    grade: grade,
    isUnknown: isUnknown,
    isNumber: isNumber,
    isRange: isRange,
    isSkipped: isSkipped,
    openNo: openNo,
    maybeNot: maybeNot,
    afterColon: afterColon,
    mended: mended,
    continuesNot: true,
  );
}

class _Token {
  const _Token(this.text, this.start, this.end, {this.grade, this.fixed, this.mended = false});

  final String text;
  final int start;
  final int end;
  final String? grade;

  /// A sign with one meaning: "+ve", "-ve".
  final Term? fixed;
  final bool mended;
}

final _tokenPattern = RegExp(
  r'(?<pos>\++\s?ve\b)|(?<neg>-\s?ve\b)|'
  r'(?<range>[<>]\s?\d+|\d{1,2}\s?-\s?\d{1,2}(?![\d\-./]))|'
  r'(?<num>(?<![\d./\-])\d+\s?\++(?!\s?ve\b))|'
  r'(?<glued>[a-z|!][a-z0-9|!]*\++(?!\s?ve\b))|'
  r'(?<plus>\+(?:\s?\+)*\s?(?:\d(?![\d./\-]))?)|'
  r'(?<word>[a-z0-9]+)',
);

/// One line of the report: its text, and what its words mean.
class _Line {
  _Line._(this.text, this._confidence, this.marks);

  factory _Line.of(List<TextPiece> pieces, ReportTerms terms) {
    final buffer = StringBuffer();
    final confidence = <double>[];
    for (final p in pieces) {
      final text = '${buffer.isEmpty ? '' : '  '}${_plain(p.text)}';
      buffer.write(text);
      confidence.addAll(List.filled(text.length, p.confidence));
    }
    final text = buffer.toString();
    final line = _Line._(text, confidence, []);
    line.marks.addAll(line._read(terms));
    return line;
  }

  final String text;
  final List<double> _confidence;
  final List<_Mark> marks;

  double confidenceAt(int start, int end) =>
      start >= end ? 0 : _confidence.sublist(start, math.min(end, _confidence.length)).reduce(math.min);

  static String _plain(String s) => s
      .trim()
      .toLowerCase()
      .replaceAll('\uFF0B', '+')
      .replaceAll(RegExp('[\u2010-\u2015\u2212]'), '-')
      .replaceAll('\uFF1A', ':')
      .replaceAll(RegExp(r'\s+'), ' ')
      // "Report date22/12/26"
      .replaceAllMapped(RegExp(r'[a-z]{2,}(?=\d{1,2}\s?[./\-]\s?\d{1,2}\s?[./\-])'), (m) => '${m[0]} ');

  List<_Token> _tokens(ReportTerms terms) {
    final tokens = <_Token>[];
    for (final m in _tokenPattern.allMatches(text)) {
      final s = m[0]!;
      if (m.namedGroup('pos') != null || m.namedGroup('neg') != null) {
        tokens.add(_Token(s, m.start, m.end, fixed: m.namedGroup('pos') != null ? Term.positive : Term.negative));
      } else if (m.namedGroup('range') != null) {
        tokens.add(_Token(s, m.start, m.end));
      } else if (m.namedGroup('num') != null) {
        final n = RegExp(r'\d+').firstMatch(s)![0]!;
        final sure = const {'1', '2', '3'}.contains(n) && s.indexOf('+') == s.lastIndexOf('+');
        tokens.add(_Token(s, m.start, m.end, grade: sure ? n : ''));
      } else if (m.namedGroup('glued') != null) {
        tokens.add(_Token(s, m.start, m.end, grade: ''));
      } else if (m.namedGroup('plus') != null) {
        final pluses = '+'.allMatches(s).length;
        final digit = RegExp(r'\d').firstMatch(s)?[0];
        final grade = digit == null ? '$pluses' : (pluses == 1 ? digit : '');
        tokens.add(_Token(s, m.start, m.end, grade: const {'1', '2', '3'}.contains(grade) ? grade : ''));
      } else {
        tokens.addAll(_words(s, m.start, terms));
      }
    }
    return _mend(tokens, terms);
  }

  /// Handwriting read almost right: "detetecl", or in pieces, "dete tod". Words that are known, or one
  /// letter off, stay as they are.
  List<_Token> _mend(List<_Token> tokens, ReportTerms terms) {
    bool unread(_Token t) =>
        t.fixed == null &&
        t.grade == null &&
        RegExp(r'^[a-z][a-z0-9]*$').hasMatch(t.text) &&
        !terms.vocabulary.any((w) => _alike(t.text, w));
    final mended = <_Token>[];
    var i = 0;
    while (i < tokens.length) {
      var taken = 1;
      _Token? found;
      for (var n = 1; found == null && n <= 3 && i + n <= tokens.length && unread(tokens[i + n - 1]); n++) {
        if (n > 1 && text.substring(tokens[i + n - 2].end, tokens[i + n - 1].start).trim().isNotEmpty) break;
        final word = _nearest(tokens.sublist(i, i + n).map((t) => t.text).join(), terms);
        if (word == null) continue;
        found = _Token(word, tokens[i].start, tokens[i + n - 1].end, mended: true);
        taken = n;
      }
      mended.add(found ?? tokens[i]);
      i += taken;
    }
    return mended;
  }

  /// The one known word [read] can stand for: two letters off with the same first two letters, or three
  /// off in a longer word with the same first four. So "ndetected" is never taken for "detected".
  static String? _nearest(String read, ReportTerms terms) {
    if (read.length < 5) return null;
    String? best;
    var bestDistance = 4;
    for (final word in terms.mendable) {
      final distance = _distance(read, word);
      final near =
          (distance <= 2 && read.startsWith(word.substring(0, 2))) ||
          (distance == 3 && word.length >= 8 && read.startsWith(word.substring(0, 4)));
      if (near && distance < bestDistance) {
        best = word;
        bestDistance = distance;
      }
    }
    if (best == null || terms.vocabulary.any((w) => w != best && _distance(read, w) <= bestDistance)) return null;
    return best;
  }

  /// A word as it stands, repaired ("n0t") or taken apart ("notdetected").
  static List<_Token> _words(String s, int start, ReportTerms terms) {
    final whole = _Token(s, start, start + s.length);
    if (RegExp(r'^\d+$').hasMatch(s) || terms.vocabulary.contains(s)) return [whole];
    final letters = s.replaceAll('0', 'o').replaceAll('1', 'l').replaceAll('5', 's');
    if (letters != s && terms.vocabulary.contains(letters)) return [_Token(letters, start, start + s.length)];
    if (letters.length < 6) return [whole];
    final parts = _split(letters, terms.vocabulary);
    if (parts == null) return [whole];
    var at = start;
    return [for (final part in parts) _Token(part, at, at += part.length)];
  }

  /// [word] as the fewest known words of two letters or more, or null.
  static List<String>? _split(String word, Set<String> vocabulary) {
    final best = List<List<String>?>.filled(word.length + 1, null)..[0] = const [];
    for (var end = 2; end <= word.length; end++) {
      for (var from = 0; from <= end - 2; from++) {
        final before = best[from];
        if (before == null || (best[end] != null && best[end]!.length <= before.length + 1)) continue;
        final part = word.substring(from, end);
        if (vocabulary.contains(part)) best[end] = [...before, part];
      }
    }
    return best[word.length];
  }

  List<_Mark> _read(ReportTerms terms) {
    final tokens = _tokens(terms);
    final marks = <_Mark>[];
    var i = 0;
    while (i < tokens.length) {
      final t = tokens[i];
      final colon = i > 0 && text.substring(tokens[i - 1].end, t.start).contains(':');
      if (t.fixed != null || t.grade != null) {
        marks.add(_Mark(start: t.start, confidence: confidenceAt(t.start, t.end), term: t.fixed, grade: t.grade, afterColon: colon));
        i++;
        continue;
      }
      final phrase = _phraseAt(tokens, i, terms);
      if (phrase != null) {
        final last = tokens[i + phrase.words.length - 1];
        marks.add(
          _Mark(
            start: t.start,
            confidence: confidenceAt(t.start, last.end),
            term: phrase.term,
            test: phrase.test,
            mended: tokens.sublist(i, i + phrase.words.length).any((t) => t.mended),
            // "dt" is short for date, but "mtb dt detected" may be a misread "not".
            maybeNot:
                phrase.term == Term.negator ||
                phrase.term == Term.legend ||
                phrase.term == Term.ignoreLine ||
                (phrase.term == Term.date && t.text.length < 3),
            afterColon: colon,
            openNo: phrase.term == Term.negative && phrase.words.first == 'no',
          ),
        );
        i += phrase.words.length;
        continue;
      }
      final word = t.text;
      final number = RegExp(r'^\d+$').hasMatch(word);
      final range = !number && RegExp(r'\d').hasMatch(word) && RegExp(r'[-<>]').hasMatch(word);
      final skipped = terms.skip.any((s) => _alike(word, s));
      final finding = !number && !range && !skipped && _hidesFinding(word);
      marks.add(
        _Mark(
          start: t.start,
          confidence: confidenceAt(t.start, t.end),
          term: finding ? Term.doubtfulWord : null,
          // "1t" or "l" + "+": probably a grade, but not surely.
          grade: RegExp(r'^[123][tf]$').hasMatch(word) ? '' : null,
          isNumber: number || range,
          isRange: range,
          isSkipped: skipped,
          isUnknown: !number && !range && !skipped && !finding && word.length > 1,
          maybeNot: number ? int.tryParse(word) == 0 : !range && !finding && !terms.linking.contains(word),
          afterColon: colon,
        ),
      );
      i++;
    }
    return marks;
  }

  /// The longest phrase starting at [at]; read exactly rather than nearly when both fit.
  static Phrase? _phraseAt(List<_Token> tokens, int at, ReportTerms terms) {
    Phrase? near;
    for (final p in terms.phrases) {
      if (near != null && p.words.length < near.words.length) return near;
      if (at + p.words.length > tokens.length) continue;
      var exact = true;
      var fits = true;
      for (var k = 0; fits && k < p.words.length; k++) {
        final t = tokens[at + k];
        if (t.text != p.words[k]) exact = false;
        fits = t.fixed == null && t.grade == null && _alike(t.text, p.words[k]);
      }
      if (fits && exact) return p;
      if (fits) near ??= p;
    }
    return near;
  }

  /// "undetectable", "ndetected": contains a finding, but with something unread in front.
  static bool _hidesFinding(String word) =>
      word.length > 6 && (word.contains('detect') || word.contains('positiv') || word.contains('negativ'));
}

/// Equal, or one letter misread in a longer word. The first letter must be right, so that
/// "undetected" or "ndetected" never counts as "detected".
bool _alike(String read, String word) {
  if (read == word) return true;
  if (word.length < 5 || read.isEmpty || read[0] != word[0] || (read.length - word.length).abs() > 1) return false;
  var i = 0;
  while (i < read.length && i < word.length && read[i] == word[i]) {
    i++;
  }
  final a = read.substring(i);
  final b = word.substring(i);
  if (a.isEmpty || b.isEmpty) return true;
  if (a.length == b.length) return a.substring(1) == b.substring(1);
  return a.length > b.length ? a.substring(1) == b : a == b.substring(1);
}

/// How many letters must be added, left out or changed to turn [a] into [b].
int _distance(String a, String b) {
  var row = List.generate(b.length + 1, (j) => j);
  for (var i = 1; i <= a.length; i++) {
    final next = [i];
    for (var j = 1; j <= b.length; j++) {
      next.add(math.min(math.min(next[j - 1], row[j]) + 1, row[j - 1] + (a[i - 1] == b[j - 1] ? 0 : 1)));
    }
    row = next;
  }
  return row.last;
}

/// The marks of each line that belong to each test, and which tests the report names.
class _Sections {
  _Sections._(this.tests, this._lines);

  factory _Sections.of(List<_Line> lines) {
    final tests = <String>{};
    final sorted = <({String? test, bool mixed, List<_Mark> marks})>[];
    String? current;
    var mixed = false;
    var endsInNot = false;
    for (final line in lines) {
      final marks = line.marks;
      if (marks.any((m) => m.term == Term.legend)) {
        final at = marks.indexWhere((m) => m.term == Term.legend);
        if (at == 0) break;
      }
      if (marks.any((m) => m.term == Term.ignoreLine)) continue;
      final here = {for (final m in marks) if (m.isTest) m.test!};
      tests.addAll(here.where((t) => t.isNotEmpty));
      final hasFinding = marks.any((m) => m.isFinding);
      if (here.length > 1 && !hasFinding) {
        // A list of tests ("Smear / Culture / CBNAAT"): the next lines belong to none of them for sure.
        current = null;
        mixed = true;
        continue;
      }
      var part = <_Mark>[];
      void close() {
        if (part.isNotEmpty) sorted.add((test: current, mixed: mixed, marks: part));
        part = [];
      }

      for (final (i, m) in marks.indexed) {
        if (m.isTest && m.test != current) {
          // Marks before the first test name on a line stay with the section above.
          close();
          current = m.test;
          mixed = false;
        }
        part.add(i == 0 && endsInNot ? m.afterNot() : m);
      }
      close();
      endsInNot = marks.lastOrNull?.maybeNot ?? false;
    }
    return _Sections._(tests, sorted);
  }

  final Set<String> tests;
  final List<({String? test, bool mixed, List<_Mark> marks})> _lines;

  /// Lines under the test's name, and unnamed lines when the report is about this test only.
  List<List<_Mark>> linesOf(String test) => [
    for (final l in _lines)
      if (l.test == test || (l.test == null && !l.mixed && tests.every((t) => t == test))) l.marks,
  ];
}

typedef _FoundDate = ({int start, int end, DateTime? day});

const _months = ['jan', 'feb', 'mar', 'apr', 'may', 'jun', 'jul', 'aug', 'sep', 'oct', 'nov', 'dec'];

final _isoDate = RegExp(r'(?<!\d)(20\d\d)\s?[./\-]\s?(\d{1,2})\s?[./\-]\s?(\d{1,2})(?!\d)');
final _numberDate = RegExp(r'(?<!\d)(\d{1,2})\s?[./\-]\s?(\d{1,2})\s?[./\-]\s?(\d{4}|\d{2})(?!\d)');
final _wordDate = RegExp(
  '(?<!\\d)(\\d{1,2})(?:st|nd|rd|th)?[\\s./,\\-]*(${_months.join('|')})[a-z]*[\\s./,\'\\-]*(\\d{4}|\\d{2})(?!\\d)',
);

/// The dates written in [text], day first (05/12/2026 = 5 December). `day` is null for an impossible date,
/// and for a lone "1": in handwriting "11/12" is easily read as "1/12".
List<_FoundDate> _datesIn(String text) {
  final found = <_FoundDate>[];
  void add(Match m, String y, int month, String d, {bool sure = true}) {
    if (found.any((f) => m.start < f.end && f.start < m.end)) return;
    final year = int.parse(y.length == 2 ? '20$y' : y);
    final date = DateTime(year, month, int.parse(d));
    final real = date.year == year && date.month == month && date.day == int.parse(d);
    found.add((start: m.start, end: m.end, day: real && sure ? date : null));
  }

  for (final m in _isoDate.allMatches(text)) {
    add(m, m[1]!, int.parse(m[2]!), m[3]!);
  }
  for (final m in _numberDate.allMatches(text)) {
    add(m, m[3]!, int.parse(m[2]!), m[1]!, sure: m[1] != '1' && m[2] != '1');
  }
  for (final m in _wordDate.allMatches(text)) {
    add(m, m[3]!, _months.indexOf(m[2]!) + 1, m[1]!, sure: m[1] != '1');
  }
  return found..sort((a, b) => a.start.compareTo(b.start));
}
