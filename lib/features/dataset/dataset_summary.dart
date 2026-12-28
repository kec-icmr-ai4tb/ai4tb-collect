import 'package:drift/drift.dart';

import '../../core/db/app_database.dart';
import '../../core/export/dataset_exporter.dart';
import '../../core/forms/form_definition.dart';

/// manifest.csv column names the dataset screens use (a test checks they exist in the export).
abstract final class ManifestColumns {
  static const datasetId = 'dataset_id';
  static const studyId = 'study_id';
  static const siteCode = 'site_code';
  static const excluded = 'excluded';
  static const excludedReason = 'excluded_reason';
  static const visitId = 'visit_id';
  static const formVersion = 'visit_form_version';
  static const started = 'visit_started_at';
  static const finished = 'visit_finished_at';
  static const operator = 'operator_id';
  static const device = 'device_id';
  static const appVersion = 'app_version';
  static const audioIncluded = 'audio_included';
  static const coughStatus = 'cough_status';
  static const coughQuality = 'cough_quality';
  static const coughCount = 'cough_count';
  static const coughDuration = 'cough_duration_s';
  static const coughPeak = 'cough_peak_dbfs';
  static const noise = 'ambient_noise_dbfs';
  static const audioSource = 'audio_source';
  static const recordings = 'recordings_total';
  static const xrayFiles = 'xray_files_included';
  static const labTests = 'lab_tests_count';
  static const testsAddedLater = 'tests_added_later';
  static const testsWaiting = 'tests_waiting';
  static const labStatus = 'lab_status';
  static const amendments = 'amendments_count';

  static const all = [
    datasetId,
    studyId,
    siteCode,
    excluded,
    excludedReason,
    visitId,
    formVersion,
    started,
    finished,
    operator,
    device,
    appVersion,
    audioIncluded,
    coughStatus,
    coughQuality,
    coughCount,
    coughDuration,
    coughPeak,
    noise,
    audioSource,
    recordings,
    xrayFiles,
    labTests,
    testsAddedLater,
    testsWaiting,
    labStatus,
    amendments,
  ];
}

/// Keys of tally bars that are not answer choices.
abstract final class TallyKeys {
  static const notAnswered = AnswerCodes.notAnswered;
  static const pending = 'pending';
}

/// One bar: a choice value, an age band such as `18–29`, or a [TallyKeys] code.
class TallyItem {
  const TallyItem(this.key, this.count);

  final String key;
  final int count;
}

class AgeBand {
  const AgeBand(this.label, this.min, this.max);

  final String label;
  final int min;

  /// Null: no upper limit.
  final int? max;

  bool contains(num age) => age >= min && (max == null || age <= max!);
}

const ageBands = [
  AgeBand('0–17', 0, 17),
  AgeBand('18–29', 18, 29),
  AgeBand('30–44', 30, 44),
  AgeBand('45–59', 45, 59),
  AgeBand('60+', 60, null),
];

/// The numbers on the Summary tab. Excluded participants are left out of everything
/// except [finished] and [excluded].
class DatasetSummary {
  DatasetSummary._({
    required this.finished,
    required this.excluded,
    required this.coughUsable,
    required this.coughFlagged,
    required this.noAudioConsent,
    required this.xray,
    required this.labTested,
    required this.classified,
    required this.cohort,
    required this.sex,
    required this.age,
    required this.classification,
    required this.weeks,
  });

