import 'dart:math' as math;

/// A piece of text found on the photo of a report, with its place in the picture (pixels).
class TextPiece {
  const TextPiece(
    this.text, {
    this.confidence = 1,
    required this.left,
    required this.top,
    required this.right,
    required this.bottom,
  });

  final String text;

  /// How sure the reader is, 0–1.
  final double confidence;
  final double left;
  final double top;
  final double right;
  final double bottom;

  double get height => bottom - top;
  double get middle => (top + bottom) / 2;
}

/// Turns the picture of a report into text. Works on the phone only, without internet.
abstract interface class ReportTextReader {
  /// Name and version, kept with every scan so results can be traced.
  String get id;

  Future<List<TextPiece>> read(String imagePath);

  Future<void> close();
}

/// Pieces standing side by side form one line; lines run from top to bottom.
List<List<TextPiece>> groupLines(Iterable<TextPiece> pieces) {
  final sorted = [
    for (final p in pieces)
      if (p.text.trim().isNotEmpty) p,
  ]..sort((a, b) => a.middle.compareTo(b.middle));
  final lines = <List<TextPiece>>[];
  for (final piece in sorted) {
    List<TextPiece>? best;
    var bestOverlap = 0.5;
    for (final line in lines) {
      final last = line.last;
      final shared = math.min(piece.bottom, last.bottom) - math.max(piece.top, last.top);
      final overlap = shared / math.max(1, math.min(piece.height, last.height));
      if (overlap > bestOverlap) {
        best = line;
        bestOverlap = overlap;
      }
    }
    best == null ? lines.add([piece]) : best.add(piece);
  }
  for (final line in lines) {
    line.sort((a, b) => a.left.compareTo(b.left));
  }
  return lines;
}
