/// CSV as Excel and most tools expect it: UTF-8 with a byte-order mark (so Tamil text
/// opens correctly in Excel), comma-separated, CRLF line ends, quotes only where needed.
String csvDocument(List<String> header, Iterable<List<String?>> rows) {
  final out = StringBuffer('﻿')..write(csvLine(header));
  for (final row in rows) {
    out.write(csvLine(row));
  }
  return out.toString();
}

String csvLine(List<String?> cells) => '${cells.map(_cell).join(',')}\r\n';

String _cell(String? value) {
  final v = value ?? '';
  if (!v.contains(RegExp('[",\r\n]')) && v.trim() == v) return v;
  return '"${v.replaceAll('"', '""')}"';
}

/// Reads a document written by [csvDocument] (used by the PC check tool and tests).
List<List<String>> parseCsv(String text) {
  final source = text.startsWith('﻿') ? text.substring(1) : text;
  final rows = <List<String>>[];
  var row = <String>[];
  final cell = StringBuffer();
  var quoted = false;
  for (var i = 0; i < source.length; i++) {
    final c = source[i];
    if (quoted) {
      if (c == '"') {
        if (i + 1 < source.length && source[i + 1] == '"') {
          cell.write('"');
          i++;
        } else {
          quoted = false;
        }
      } else {
        cell.write(c);
      }
    } else if (c == '"') {
      quoted = true;
    } else if (c == ',') {
      row.add(cell.toString());
      cell.clear();
    } else if (c == '\n' || c == '\r') {
      if (c == '\r' && i + 1 < source.length && source[i + 1] == '\n') i++;
      row.add(cell.toString());
      cell.clear();
      rows.add(row);
      row = <String>[];
    } else {
      cell.write(c);
    }
  }
  if (cell.isNotEmpty || row.isNotEmpty) {
    row.add(cell.toString());
    rows.add(row);
  }
  return rows;
}