  factory DatasetSummary.of(
    DatasetTable table, {
    required FormDefinition visitForm,
    required FormDefinition labForm,
    required DateTime now,
    int weekCount = 8,
  }) {
    final rows = [
      for (final r in table.rows)
        if (r[ManifestColumns.excluded] != AnswerCodes.yes) r,
    ];
    int count(bool Function(Map<String, String?> r) test) => rows.where(test).length;
    int number(String? v) => int.tryParse(v ?? '') ?? 0;

    List<TallyItem> choices(Question? q) {
      if (q == null) return const [];
      final counts = <String, int>{};
      for (final r in rows) {
        final v = r[q.key];
        final key = v == null || AnswerCodes.reserved.contains(v) ? TallyKeys.notAnswered : v;
        counts[key] = (counts[key] ?? 0) + 1;
      }
      return [
        for (final c in q.choices) TallyItem(c.value, counts.remove(c.value) ?? 0),
        for (final e in counts.entries)
          if (e.key != TallyKeys.notAnswered) TallyItem(e.key, e.value),
        if (counts[TallyKeys.notAnswered] case final n? when n > 0) TallyItem(TallyKeys.notAnswered, n),
      ];
    }

    final ageQuestion = visitForm.questionWithRole(QuestionRoles.age);
    final ages = <TallyItem>[];
    if (ageQuestion != null) {
      final values = [for (final r in rows) num.tryParse(r[ageQuestion.key] ?? '')];
      for (final band in ageBands) {
        ages.add(TallyItem(band.label, values.where((v) => v != null && band.contains(v)).length));
      }
      final missing = values.where((v) => v == null || !ageBands.any((b) => b.contains(v))).length;
      if (missing > 0) ages.add(TallyItem(TallyKeys.notAnswered, missing));
    }

    final classQuestion = labForm.questionWithRole(QuestionRoles.finalClassification);
    final classification = <TallyItem>[];
    if (classQuestion != null) {
      final classifiedRows = [
        for (final r in rows)
          if (r[ManifestColumns.labStatus] != TallyKeys.pending) r,
      ];
      final known = {for (final c in classQuestion.choices) c.value};
      for (final c in classQuestion.choices) {
        classification.add(TallyItem(c.value, classifiedRows.where((r) => r[classQuestion.key] == c.value).length));
      }
      final unknown = classifiedRows.where((r) => !known.contains(r[classQuestion.key])).length;
      if (unknown > 0) classification.add(TallyItem(TallyKeys.notAnswered, unknown));
      classification.add(TallyItem(TallyKeys.pending, rows.length - classifiedRows.length));
    }

    final today = DateTime(now.year, now.month, now.day);
    final thisWeek = today.subtract(Duration(days: today.weekday - DateTime.monday));
    final starts = [
      for (var i = weekCount - 1; i >= 0; i--) DateTime(thisWeek.year, thisWeek.month, thisWeek.day - 7 * i),
    ];
    final weeks = {for (final s in starts) s: 0};
    for (final r in rows) {
      final at = DateTime.tryParse(r[ManifestColumns.finished] ?? '')?.toLocal();
      if (at == null) continue;
      final day = DateTime(at.year, at.month, at.day);
      final start = DateTime(day.year, day.month, day.day - (day.weekday - DateTime.monday));
      if (weeks.containsKey(start)) weeks[start] = weeks[start]! + 1;
    }

    return DatasetSummary._(
      finished: table.rows.length,
      excluded: table.rows.length - rows.length,
      coughUsable: count(
        (r) => r[ManifestColumns.coughStatus] == 'accepted' || r[ManifestColumns.coughStatus] == 'accepted_flagged',
      ),
      coughFlagged: count((r) => r[ManifestColumns.coughStatus] == 'accepted_flagged'),
      noAudioConsent: count((r) => r[ManifestColumns.audioIncluded] != AnswerCodes.yes),
      xray: count((r) => number(r[ManifestColumns.xrayFiles]) > 0),
      labTested: count((r) => number(r[ManifestColumns.labTests]) > 0),
      classified: count((r) => r[ManifestColumns.labStatus] != TallyKeys.pending),
      cohort: choices(visitForm.questionWithRole(QuestionRoles.cohort)),
      sex: choices(visitForm.questionWithRole(QuestionRoles.sex)),
      age: ages,
      classification: classification,
      weeks: [for (final s in starts) (start: s, count: weeks[s]!)],
    );
  }

  /// Participants with a finished visit, excluded ones included.
  final int finished;
  final int excluded;

  /// Finished and not excluded: everything below counts these.
  int get inDataset => finished - excluded;

  /// A cough recording in use (passed the check, or used with a warning).
  final int coughUsable;
  final int coughFlagged;
  final int noAudioConsent;

  /// At least one X-ray file kept.
  final int xray;
  final int labTested;
  final int classified;

  final List<TallyItem> cohort;
  final List<TallyItem> sex;
  final List<TallyItem> age;

  /// Final classification choices, then [TallyKeys.pending].
  final List<TallyItem> classification;

  /// Finished visits per week (Monday to Sunday), oldest first, the current week last.
  final List<({DateTime start, int count})> weeks;
}

/// Space used by the files on this phone.
class StorageUse {
  const StorageUse({
    required this.recordingBytes,
    required this.recordingCount,
    required this.xrayBytes,
    required this.xrayCount,
    required this.exportBytes,
    required this.exportCount,
  });

  final int recordingBytes;
  final int recordingCount;
  final int xrayBytes;
  final int xrayCount;
  final int exportBytes;
  final int exportCount;

  int get mediaBytes => recordingBytes + xrayBytes;
  int get totalBytes => mediaBytes + exportBytes;

  /// Every recording (set-aside attempts too) and every X-ray file, from the sizes saved with them.
  static Future<StorageUse> of(AppDatabase db, {required bool test}) async {
    Future<(int, int)> sum(TableInfo table, Expression<int> size, Expression<bool> where) async {
      final total = size.sum();
      final n = countAll();
      final row =
          await (db.selectOnly(table)
                ..addColumns([total, n])
                ..where(where))
              .getSingle();
      return (row.read(total) ?? 0, row.read(n) ?? 0);
    }

    final (recBytes, recCount) = await sum(
      db.audioAttempts,
      db.audioAttempts.fileSizeBytes,
      db.audioAttempts.isTest.equals(test),
    );
    final (xBytes, xCount) = await sum(db.xrayFiles, db.xrayFiles.sizeBytes, db.xrayFiles.isTest.equals(test));
    final (eBytes, eCount) = await sum(db.exports, db.exports.sizeBytes, db.exports.isTest.equals(test));
    return StorageUse(
      recordingBytes: recBytes,
      recordingCount: recCount,
      xrayBytes: xBytes,
      xrayCount: xCount,
      exportBytes: eBytes,
      exportCount: eCount,
    );
  }
}
