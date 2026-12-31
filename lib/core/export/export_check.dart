import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';

import '../audio/wav_header.dart';
import '../forms/form_definition.dart';
import 'csv.dart';
import 'export_files.dart';

class ExportCheckReport {
  final errors = <String>[];
  final notes = <String>[];

  bool get ok => errors.isEmpty;
}

/// Checks an export ZIP: structure, checksums, WAV format, columns against the data
/// dictionary, no identifier columns, every coded answer one of its allowed codes, and test
/// data kept apart. Pure Dart (used by the PC tool).
ExportCheckReport checkExport(Archive archive, {FormDefinition? visitForm, FormDefinition? labForm}) {
  final report = ExportCheckReport();
  final files = {
    for (final f in archive.files)
      if (f.isFile) f.name: f,
  };
  final roots = {for (final name in files.keys) name.split('/').first};
  if (roots.length != 1) {
    report.errors.add('expected one top folder, found ${roots.length}: ${roots.join(', ')}');
    return report;
  }
  final root = roots.single;
  report.notes.add('folder: $root');
  Uint8List? bytes(String path) => files['$root/$path']?.readBytes();
  String? text(String path) {
    final b = bytes(path);
    return b == null ? null : utf8.decode(b);
  }

  for (final required in [
    ExportFiles.manifest,
    ExportFiles.labResults,
    ExportFiles.dictionary,
    ExportFiles.checksums,
    ExportFiles.info,
    ExportFiles.readme,
  ]) {
    if (!files.containsKey('$root/$required')) report.errors.add('missing $required');
  }
  if (!report.ok) return report;

  final listed = <String>{};
  for (final line in const LineSplitter().convert(text(ExportFiles.checksums)!)) {
    if (line.trim().isEmpty) continue;
    final match = RegExp(r'^([0-9a-f]{64})  (.+)$').firstMatch(line);
    if (match == null) {
      report.errors.add('bad checksum line: $line');
      continue;
    }
    final path = match.group(2)!;
    listed.add(path);
    final content = bytes(path);
    if (content == null) {
      report.errors.add('listed in checksums but missing: $path');
    } else if (sha256.convert(content).toString() != match.group(1)) {
      report.errors.add('checksum does not match: $path');
    }
  }
  for (final name in files.keys) {
    final path = name.substring(root.length + 1);
    if (path != ExportFiles.checksums && !listed.contains(path)) report.errors.add('not in checksums: $path');
  }
  report.notes.add('${listed.length} checksums verified');

  var wavs = 0;
  for (final name in files.keys.where((n) => n.toLowerCase().endsWith('.wav'))) {
    wavs++;
    try {
      final info = parseWavHeader(files[name]!.readBytes()!);
      if (!info.matchesStudyFormat) report.errors.add('WAV not 44,100 Hz / 16-bit / mono PCM: $name');
      if (!info.sizeMatchesHeader) report.errors.add('WAV size does not match its header: $name');
    } on WavFormatException catch (e) {
      report.errors.add('WAV unreadable: $name (${e.message})');
    }
  }
  report.notes.add('$wavs WAV files checked');

  final info = jsonDecode(text(ExportFiles.info)!) as Map<String, Object?>;
  final isTest = info['is_test_data'] == true;
  if (isTest != root.startsWith('TEST_')) report.errors.add('test flag and folder name disagree');
  if (info['identifiers_included'] != false) report.errors.add('export_info does not say identifiers_included = false');

  final dictionary = parseCsv(text(ExportFiles.dictionary)!);
  final described = {for (final row in dictionary.skip(1)) '${row[0]}/${row[1]}'};
  final identifierKeys = {
    for (final q in visitForm?.questions.values ?? const <Question>[])
      if (q.store == AnswerStore.identifiers) q.key,
  };

  final manifest = parseCsv(text(ExportFiles.manifest)!);
  final labs = parseCsv(text(ExportFiles.labResults)!);
  for (final (file, table) in [(ExportFiles.manifest, manifest), (ExportFiles.labResults, labs)]) {
    final header = table.first;
    for (final column in header) {
      if (!described.contains('$file/$column')) report.errors.add('$file column not in data dictionary: $column');
      if (identifierKeys.contains(column)) report.errors.add('$file has an identifier column: $column');
    }
    for (final row in table.skip(1)) {
      if (row.length != header.length) report.errors.add('$file row has ${row.length} cells, header has ${header.length}');
    }
  }
  for (final row in dictionary.skip(1)) {
    if (identifierKeys.contains(row[1])) report.errors.add('data dictionary lists an identifier: ${row[1]}');
  }

  final testsQuestion = visitForm?.questionWithRole(QuestionRoles.testsPlanned);
  final typeQuestion = labForm?.questionWithRole(QuestionRoles.labTestType);
  bool known(Question q, String column, String code) =>
      q.choice(code) != null || (column != q.key && typeQuestion?.choice(code) != null);
  final coded = <String, Question>{
    for (final form in [?visitForm, ?labForm])
      for (final q in form.questions.values)
        if (q.type.isChoice) q.key: q,
  };
  var codedCells = 0;
  for (final (file, table) in [(ExportFiles.manifest, manifest), (ExportFiles.labResults, labs)]) {
    final header = table.first;
    for (final row in table.skip(1).where((r) => r.length == header.length)) {
      for (var i = 0; i < header.length; i++) {
        final column = header[i];
        final cell = row[i];
        final q = coded[column] ?? (column.startsWith('tests_') && column != testsQuestion?.key ? testsQuestion : null);
        if (q == null || cell.isEmpty || AnswerCodes.reserved.contains(cell)) continue;
        final multi = q.type == QuestionType.multiChoice || q == testsQuestion;
        for (final code in multi ? cell.split(AnswerCodes.listSeparator) : [cell]) {
          codedCells++;
          if (!known(q, column, code)) report.errors.add('$file $column: "$code" is not an allowed code');
        }
      }
    }
  }
  report.notes.add('$codedCells coded answers checked against the forms');

  final header = manifest.first;
  final rows = manifest.skip(1).toList();
  int col(String name) => header.indexOf(name);
  if (rows.length != info['participant_count']) {
    report.errors.add('manifest has ${rows.length} participants, export_info says ${info['participant_count']}');
  }
  for (final name in ['study_id', 'is_test', 'audio_included']) {
    if (col(name) < 0) report.errors.add('manifest has no $name column');
  }
  if (!report.ok) return report;
  for (final name in ['study_id', 'dataset_id']) {
    if (col(name) < 0) continue;
    final seen = <String>{};
    for (final row in rows.where((r) => r.length == header.length)) {
      final value = row[col(name)];
      if (value.isEmpty) report.errors.add('a participant has no $name');
      if (!seen.add(value)) report.errors.add('$name $value is used twice');
    }
  }
  if (col('dataset_id') < 0) report.notes.add('no dataset_id column (made before dataset IDs existed)');
  final cohort = visitForm?.questionWithRole(QuestionRoles.cohort);
  for (final row in rows.where((r) => r.length == header.length)) {
    final id = row[col('study_id')];
    if ((row[col('is_test')] == 'yes') != isTest) report.errors.add('$id: test and study data are mixed');
    final categories = {
      for (final parts in files.keys.map((n) => n.split('/')))
        if (parts.length > 3 && parts[2] == id) parts[1],
    };
    if (categories.length != 1) {
      report.errors.add('$id: expected in one category folder, found in ${categories.length}: ${categories.join(', ')}');
      continue;
    }
    final folder = '${categories.single}/$id';
    if (cohort != null && col(cohort.key) >= 0) {
      final expected = cohort.choice(row[col(cohort.key)])?.folder ?? ExportFiles.noCategory;
      if (categories.single != expected) report.errors.add('$id: is in ${categories.single}, should be in $expected');
    }
    if (col('folder') >= 0 && row[col('folder')] != folder) {
      report.errors.add('$id: manifest says ${row[col('folder')]}, the files are in $folder');
    }
    for (final f in [ExportFiles.visitJson, ExportFiles.labsJson]) {
      if (!files.containsKey('$root/$folder/$f')) report.errors.add('$id: missing $f');
    }
    final hasAudio = files.keys.any((n) => n.startsWith('$root/$folder/cough/'));
    if (hasAudio && row[col('audio_included')] != 'yes') report.errors.add('$id: audio present without consent');
    final visit = jsonDecode(text('$folder/${ExportFiles.visitJson}') ?? '{}') as Map<String, Object?>;
    for (final a in (visit['answers'] as List?) ?? const []) {
      if (identifierKeys.contains((a as Map)['key'])) report.errors.add('$id: visit.json has an identifier answer');
    }
  }
  report.notes.add('${rows.length} participants, ${labs.length - 1} lab tests');
  return report;
}
