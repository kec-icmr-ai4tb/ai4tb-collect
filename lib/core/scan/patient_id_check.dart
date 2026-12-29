import 'report_terms.dart';
import 'report_text.dart';

enum PatientIdMatch {
  same,

  /// The report carries a hospital ID, and it is not this participant's.
  different,
  notFound,
}

/// Unlabelled numbers shorter than this are not taken for a hospital ID (they could be anything).
const _shortestUnlabelled = 5;

/// An ID can be read as several words ("OPD / 77 - A").
const _mostWords = 5;

/// Looks for [hospitalId] on the report. Letters and digits a reader mixes up (O and 0, I and 1) count
/// as equal. A doubtful reading is never called different. The ID that was read is not returned, so it
/// cannot be saved.
PatientIdMatch checkPatientId(Iterable<TextPiece> pieces, String hospitalId, ReportTerms terms) {
  final wanted = _fold(hospitalId);
  if (wanted.isEmpty) return PatientIdMatch.notFound;
  final label = RegExp(
    '(?<![a-z0-9])(?:${terms.patientIdLabels.map((l) => l.split(' ').map(RegExp.escape).join(r'[\s.]*')).join('|')})(?![a-z])',
    caseSensitive: false,
  );

  var different = false;
  for (final line in groupLines(pieces)) {
    final words = [
      for (final piece in line)
        for (final m in RegExp(r'\S+').allMatches(piece.text)) (text: m[0]!, confidence: piece.confidence),
    ];
    for (var i = 0; i < words.length; i++) {
      if (wanted.length >= _shortestUnlabelled && _startsWithId([for (final w in words.skip(i)) w.text], wanted)) {
        return PatientIdMatch.same;
      }
    }

    final text = words.map((w) => w.text).join(' ');
    for (final m in label.allMatches(text)) {
      final value = text.substring(m.end).split(' ').where((w) => _fold(w).isNotEmpty).toList();
      if (_startsWithId(value, wanted)) return PatientIdMatch.same;
      final read = value.firstOrNull;
      if (read == null || !read.contains(RegExp(r'\d')) || _fold(read).length < 3) continue;
      final sure = words.where((w) => w.text.contains(read)).every((w) => w.confidence >= terms.minConfidence);
      if (sure) different = true;
    }
  }
  return different ? PatientIdMatch.different : PatientIdMatch.notFound;
}

bool _startsWithId(List<String> words, String wanted) {
  var joined = '';
  for (final word in words.take(_mostWords)) {
    joined += _fold(word);
    if (joined == wanted) return true;
    if (joined.length > wanted.length) return false;
  }
  return false;
}

const _alike = {'O': '0', 'Q': '0', 'I': '1', 'L': '1', 'S': '5', 'B': '8', 'Z': '2'};

String _fold(String text) => text
    .toUpperCase()
    .replaceAll(RegExp('[^A-Z0-9]'), '')
    .split('')
    .map((c) => _alike[c] ?? c)
    .join();
