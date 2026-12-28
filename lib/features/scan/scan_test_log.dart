import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../core/scan/report_parser.dart';
import '../../core/scan/report_terms.dart';

enum ScanOutcome { correct, empty, wrong }

/// The answer for "the report does not say": nothing there to read.
const _notOnReport = {'not_written', 'positive_type_not_written'};

/// How each field of a test scan compares with what the user confirmed. Fields that are not on the
/// report are left out.
Map<ReportField, ScanOutcome> compareScan(ReportReading reading, Map<String, String> confirmed, ReportTerms terms) => {
  for (final MapEntry(key: field, value: read) in reading.fields.entries)
    if (confirmed[terms.fields[field]!.question] case final answer)
      if (read.value != null)
        field: read.value == answer ? ScanOutcome.correct : ScanOutcome.wrong
      else if (answer != null && !_notOnReport.contains(answer))
        field: ScanOutcome.empty,
};

/// Results of the hidden scan test: only right / empty / wrong per field. No answers, no text, no
/// photo and no participant. Not part of the database, exports or uploads.
class ScanTestLog {
  ScanTestLog(this._file);

  final File _file;

  Future<List<Map<String, Object?>>> entries() async => await _file.exists()
      ? ((jsonDecode(await _file.readAsString()) as List).cast<Map<String, Object?>>())
      : const [];

  Future<void> add({
    required String testCode,
    required bool handwritten,
    required String reader,
    required String terms,
    required Map<ReportField, ScanOutcome> outcomes,
  }) async => _file.writeAsString(
    jsonEncode([
      ...await entries(),
      {
        'test': testCode,
        'handwritten': handwritten,
        'reader': reader,
        'terms': terms,
        'fields': {for (final e in outcomes.entries) e.key.name: e.value.name},
      },
    ]),
  );

  Future<void> clear() async {
    if (await _file.exists()) await _file.delete();
  }
}

typedef ScanTally = ({int scans, Map<ReportField, Map<ScanOutcome, int>> fields});

ScanTally tallyOf(Iterable<Map<String, Object?>> entries) {
  final fields = <ReportField, Map<ScanOutcome, int>>{};
  for (final e in entries) {
    for (final MapEntry(:key, :value) in (e['fields']! as Map).entries) {
      final counts = fields[ReportField.values.byName(key as String)] ??= {for (final o in ScanOutcome.values) o: 0};
      counts.update(ScanOutcome.values.byName(value as String), (n) => n + 1);
    }
  }
  return (scans: entries.length, fields: fields);
}

final scanTestLogProvider = FutureProvider<ScanTestLog>(
  (ref) async => ScanTestLog(File(p.join((await getApplicationDocumentsDirectory()).path, 'scan_test_log.json'))),
);

final scanTestEntriesProvider = FutureProvider.autoDispose<List<Map<String, Object?>>>(
  (ref) async => (await ref.watch(scanTestLogProvider.future)).entries(),
);
