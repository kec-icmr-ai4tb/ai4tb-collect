import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:archive/archive_io.dart';
import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

import '../context/app_context.dart';
import '../db/app_database.dart';
import '../db/audio_repository.dart';
import '../db/audit_repository.dart';
import '../db/lab_repository.dart';
import '../db/test_data_cleaner.dart';
import '../db/visit_repository.dart';
import '../db/xray_repository.dart';
import '../forms/form_definition.dart';
import '../forms/form_logic.dart';
import '../labs/lab_cards.dart';
import '../storage/media_dirs.dart';
import 'csv.dart';
import 'export_files.dart';
import 'large_zip.dart';

export 'export_files.dart';

abstract final class ExportProblemKinds {
  static const missingFile = 'missing_file';

  /// The file on the phone no longer matches the checksum saved when it was recorded or copied.
  static const checksumMismatch = 'checksum_mismatch';
}

class ExportProblem {
  const ExportProblem(this.kind, this.file);

  final String kind;

  /// Path inside the export folder.
  final String file;

  Map<String, String> toJson() => {'kind': kind, 'file': file};
}

class NothingToExport implements Exception {
  const NothingToExport();

  @override
  String toString() => 'NothingToExport';
}

/// What an export would contain, shown before it is made.
class ExportPreview {
  const ExportPreview({required this.participants, required this.excluded, required this.unfinished});

  /// Participants with a finished visit (these are exported).
  final int participants;

  /// Of those, how many are excluded (exported, marked as excluded).
  final int excluded;

  /// Visits not finished yet (not exported).
  final int unfinished;
}

class ExportResult {
  const ExportResult({
    required this.file,
    required this.folderName,
    required this.participants,
    required this.fileCount,
    required this.sizeBytes,
    required this.problems,
    required this.audioWithheld,
  });

  final File file;
  final String folderName;
  final int participants;
  final int fileCount;
  final int sizeBytes;
  final List<ExportProblem> problems;

  /// Participants with recordings who did not agree to storing audio: their recordings were left out.
  final int audioWithheld;
}

/// manifest.csv as it would be exported now, for viewing on the phone.
class DatasetTable {
  const DatasetTable({required this.columns, required this.rows, required this.unfinished});

  final List<String> columns;

  /// One map per participant, keyed by column name (null = empty cell).
  final List<Map<String, String?>> rows;

  /// Visits not finished yet (not in the table).
  final int unfinished;
}

/// Every file of the dataset as an export made now would contain it, without making the ZIP.
/// Used by the cloud upload; checksums.sha256 and the info file are written by the uploader.
class DatasetFiles {
  const DatasetFiles({
    required this.texts,
    required this.media,
    required this.participants,
    required this.bySite,
    required this.byCategory,
    required this.excluded,
    required this.labPending,
    required this.audioWithheld,
    required this.unfinished,
    required this.forms,
  });

  /// `visit_form` and `lab_form`: their IDs and versions, as in export_info.json.
  final Map<String, Object?> forms;

  /// Path inside the dataset folder → file content (CSV, JSON, README).
  final Map<String, String> texts;

  /// Recordings and X-ray files, sent as they are.
  final List<ExportMedia> media;
  final int participants;

  /// Site code → participants. A dataset holds every hospital this phone was used at.
  final Map<String, int> bySite;

  /// Category folder → participants.
  final Map<String, int> byCategory;
  final int excluded;
  final int labPending;
  final int audioWithheld;
  final int unfinished;
}

/// One row of data_dictionary.csv.
class DictionaryEntry {
  const DictionaryEntry({
    required this.file,
    required this.column,
    required this.labelEn,
    required this.type,
    this.labelTa = '',
    this.allowed = '',
    this.unit = '',
    this.source = 'app',
    this.notes = '',
  });

  static const header = ['file', 'column', 'label_en', 'label_ta', 'type', 'allowed_values', 'unit', 'source', 'notes'];

  final String file;
  final String column;
  final String labelEn;
  final String labelTa;
  final String type;
  final String allowed;
  final String unit;
  final String source;
  final String notes;

  List<String> get row => [file, column, labelEn, labelTa, type, allowed, unit, source, notes];
}

/// A column made by the app (not a form question): name, description, type, allowed values.
typedef _AppColumn = (String name, String label, String type, String allowed);

const _yesNo = 'yes | no';
const _specialCodes =
    'not_answered = optional question left empty; not_applicable = question not shown because of an earlier answer; '
    'not_asked = question not in the form version used for this entry';

const _participantColumns = <_AppColumn>[
  ('dataset_id', 'Dataset ID: one series across all hubs (AI4TB-0001, …), in registration order', 'text', ''),
  ('study_id', 'Study ID (hub ID): one series per hub (HUB-0001, …)', 'text', ''),
  ('site_code', 'Site code', 'text', ''),
  (
    'folder',
    'Where the participant\'s files are: <category>/<study_id>. The category is the study group chosen at the visit, '
        'not the final diagnosis (see final_classification)',
    'text',
    '',
  ),
  ('is_test', 'Practice (test) data, not real participants', 'yes/no', _yesNo),
  ('excluded', 'Excluded from the dataset by the study team (data kept and exported, marked)', 'yes/no', _yesNo),
  (
    'excluded_reason',
    'Why the participant was excluded',
    'code',
    'consent_withdrawn | not_eligible | duplicate | data_problem | other',
  ),
  ('excluded_at', 'When the participant was excluded (UTC)', 'datetime', ''),
  ('visit_id', 'Internal visit ID (UUID)', 'text', ''),
  ('visit_form_version', 'Version of the visit form when the visit was started', 'text', ''),
  ('visit_started_at', 'Visit started (UTC)', 'datetime', ''),
  ('visit_finished_at', 'Visit finished and locked (UTC)', 'datetime', ''),
  ('operator_id', 'Worker who entered the visit', 'text', ''),
  ('device_id', 'Phone the visit was entered on (app device ID)', 'text', ''),
  ('device_model', 'Phone model', 'text', ''),
  ('android_version', 'Android version', 'text', ''),
  ('app_version', 'App version used for the visit', 'text', ''),
];

const _mediaColumns = <_AppColumn>[
  ('audio_included', 'Cough audio is in this export (only with consent to store audio)', 'yes/no', _yesNo),
  ('cough_file', 'Cough recording in use, inside <folder>/cough/', 'text', ''),
  ('cough_status', 'Status of the cough recording in use', 'code', 'accepted | accepted_flagged | none'),
  ('cough_flag_reason', 'Why a recording that failed the quality check was used', 'text', ''),
  ('cough_quality', 'On-phone quality check (traffic light)', 'code', 'good | check | retry'),
  ('cough_count', 'Coughs detected by the on-phone check', 'integer', ''),
  ('cough_duration_s', 'Length of the cough recording', 'decimal', ''),
  ('cough_peak_dbfs', 'Loudest point of the cough recording', 'decimal', ''),
  ('cough_clipping_percent', 'Share of samples at full scale (too loud)', 'decimal', ''),
  ('ambient_file', 'Quiet-room sample the cough was compared with', 'text', ''),
  ('ambient_noise_dbfs', 'Background level from the quiet-room sample', 'decimal', ''),
  ('audio_source', 'Android audio source used', 'code', 'UNPROCESSED | VOICE_RECOGNITION'),
  ('recordings_total', 'All recordings for the visit, including ones set aside (all are in cough/)', 'integer', ''),
  ('xray_files_included', 'X-ray files in this export, inside <folder>/xray/', 'integer', ''),
  ('xray_file_names', 'X-ray file names, separated by "; "', 'text', ''),
  (
    'xray_may_contain_identifiers',
    'X-ray files may show the patient\'s name (DICOM tags or the image)',
    'yes/no',
    _yesNo,
  ),
  ('lab_tests_count', 'Lab tests entered (not counting ones set aside); details in lab_results.csv', 'integer', ''),
  (
    'tests_added_later',
    'Tests added on the lab screen after the visit (codes of tests_planned, separated by ";")',
    'codes',
    '',
  ),
  (
    'tests_waiting',
    'Tests chosen or added that are still waiting for their report (codes separated by ";")',
    'codes',
    '',
  ),
  ('lab_status', 'pending until the final classification is entered', 'code', 'pending | classified'),
  ('lab_form_version', 'Version of the lab form used for the final classification', 'text', ''),
];

const _endColumns = <_AppColumn>[
  (
    'amendments_count',
    'Answers changed after the visit was finished (see change_history in visit.json)',
    'integer',
    '',
  ),
];

const _labColumns = <_AppColumn>[
  ('dataset_id', 'Dataset ID', 'text', ''),
  ('study_id', 'Study ID (hub ID)', 'text', ''),
  ('test_number', 'Lab test number for this participant (1, 2, …)', 'integer', ''),
  ('test_id', 'Internal lab test ID (UUID)', 'text', ''),
  ('test_status', 'kept = in use; rejected = set aside (entered by mistake)', 'code', 'kept | rejected'),
  ('test_status_reason', 'Why the test was set aside', 'code', 'wrong_participant | lab_entered_twice | other'),
  ('entered_at', 'When the test was first entered (UTC)', 'datetime', ''),
  ('entered_by', 'Worker who entered it', 'text', ''),
  ('updated_at', 'Last change (UTC)', 'datetime', ''),
  ('lab_form_version', 'Version of the lab form', 'text', ''),
];

String? _t(DateTime? d) => d?.toUtc().toIso8601String();

String _yn(bool b) => b ? 'yes' : 'no';

String? _num(num? n) => n == null ? null : formatNumber(n);

/// Builds the research export: one ZIP with the structure in APP_BRIEF section 10.
/// Identifiers are never read, so they cannot end up in it.
class DatasetExporter {
  DatasetExporter({
    required this._db,
    required this._dirs,
    required this._visitForm,
    required this._labForm,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final MediaDirs _dirs;
  final FormDefinition _visitForm;
  final FormDefinition _labForm;
  final DateTime Function() _clock;

  /// Visit form questions that go into the manifest (identifiers are left out).
  List<Question> get _visitQuestions => [
    for (final q in _visitForm.questions.values)
      if (q.store == AnswerStore.answers) q,
  ];

  int? get _labTestStep => _labForm.stepWithRole(StepRoles.labTest);

  List<Question> get _labTestQuestions => _labTestStep == null ? const [] : _labForm.steps[_labTestStep!].questions;

  List<Question> get _followUpQuestions => [
    for (final s in _labForm.steps)
      if (s.role != StepRoles.labTest) ...s.questions,
  ];

  /// Participants with a finished visit (the latest finished one), by dataset ID.
  Future<List<(ParticipantRow, VisitRow)>> _items(bool test) async {
    final visits =
        await (_db.select(_db.visits)
              ..where((t) => t.status.equals(VisitStatus.completed) & t.isTest.equals(test) & t.studyId.isNotNull())
              ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
            .get();
    final latest = {for (final v in visits) v.studyId!: v};
    if (latest.isEmpty) return const [];
    final participants =
        await (_db.select(_db.participants)
              ..where((t) => t.studyId.isIn(latest.keys))
              ..orderBy([(t) => OrderingTerm.asc(t.datasetSerial), (t) => OrderingTerm.asc(t.studyId)]))
            .get();
    return [for (final pr in participants) (pr, latest[pr.studyId]!)];
  }

  Future<ExportPreview> preview({required bool test}) async {
    final items = await _items(test);
    final unfinished = await (_db.select(
      _db.visits,
    )..where((t) => t.status.equals(VisitStatus.inProgress) & t.isTest.equals(test))).get();
    return ExportPreview(
      participants: items.length,
      excluded: items.where((i) => i.$1.excluded).length,
      unfinished: unfinished.length,
    );
  }

  /// The manifest rows an export would contain now (X-rays counted as included). No files are written.
  Future<DatasetTable> table({required bool test}) async {
    final built = await _build(await _items(test), includeXray: true, manifestOnly: true);
    return DatasetTable(
      columns: built.manifestHeader,
      rows: [
        for (final row in built.manifestRows)
          {for (var i = 0; i < built.manifestHeader.length; i++) built.manifestHeader[i]: row[i]},
      ],
      unfinished: (await preview(test: test)).unfinished,
    );
  }

  /// The dataset as files, for the cloud upload ([name] goes into README.txt). Nothing is written.
  Future<DatasetFiles> files({required bool test, required bool includeXray, required String name}) async {
    final items = await _items(test);
    final built = await _build(items, includeXray: includeXray);
    return DatasetFiles(
      texts: {...built.texts, ExportFiles.readme: _readme(name)},
      media: built.media,
      participants: items.length,
      bySite: _bySite(items),
      byCategory: built.byCategory,
      excluded: items.where((i) => i.$1.excluded).length,
      labPending: built.labPending,
      audioWithheld: built.audioWithheld,
      unfinished: (await preview(test: test)).unfinished,
      forms: _formsInfo,
    );
  }

  static Map<String, int> _bySite(List<(ParticipantRow, VisitRow)> items) {
    final counts = <String, int>{};
    for (final (pr, _) in items) {
      counts[pr.siteCode] = (counts[pr.siteCode] ?? 0) + 1;
    }
    return counts;
  }

  Map<String, Object?> get _formsInfo => {
    'visit_form': {'id': _visitForm.formId, 'version': _visitForm.version},
    'lab_form': {'id': _labForm.formId, 'version': _labForm.version},
  };

  /// Names the export `export_<site>_<date>` (`TEST_` in front for test data).
  static String folderName({required String siteCode, required DateTime at, required bool test}) =>
      '${test ? testExportPrefix : ''}export_${siteCode}_${at.year}-${_two(at.month)}-${_two(at.day)}';

  static String _two(int n) => n.toString().padLeft(2, '0');

  Future<ExportResult> export({required bool test, required bool includeXray, required AppContext context}) async {
    AuditStamp.of(context, null).requireAdmin('export the dataset');
    final now = _clock();
    final items = await _items(test);
    if (items.isEmpty) throw const NothingToExport();

    final folder = folderName(siteCode: context.siteCode, at: now, test: test);
    await _dirs.exports.create(recursive: true);
    final time = '${_two(now.hour)}${_two(now.minute)}${_two(now.second)}';
    var zipName = '${folder}_$time.zip';
    for (var n = 2; File(p.join(_dirs.exports.path, zipName)).existsSync(); n++) {
      zipName = '${folder}_${time}_$n.zip';
    }
    final zipPath = p.join(_dirs.exports.path, zipName);
    final staging = Directory(p.join(_dirs.exports.path, '.staging_${const Uuid().v4()}'));

    try {
      final built = await _build(items, includeXray: includeXray);

      final hashes = await _hashInBackground([for (final m in built.media) m.source]);
      final problems = <ExportProblem>[];
      final media = <(String, String)>[];
      final checksums = <String, String>{};
      for (final m in built.media) {
        final hash = hashes[m.source];
        if (hash == null) {
          problems.add(ExportProblem(ExportProblemKinds.missingFile, m.path));
          continue;
        }
        if (m.expectedSha != null && m.expectedSha != hash) {
          problems.add(ExportProblem(ExportProblemKinds.checksumMismatch, m.path));
        }
        media.add((m.source, m.path));
        checksums[m.path] = hash;
      }

      final texts = <String, String>{
        ...built.texts,
        ExportFiles.readme: _readme(folder),
        ExportFiles.info: _json({
          'export_name': folder,
          'file_name': zipName,
          'is_test_data': test,
          'created_at': _t(now),
          'site_code': context.siteCode,
          'exported_by': context.operatorId,
          'device_id': context.deviceId,
          'device_model': context.deviceModel,
          'android_version': context.androidVersion,
          'app_version': context.appVersion,
          ..._formsInfo,
          'participant_count': items.length,
          'participants_by_site': _bySite(items),
          'participants_by_category': built.byCategory,
          'excluded_count': items.where((i) => i.$1.excluded).length,
          'lab_pending_count': built.labPending,
          'not_included': {'unfinished_visits': (await preview(test: test)).unfinished},
          'audio_withheld_no_consent': built.audioWithheld,
          'xray_files_included': includeXray,
          'xray_may_contain_identifiers': true,
          'identifiers_included': false,
          'media_file_count': media.length,
          'problems': [for (final pr in problems) pr.toJson()],
          'checksum_file': ExportFiles.checksums,
        }),
      };
      for (final MapEntry(key: path, value: text) in texts.entries) {
        final bytes = utf8.encode(text);
        final file = File(p.joinAll([staging.path, ...path.split('/')]));
        await file.parent.create(recursive: true);
        await file.writeAsBytes(bytes, flush: true);
        checksums[path] = sha256.convert(bytes).toString();
      }
      final sums = (checksums.keys.toList()..sort()).map((k) => '${checksums[k]}  $k\n').join();
      await File(p.join(staging.path, ExportFiles.checksums)).writeAsString(sums, flush: true);

      final zipped = await _zipInBackground(staging.path, folder, media, zipPath);
      final fileCount = texts.length + media.length + 1;

      await _db.transaction(() async {
        await (_db.update(_db.participants)..where((t) => t.studyId.isIn([for (final i in items) i.$1.studyId]))).write(
          ParticipantsCompanion(exportedAt: Value(now.toUtc())),
        );
        await _db
            .into(_db.exports)
            .insert(
              ExportsCompanion.insert(
                id: const Uuid().v4(),
                fileName: zipName,
                createdAt: now.toUtc(),
                createdBy: context.operatorId,
                deviceId: context.deviceId,
                appVersion: context.appVersion,
                isTest: test,
                participantCount: items.length,
                includesXray: includeXray,
                sizeBytes: zipped.size,
                sha256: zipped.sha,
                problems: Value(problems.isEmpty ? null : jsonEncode([for (final pr in problems) pr.toJson()])),
              ),
            );
        await AuditRepository(_db).add(
          AuditStamp.of(context, null).entry(
            at: now,
            action: AuditActions.exportCreated,
            isTest: false,
            target: zipName,
            newValue: '${items.length}',
            note: test ? 'test' : null,
          ),
        );
      });

      return ExportResult(
        file: File(zipPath),
        folderName: folder,
        participants: items.length,
        fileCount: fileCount,
        sizeBytes: zipped.size,
        problems: problems,
        audioWithheld: built.audioWithheld,
      );
    } finally {
      if (await staging.exists()) await staging.delete(recursive: true);
      final part = File('$zipPath.part');
      if (await part.exists()) await part.delete();
    }
  }

  Future<_Built> _build(
    List<(ParticipantRow, VisitRow)> items, {
    required bool includeXray,
    bool manifestOnly = false,
  }) async {
    final visitLogic = FormLogic(_visitForm);
    final labLogic = FormLogic(_labForm);
    final visitQuestions = _visitQuestions;
    final followUp = _followUpQuestions;
    final consentAudio = _visitForm.questionWithRole(QuestionRoles.consentAudio);
    final labCards = LabCards(labForm: _labForm, visitForm: _visitForm);
    final plannedKey = _visitForm.questionWithRole(QuestionRoles.testsPlanned)?.key;
    final cohort = _visitForm.questionWithRole(QuestionRoles.cohort);
    final finalKey = _labForm.questionWithRole(QuestionRoles.finalClassification)?.key;
    final xrayStep = labCards.xrayStep;

    final manifestHeader = [
      for (final c in _participantColumns) c.$1,
      for (final q in visitQuestions) q.key,
      for (final c in _mediaColumns) c.$1,
      for (final q in followUp) q.key,
      for (final c in _endColumns) c.$1,
    ];
    final labHeader = [for (final c in _labColumns) c.$1, for (final q in _labTestQuestions) q.key];
    for (final (name, header) in [(ExportFiles.manifest, manifestHeader), (ExportFiles.labResults, labHeader)]) {
      if (header.toSet().length != header.length) throw StateError('$name has a column name twice');
    }

    final manifestRows = <List<String?>>[];
    final labRows = <List<String?>>[];
    final texts = <String, String>{};
    final media = <ExportMedia>[];
    var audioWithheld = 0;
    var labPending = 0;
    final byCategory = <String, int>{};

    for (final (participant, visit) in items) {
      final id = participant.studyId;
      final answerRows = await (_db.select(_db.answers)..where((t) => t.visitId.equals(visit.id))).get();
      final values = {for (final a in answerRows) a.key: a.value};
      final category = cohort?.choice(values[cohort.key] ?? '')?.folder ?? ExportFiles.noCategory;
      final dir = '$category/$id';
      byCategory[category] = (byCategory[category] ?? 0) + 1;
      final computed = visitLogic.computed(values);
      final visible = visitLogic.visibility(values, historical: true, savedWith: visit.formVersion);
      String exported(Question q) => FormLogic.visitExportValue(
        q,
        values[q.key] ?? computed[q.key],
        shown: visible[q.key] == true,
        savedWith: visit.formVersion,
      );

      final audioOk =
          consentAudio != null && visible[consentAudio.key] == true && values[consentAudio.key] == AnswerCodes.yes;
      final attempts =
          await (_db.select(_db.audioAttempts)
                ..where((t) => t.visitId.equals(visit.id))
                ..orderBy([(t) => OrderingTerm.asc(t.recordedAt)]))
              .get();
      if (!audioOk && attempts.isNotEmpty) audioWithheld++;
      final recordings = audioOk ? attempts : const <AudioAttemptRow>[];
      for (final a in recordings) {
        media.add(ExportMedia(p.join(_dirs.recordings.path, a.fileName), '$dir/cough/${a.fileName}', a.sha256));
      }
      final cough = recordings
          .where((a) => a.type == AttemptType.solicited && AttemptStatus.used.contains(a.status))
          .lastOrNull;
      final ambient = cough == null
          ? null
          : recordings.where((a) => a.id == cough.ambientAttemptId).firstOrNull ??
                recordings.where((a) => a.type == AttemptType.ambient).lastOrNull;

      final xrays =
          await (_db.select(_db.xrayFiles)
                ..where((t) => t.visitId.equals(visit.id))
                ..orderBy([(t) => OrderingTerm.asc(t.fileNumber)]))
              .get();
      final shippedXrays = includeXray
          ? [
              for (final x in xrays)
                if (x.status == XrayStatus.kept) x,
            ]
          : const <XrayFileRow>[];
      for (final x in shippedXrays) {
        media.add(ExportMedia(p.join(_dirs.xray.path, x.fileName), '$dir/xray/${x.fileName}', x.sha256));
      }

      final labs =
          await (_db.select(_db.labResults)
                ..where((t) => t.studyId.equals(id))
                ..orderBy([(t) => OrderingTerm.asc(t.testNumber)]))
              .get();
      final classification = await (_db.select(
        _db.finalClassifications,
      )..where((t) => t.studyId.equals(id))).getSingleOrNull();
      final classValues = classification == null ? null : decodeAnswers(classification.answers);
      final classVisible = classValues == null ? null : labLogic.visibility(classValues, historical: true);
      final classified = hasFinalAnswer(classification, finalKey);
      if (!classified) labPending++;
      final added =
          await (_db.select(_db.labTestsAdded)
                ..where((t) => t.studyId.equals(id))
                ..orderBy([(t) => OrderingTerm.asc(t.addedAt)]))
              .get();
      final planned = plannedKey == null ? null : values[plannedKey];
      final overview = labCards.build(planned: planned, added: added, tests: labs, classification: classValues ?? const {});
      final xrayKeys = {for (final q in xrayStep?.questions ?? const <Question>[]) q.key};
      final xrayExpected = overview.cards.any((c) => c.isXray);

      /// The X-ray reading and the final classification are entered separately: a step with no
      /// answers yet is empty (waiting), or not_applicable for an X-ray that was not one of the tests.
      String? followUpValue(Question q) {
        final stepKeys = xrayKeys.contains(q.key)
            ? xrayKeys
            : {for (final s in _labForm.steps) if (s.questions.contains(q)) for (final x in s.questions) x.key};
        final entered = classValues != null && stepKeys.any((k) => classValues[k] != null);
        if (!entered) {
          final notPlanned = xrayKeys.contains(q.key) && !xrayExpected && isAnswered(planned);
          return notPlanned ? AnswerCodes.notApplicable : null;
        }
        return FormLogic.labExportValue(
          q,
          classValues[q.key],
          shown: classVisible![q.key] == true,
          savedWith: classification!.formVersion,
        );
      }

      final history =
          await (_db.select(_db.auditLog)
                ..where((t) => t.studyId.equals(id) | t.visitId.equals(visit.id))
                ..orderBy([(t) => OrderingTerm.asc(t.at)]))
              .get();
      final amendments = history
          .where((a) => a.action == AuditActions.answerAmended || a.action == AuditActions.identifierAmended)
          .length;

      manifestRows.add([
        participant.datasetId,
        id,
        participant.siteCode,
        dir,
        _yn(participant.isTest),
        _yn(participant.excluded),
        participant.excludedReason,
        _t(participant.excludedAt),
        visit.id,
        visit.formVersion,
        _t(visit.createdAt),
        _t(visit.completedAt),
        visit.operatorId,
        visit.deviceId,
        visit.deviceModel,
        visit.androidVersion,
        visit.appVersion,
        for (final q in visitQuestions) exported(q),
        _yn(audioOk),
        cough?.fileName,
        cough?.status ?? (audioOk ? 'none' : null),
        cough?.status == AttemptStatus.acceptedFlagged ? cough?.statusReason : null,
        cough?.quality,
        cough?.coughCount?.toString(),
        _num(cough?.durationSeconds),
        _num(cough?.peakDbfs),
        _num(cough?.clippingPercent),
        ambient?.fileName,
        _num(cough?.noiseDbfs),
        cough?.audioSource,
        audioOk ? '${attempts.length}' : null,
        '${shippedXrays.length}',
        shippedXrays.map((x) => x.fileName).join('; '),
        _yn(shippedXrays.isNotEmpty),
        '${labs.where((l) => l.status == LabStatus.kept).length}',
        [
          for (final a in added)
            if (a.status == LabStatus.kept) a.testCode,
        ].join(AnswerCodes.listSeparator),
        overview.waiting.map((c) => c.testCode).join(AnswerCodes.listSeparator),
        classified ? 'classified' : 'pending',
        classification?.formVersion,
        for (final q in followUp) followUpValue(q),
        '$amendments',
      ]);

      for (final l in labs) {
        final v = decodeAnswers(l.answers);
        final shown = labLogic.visibility(v, historical: true);
        labRows.add([
          participant.datasetId,
          id,
          '${l.testNumber}',
          l.id,
          l.status,
          l.statusReason,
          _t(l.createdAt),
          l.createdBy,
          _t(l.updatedAt),
          l.formVersion,
          for (final q in _labTestQuestions)
            FormLogic.labExportValue(q, v[q.key], shown: shown[q.key] == true, savedWith: l.formVersion),
        ]);
      }
      if (manifestOnly) continue;

      final consent = await (_db.select(
        _db.consentRecords,
      )..where((t) => t.visitId.equals(visit.id))).getSingleOrNull();
      texts['$dir/${ExportFiles.visitJson}'] = _json({
        'dataset_id': participant.datasetId,
        'study_id': id,
        'participant': {
          'site_code': participant.siteCode,
          'serial': participant.serial,
          'cohort': participant.cohort,
          'is_test': participant.isTest,
          'created_by': participant.createdBy,
          'created_at': _t(participant.createdAt),
          'excluded': participant.excluded,
          'excluded_reason': participant.excludedReason,
          'excluded_at': _t(participant.excludedAt),
          'excluded_by': participant.excludedBy,
        },
        'visit': {
          'visit_id': visit.id,
          'form_id': visit.formId,
          'form_version': visit.formVersion,
          'status': visit.status,
          'started_at': _t(visit.createdAt),
          'finished_at': _t(visit.completedAt),
          'last_changed_at': _t(visit.updatedAt),
          'site_code': visit.siteCode,
          'operator_id': visit.operatorId,
          'device_id': visit.deviceId,
          'device_model': visit.deviceModel,
          'android_version': visit.androidVersion,
          'app_version': visit.appVersion,
          'is_test': visit.isTest,
        },
        'consent_record': consent == null
            ? null
            : {
                'form_version': consent.formVersion,
                'recorded_by': consent.recordedBy,
                'recorded_at': _t(consent.recordedAt),
              },
        'values': {for (final q in visitQuestions) q.key: exported(q)},
        'answers': [
          for (final a in answerRows)
            if (_visitForm.questions[a.key]?.store != AnswerStore.identifiers)
              {
                'key': a.key,
                'value': a.value,
                'form_version': a.formVersion,
                'first_saved_at': _t(a.createdAt),
                'last_saved_at': _t(a.updatedAt),
              },
        ],
        'audio_included': audioOk,
        if (!audioOk && attempts.isNotEmpty) 'audio_left_out': 'no_consent_to_store_audio',
        'recordings': [for (final a in recordings) _attemptJson(a)],
        'xray_files': [
          for (final x in xrays)
            {
              'file': shippedXrays.contains(x) ? 'xray/${x.fileName}' : null,
              'file_name': x.fileName,
              'file_number': x.fileNumber,
              'source_type': x.sourceType,
              'size_bytes': x.sizeBytes,
              'sha256': x.sha256,
              'may_contain_identifiers': x.mayContainIdentifiers,
              'status': x.status,
              'status_reason': x.statusReason,
              'status_changed_at': _t(x.statusChangedAt),
              'added_at': _t(x.addedAt),
              'form_version': x.formVersion,
              'operator_id': x.operatorId,
            },
        ],
        'change_history': [for (final a in history) _auditJson(a)],
      });

      texts['$dir/${ExportFiles.labsJson}'] = _json({
        'dataset_id': participant.datasetId,
        'study_id': id,
        'lab_form_id': _labForm.formId,
        'lab_status': classified ? 'classified' : 'pending',
        'tests_waiting': [for (final c in overview.waiting) c.testCode],
        'tests_added_later': [
          for (final a in added)
            {
              'test_code': a.testCode,
              'status': a.status,
              'status_reason': a.statusReason,
              'status_changed_at': _t(a.statusChangedAt),
              'added_at': _t(a.addedAt),
              'added_by': a.addedBy,
              'device_id': a.deviceId,
              'app_version': a.appVersion,
              'form_version': a.formVersion,
            },
        ],
        'tests': [
          for (final l in labs)
            {
              'test_id': l.id,
              'test_number': l.testNumber,
              'status': l.status,
              'status_reason': l.statusReason,
              'status_changed_at': _t(l.statusChangedAt),
              'form_id': l.formId,
              'form_version': l.formVersion,
              'entered_at': _t(l.createdAt),
              'entered_by': l.createdBy,
              'updated_at': _t(l.updatedAt),
              'device_id': l.deviceId,
              'app_version': l.appVersion,
              'answers': decodeAnswers(l.answers),
            },
        ],
        'classification': classification == null
            ? null
            : {
                'form_id': classification.formId,
                'form_version': classification.formVersion,
                'entered_at': _t(classification.createdAt),
                'entered_by': classification.createdBy,
                'updated_at': _t(classification.updatedAt),
                'updated_by': classification.updatedBy,
                'device_id': classification.deviceId,
                'app_version': classification.appVersion,
                'answers': classValues,
              },
      });
    }

    if (!manifestOnly) {
      texts[ExportFiles.manifest] = csvDocument(manifestHeader, manifestRows);
      texts[ExportFiles.labResults] = csvDocument(labHeader, labRows);
      texts[ExportFiles.dictionary] = csvDocument(DictionaryEntry.header, [for (final e in dictionary()) e.row]);
    }
    return _Built(
      texts: texts,
      media: media,
      audioWithheld: audioWithheld,
      labPending: labPending,
      manifestHeader: manifestHeader,
      manifestRows: manifestRows,
      byCategory: byCategory,
    );
  }

  /// Every column of manifest.csv and lab_results.csv, described.
  List<DictionaryEntry> dictionary() {
    DictionaryEntry app(String file, _AppColumn c) =>
        DictionaryEntry(file: file, column: c.$1, labelEn: c.$2, type: c.$3, allowed: c.$4);
    DictionaryEntry question(String file, FormDefinition form, Question q, {String extra = ''}) {
      String choice(Choice c) => [
        c.label == null ? c.value : '${c.value} = ${c.label!.en}',
        if (c.isRetired) ' (earlier form versions only)',
      ].join();
      final allowed = switch (q.type) {
        _ when q.type.isChoice => q.choices.map(choice).join(' | '),
        QuestionType.number || QuestionType.computed || QuestionType.year => [
          if (q.min != null) 'min ${formatNumber(q.min!)}',
          if (q.max != null) 'max ${formatNumber(q.max!)}',
          if (q.decimals > 0) '${q.decimals} decimal(s)',
        ].join(', '),
        QuestionType.date => 'YYYY-MM-DD',
        _ => q.maxLength == null ? '' : 'up to ${q.maxLength} characters',
      };
      return DictionaryEntry(
        file: file,
        column: q.key,
        labelEn: q.label.en,
        labelTa: q.label.ta,
        type: q.type.jsonName,
        allowed: allowed,
        unit: q.unit?.en ?? '',
        source: '${form.formId} ${form.version}',
        notes: [
          _specialCodes,
          if (q.type == QuestionType.multiChoice) 'several codes, separated by ";", in the order listed',
          if (q.type == QuestionType.text) 'free text typed by the worker',
          if (q.retired case final v?) 'not asked from form version $v on (earlier entries only)',
          if (q.addedIn case final v?) 'asked from form version $v on; earlier entries are not_asked',
          if (q.implied case final i?)
            'from form version ${q.showIfFrom ?? form.version} on, saved as ${i.value} without asking when '
                '${i.rule.fields.join(', ')} already answers it',
          if (extra.isNotEmpty) extra,
        ].join('. '),
      );
    }

    return [
      for (final c in _participantColumns) app(ExportFiles.manifest, c),
      for (final q in _visitQuestions) question(ExportFiles.manifest, _visitForm, q),
      for (final c in _mediaColumns) app(ExportFiles.manifest, c),
      for (final q in _followUpQuestions)
        question(ExportFiles.manifest, _labForm, q, extra: 'empty until this part is entered on the lab screen'),
      for (final c in _endColumns) app(ExportFiles.manifest, c),
      for (final c in _labColumns) app(ExportFiles.labResults, c),
      for (final q in _labTestQuestions) question(ExportFiles.labResults, _labForm, q),
    ];
  }

  static Map<String, Object?> _attemptJson(AudioAttemptRow a) => {
    'file': 'cough/${a.fileName}',
    'attempt_id': a.id,
    'type': a.type,
    'attempt': a.attempt,
    'status': a.status,
    'status_reason': a.statusReason,
    'status_changed_at': _t(a.statusChangedAt),
    'recorded_at': _t(a.recordedAt),
    'form_version': a.formVersion,
    'operator_id': a.operatorId,
    'device_id': a.deviceId,
    'device_model': a.deviceModel,
    'android_version': a.androidVersion,
    'app_version': a.appVersion,
    'environment': a.environment == null ? null : jsonDecode(a.environment!),
    'max_seconds': a.maxSeconds,
    'stop_reason': a.stopReason,
    'recorder_error': a.recorderError,
    'frames': a.frames,
    'file_size_bytes': a.fileSizeBytes,
    'sha256': a.sha256,
    'format_ok': a.formatOk,
    'header_error': a.headerError,
    'audio_format': a.audioFormat,
    'sample_rate': a.sampleRate,
    'bits_per_sample': a.bitsPerSample,
    'channels': a.channels,
    'duration_seconds': a.durationSeconds,
    'audio_source': a.audioSource,
    'unprocessed_supported': a.unprocessedSupported,
    'auto_gain': a.autoGain,
    'noise_suppression': a.noiseSuppression,
    'echo_cancellation': a.echoCancellation,
    'peak_dbfs': a.peakDbfs,
    'rms_dbfs': a.rmsDbfs,
    'clipping_percent': a.clippingPercent,
    'noise_dbfs': a.noiseDbfs,
    'cough_count': a.coughCount,
    'quality': a.quality,
    'quality_flags': a.qualityFlags,
    'ambient_attempt_id': a.ambientAttemptId,
  };

  static Map<String, Object?> _auditJson(AuditRow a) => {
    'at': _t(a.at),
    'action': a.action,
    'target': a.target,
    'old_value': a.oldValue,
    'new_value': a.newValue,
    'note': a.note,
    'reason': a.reason,
    'form_version': a.formVersion,
    'operator_id': a.operatorId,
    'device_id': a.deviceId,
    'app_version': a.appVersion,
  };

  static String _json(Object? value) => '${const JsonEncoder.withIndent('  ').convert(value)}\n';

  static String _readme(String folder) =>
      '''
$folder
AI4TB-Mobile research dataset export (AI4TB Collect app).

manifest.csv         one row per participant with a finished visit; every column is described in data_dictionary.csv
lab_results.csv      one row per lab test (tests set aside are kept, marked test_status = rejected)
data_dictionary.csv  every column: label (English and Tamil), type, allowed values, unit, form version

One folder per category, with one folder per participant inside (column folder in manifest.csv):
confirmed_tb/        study group A
presumptive_tb/      study group B (TB suspected, not yet known)
other_respiratory/   study group C
healthy_control/     study group D

<category>/<study_id>/visit.json   all answers, recordings, X-ray files and the change history
<category>/<study_id>/labs.json    lab tests and the final classification
<category>/<study_id>/cough/       WAV recordings (PCM, 44,100 Hz, 16-bit, mono, unprocessed),
                                   only for participants who agreed to storing audio;
                                   the first moment (about 0.1 s) can be exact zeros while the
                                   microphone starts, so skip it when measuring background noise
<category>/<study_id>/xray/        X-ray files exactly as received (may show the patient's name)

The category is the study group chosen at the visit. It does not change when the results come in.
presumptive_tb therefore holds people with and without TB: for training, take their label from
the column final_classification in manifest.csv, never from the folder name.

checksums.sha256     SHA-256 of every file; check with: sha256sum -c checksums.sha256
export_info.json     who made the export, when, on which phone, counts and any problems found

All hospitals this phone was used at are together here (column site_code), whatever the folder name says.
Names, phone numbers and hospital numbers are never included.
"No", "dont_know", "not_answered", "not_applicable" and "not_asked" are different values; do not merge them.
Several codes in one cell (e.g. tests_planned) are separated by ";".
CSV files are UTF-8 with a byte-order mark (Python: encoding="utf-8-sig").
''';
}

/// A recording or X-ray file: where it is on the phone, where it goes in the dataset,
/// and the SHA-256 saved when it was recorded or copied.
class ExportMedia {
  const ExportMedia(this.source, this.path, this.expectedSha);

  final String source;
  final String path;
  final String? expectedSha;
}

class _Built {
  const _Built({
    required this.texts,
    required this.media,
    required this.audioWithheld,
    required this.labPending,
    required this.manifestHeader,
    required this.manifestRows,
    required this.byCategory,
  });

  final Map<String, String> texts;
  final List<String> manifestHeader;
  final List<List<String?>> manifestRows;
  final List<ExportMedia> media;
  final Map<String, int> byCategory;
  final int audioWithheld;
  final int labPending;
}

// Started from top-level functions so the background isolate receives only these
// arguments (a closure inside the exporter would try to take the database with it).
Future<Map<String, String?>> _hashInBackground(List<String> paths) => Isolate.run(() => _hashFiles(paths));

Future<({int size, String sha})> _zipInBackground(
  String staging,
  String folder,
  List<(String, String)> media,
  String zip,
) => Isolate.run(() => _writeZip(staging, folder, media, zip));

/// SHA-256 of each file, or null where the file is missing.
Future<Map<String, String?>> _hashFiles(List<String> paths) async {
  final out = <String, String?>{};
  for (final path in paths) {
    final file = File(path);
    out[path] = await file.exists() ? (await sha256.bind(file.openRead()).first).toString() : null;
  }
  return out;
}

/// Writes the ZIP (files stored as they are, not compressed) and returns its size and SHA-256.
/// Written under a temporary name first, so a half-made file never has the final name.
Future<({int size, String sha})> _writeZip(
  String stagingDir,
  String folder,
  List<(String, String)> media,
  String zipPath,
) async {
  final temp = '$zipPath.part';
  final encoder = ZipFileEncoder()..create(temp, level: ZipFileEncoder.store);
  final staged = Directory(stagingDir).listSync(recursive: true).whereType<File>().toList()
    ..sort((a, b) => a.path.compareTo(b.path));
  for (final file in staged) {
    final relative = p.split(p.relative(file.path, from: stagingDir)).join('/');
    encoder.addFileSync(file, '$folder/$relative', ZipFileEncoder.store);
  }
  for (final (source, path) in media) {
    encoder.addFileSync(File(source), '$folder/$path', ZipFileEncoder.store);
  }
  encoder.closeSync();
  repairLargeZip(File(temp));
  final zip = File(temp).renameSync(zipPath);
  final sha = (await sha256.bind(zip.openRead()).first).toString();
  return (size: zip.lengthSync(), sha: sha);
}

/// Export files made on this phone, and how many participants are not exported yet.
class ExportRepository {
  ExportRepository(this._db);

  final AppDatabase _db;

  Stream<List<ExportRow>> watchExports() =>
      (_db.select(_db.exports)..orderBy([(t) => OrderingTerm.desc(t.createdAt)])).watch();

  /// Participants with a finished visit that are in no export file yet.
  Stream<int> watchNotExported({required bool test}) {
    final count = _db.participants.studyId.count(distinct: true);
    return (_db.selectOnly(_db.participants).join([
            innerJoin(_db.visits, _db.visits.studyId.equalsExp(_db.participants.studyId), useColumns: false),
          ])
          ..addColumns([count])
          ..where(
            _db.participants.isTest.equals(test) &
                _db.participants.exportedAt.isNull() &
                _db.visits.status.equals(VisitStatus.completed),
          ))
        .map((r) => r.read(count) ?? 0)
        .watchSingle();
  }
}
