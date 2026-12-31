import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:ai4tb_collect/core/auth/roles.dart';
import 'package:ai4tb_collect/core/context/app_context.dart';
import 'package:ai4tb_collect/core/db/amend_repository.dart';
import 'package:ai4tb_collect/core/db/app_database.dart';
import 'package:ai4tb_collect/core/db/audio_repository.dart';
import 'package:ai4tb_collect/core/db/audit_repository.dart';
import 'package:ai4tb_collect/core/db/lab_repository.dart';
import 'package:ai4tb_collect/core/db/test_data_cleaner.dart';
import 'package:ai4tb_collect/core/db/visit_repository.dart';
import 'package:ai4tb_collect/core/db/xray_repository.dart';
import 'package:ai4tb_collect/core/export/csv.dart';
import 'package:ai4tb_collect/core/export/dataset_exporter.dart';
import 'package:ai4tb_collect/core/export/export_check.dart';
import 'package:ai4tb_collect/core/export/large_zip.dart';
import 'package:ai4tb_collect/core/forms/form_definition.dart';
import 'package:ai4tb_collect/core/forms/form_providers.dart';
import 'package:ai4tb_collect/core/storage/media_dirs.dart';
import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import '../../helpers/rows.dart';
import '../../helpers/test_db.dart';
import '../../helpers/wav_builder.dart';

final _visitForm = FormDefinition.parse(File(visitFormAsset).readAsStringSync());
final _labForm = FormDefinition.parse(File(labFormAsset).readAsStringSync());

const _realContext = AppContext(
  siteCode: 'HUB',
  deviceId: 'device-1',
  deviceModel: 'Test Phone',
  androidVersion: '16',
  appVersion: '1.0.0+1',
  operatorId: 'DEV',
  isTest: false,
  role: WorkerRoles.admin,
  registered: true,
);

const _stamp = AuditStamp(operatorId: 'DEV', deviceId: 'device-1', appVersion: '1', reason: EntryReasons.firstEntry, isAdmin: true);

/// Identifier values that must never appear anywhere in an export.
const _secrets = ['OPD-SECRET-77', '9876543210', 'NIK-SECRET-5'];

Map<String, String> _answers({required String audio}) => {
  'cohort': 'A',
  'recruitment_source': 'opd',
  'consent_written': 'yes',
  'consent_serial': 'CF-1',
  'consent_given_by': 'self',
  'consent_audio_storage': audio,
  'consent_future_research': 'no',
  'age_years': '45',
  'sex': 'male',
  'height_cm': '165',
  'weight_kg': '58',
  'bmi': '21.3',
  'cough': 'yes',
  'cough_days': '21',
  'fever': 'no',
  'other_symptoms': 'not_answered',
  'xray_available': 'yes',
  'tests_planned': 'cbnaat;afb_smear',
};

void main() {
  late AppDatabase db;
  late Directory root;
  late MediaDirs dirs;
  late VisitRepository visits;

  setUp(() async {
    db = memoryDatabase();
    root = Directory.systemTemp.createTempSync('ai4tb_export');
    dirs = MediaDirs.under(root.path);
    await dirs.recordings.create(recursive: true);
    await dirs.xray.create(recursive: true);
    visits = VisitRepository(db);
  });

  tearDown(() async {
    await db.close();
    root.deleteSync(recursive: true);
  });

  DatasetExporter exporter() => DatasetExporter(
    db: db,
    dirs: dirs,
    visitForm: _visitForm,
    labForm: _labForm,
    clock: () => DateTime(2026, 11, 17, 15, 30, 12),
  );

  Future<VisitRow> finished({AppContext context = testAppContext, String audio = 'yes'}) async {
    final v = await visits.createVisit(context: context, formId: 'visit', formVersion: _visitForm.version);
    final studyId = await visits.assignStudyId(v.id, cohort: 'A');
    for (final e in _answers(audio: audio).entries) {
      await visits.saveAnswer(visitId: v.id, key: e.key, value: e.value, formVersion: _visitForm.version);
    }
    await visits.saveIdentifier(visitId: v.id, studyId: studyId, key: 'hospital_reg_no', value: _secrets[0]);
    await visits.saveIdentifier(visitId: v.id, studyId: studyId, key: 'contact_phone', value: _secrets[1]);
    await visits.saveIdentifier(visitId: v.id, studyId: studyId, key: 'nikshay_id', value: _secrets[2]);
    await visits.completeVisit(v.id, finishStep: 10);
    return (await visits.visit(v.id))!;
  }

  /// Writes a real WAV file and its database row, as the cough step would.
  Future<Uint8List> recording(VisitRow v, String id, String type, {String? ambientId}) async {
    final bytes = buildWav(samples: List<int>.generate(4410, (i) => (i * 37) % 2000 - 1000));
    final row = attemptRow(v, id, type);
    await File(p.join(dirs.recordings.path, row.fileName.value)).writeAsBytes(bytes);
    await AudioRepository(db).addCough(
      row.copyWith(sha256: Value(sha256.convert(bytes).toString()), ambientAttemptId: Value(ambientId)),
    );
    return bytes;
  }

  Future<Uint8List> xray(VisitRow v, int n, {bool keep = true}) async {
    final bytes = Uint8List.fromList(List<int>.generate(3000 + n, (i) => (i * 13 + n) % 256));
    final name = '${v.studyId}_xray_$n.dcm';
    await File(p.join(dirs.xray.path, name)).writeAsBytes(bytes);
    await XrayRepository(db).add(
      XrayFilesCompanion.insert(
        id: 'x$n${v.id}',
        visitId: v.id,
        studyId: v.studyId!,
        fileNumber: n,
        fileName: name,
        extension: 'dcm',
        sourceType: 'digital_file',
        sizeBytes: bytes.length,
        sha256: sha256.convert(bytes).toString(),
        mayContainIdentifiers: true,
        status: XrayStatus.kept,
        addedAt: DateTime.utc(2026, 11, 17),
        formVersion: 'v',
        operatorId: 'DEV',
        isTest: v.isTest,
      ),
    );
    if (!keep) await XrayRepository(db).reject('x$n${v.id}', XrayRejectReasons.wrongFile);
    return bytes;
  }

  Archive unzip(ExportResult r) => ZipDecoder().decodeBytes(r.file.readAsBytesSync());

  String text(Archive a, String path) => utf8.decode(a.files.firstWhere((f) => f.name.endsWith('/$path')).readBytes()!);

  Map<String, String> row(List<List<String>> table, String studyId) {
    final header = table.first;
    final r = table.skip(1).firstWhere((r) => r[table.first.indexOf('study_id')] == studyId);
    return {for (var i = 0; i < header.length; i++) header[i]: r[i]};
  }

  test('a test export has the agreed layout, passes every check, and contains no identifiers', () async {
    final a = await finished();
    final ambient = await recording(a, 'amb1', AttemptType.ambient);
    final cough = await recording(a, 'c1', AttemptType.solicited, ambientId: 'amb1');
    await AudioRepository(db).accept('c1');
    final xrayKept = await xray(a, 1);
    await xray(a, 2, keep: false);
    final labs = LabRepository(db);
    await labs.addTest(
      studyId: a.studyId!,
      formId: 'labs',
      formVersion: _labForm.version,
      values: {'lab_test_type': 'cbnaat', 'lab_result': 'mtb_detected', 'lab_rif_resistance': 'not_detected'},
      summaryKey: 'lab_test_type',
      stamp: _stamp,
    );
    await labs.saveClassification(
      studyId: a.studyId!,
      formId: 'labs',
      formVersion: _labForm.version,
      values: {'xray_read': 'not_read', 'final_classification': 'confirmed_ptb'},
      summaryKey: 'final_classification',
      stamp: _stamp,
    );
    await labs.addTestLater(studyId: a.studyId!, testCode: 'culture', formVersion: _labForm.version, stamp: _stamp);
    final mistake = await labs.addTestLater(
      studyId: a.studyId!,
      testCode: 'truenat',
      formVersion: _labForm.version,
      stamp: _stamp,
    );
    await labs.setAsideAddedTest(mistake.id, _stamp.copyWithReason('entered_by_mistake'));

    final b = await finished(audio: 'no');
    await recording(b, 'cb1', AttemptType.solicited);
    await AmendRepository(db).exclude(b.studyId!, _stamp.copyWithReason('duplicate'));

    await visits.createVisit(context: testAppContext, formId: 'visit', formVersion: 'v');
    final real = await finished(context: _realContext);

    final preview = await exporter().preview(test: true);
    expect((preview.participants, preview.excluded, preview.unfinished), (2, 1, 1));

    final result = await exporter().export(test: true, includeXray: true, context: testAppContext);
    expect(p.basename(result.file.path), 'TEST_export_HUB_2026-11-17_153012.zip');
    expect(result.folderName, 'TEST_export_HUB_2026-11-17');
    expect(result.participants, 2);
    expect(result.problems, isEmpty);
    expect(result.audioWithheld, 1);

    final archive = unzip(result);
    final report = checkExport(archive, visitForm: _visitForm, labForm: _labForm);
    expect(report.errors, isEmpty);

    final names = [for (final f in archive.files) f.name];
    final ida = a.studyId!;
    final idb = b.studyId!;
    expect(
      names,
      containsAll([
        'TEST_export_HUB_2026-11-17/manifest.csv',
        'TEST_export_HUB_2026-11-17/data_dictionary.csv',
        'TEST_export_HUB_2026-11-17/lab_results.csv',
        'TEST_export_HUB_2026-11-17/checksums.sha256',
        'TEST_export_HUB_2026-11-17/export_info.json',
        'TEST_export_HUB_2026-11-17/confirmed_tb/$ida/visit.json',
        'TEST_export_HUB_2026-11-17/confirmed_tb/$ida/labs.json',
        'TEST_export_HUB_2026-11-17/confirmed_tb/$ida/cough/${ida}_ambient_a1.wav',
        'TEST_export_HUB_2026-11-17/confirmed_tb/$ida/cough/${ida}_solicited_a1.wav',
        'TEST_export_HUB_2026-11-17/confirmed_tb/$ida/xray/${ida}_xray_1.dcm',
        'TEST_export_HUB_2026-11-17/confirmed_tb/$idb/visit.json',
      ]),
    );
    expect(names.where((n) => n.contains('${ida}_xray_2')), isEmpty, reason: 'a set-aside X-ray is not exported');
    expect(names.where((n) => n.contains('/$idb/cough/')), isEmpty, reason: 'no audio without consent');
    expect(names.where((n) => n.contains('/${real.studyId!}/')), isEmpty, reason: 'study data is not in a test export');

    Uint8List file(String end) => archive.files.firstWhere((f) => f.name.endsWith(end)).readBytes()!;
    expect(file('${ida}_solicited_a1.wav'), cough, reason: 'audio is copied byte for byte');
    expect(file('${ida}_ambient_a1.wav'), ambient);
    expect(file('${ida}_xray_1.dcm'), xrayKept, reason: 'X-rays are copied byte for byte');

    for (final f in archive.files.where((f) => f.isFile)) {
      final content = latin1.decode(f.readBytes()!, allowInvalid: true);
      for (final secret in _secrets) {
        expect(content.contains(secret), isFalse, reason: '${f.name} contains an identifier');
      }
    }

    final manifest = parseCsv(text(archive, 'manifest.csv'));
    expect(manifest, hasLength(3));
    for (final key in ['hospital_reg_no', 'contact_phone', 'nikshay_id']) {
      expect(manifest.first, isNot(contains(key)));
    }
    final ra = row(manifest, ida);
    expect(ra['is_test'], 'yes');
    expect(ra['excluded'], 'no');
    expect(ra['fever'], 'no');
    expect(ra['fever_days'], 'not_applicable');
    expect(ra['other_symptoms'], 'not_answered');
    expect(ra['spo2'], 'not_answered');
    expect(ra['consent_future_research'], 'no');
    expect(ra['audio_included'], 'yes');
    expect(ra['cough_file'], '${ida}_solicited_a1.wav');
    expect(ra['cough_status'], AttemptStatus.accepted);
    expect(ra['ambient_file'], '${ida}_ambient_a1.wav');
    expect(ra['xray_files_included'], '1');
    expect(ra['xray_may_contain_identifiers'], 'yes');
    expect(ra['lab_tests_count'], '1');
    expect(ra['tests_planned'], 'cbnaat;afb_smear');
    expect(ra['tests_added_later'], 'culture', reason: 'a test added by mistake is left out');
    expect(ra['tests_waiting'], 'afb_smear;culture', reason: 'CBNAAT has its report');
    expect(ra['contact_phone'], isNull, reason: 'identifier questions are never columns');
    expect(ra['lab_status'], 'classified');
    expect(ra['final_classification'], 'confirmed_ptb');
    expect(ra['xray_read'], 'not_read');
    expect(ra['xray_read_date'], 'not_applicable', reason: 'shown only when the X-ray was read');

    final rb = row(manifest, idb);
    expect(rb['excluded'], 'yes');
    expect(rb['excluded_reason'], 'duplicate');
    expect(rb['audio_included'], 'no');
    expect(rb['env_room_quiet'], 'not_applicable', reason: 'the cough step was skipped');
    expect(rb['lab_status'], 'pending');
    expect(rb['final_classification'], '');

    final labRows = parseCsv(text(archive, 'lab_results.csv'));
    expect(labRows, hasLength(2));
    final lab = row(labRows, ida);
    expect(lab['lab_result'], 'mtb_detected');
    expect(lab['lab_culture_result'], 'not_applicable');
    expect(lab['lab_notes'], 'not_asked', reason: 'lab notes were removed in lab form 1.2.0');

    final labsJson = jsonDecode(text(archive, 'confirmed_tb/$ida/labs.json')) as Map<String, Object?>;
    expect(labsJson['tests_waiting'], ['afb_smear', 'culture']);

    final visitJson = jsonDecode(text(archive, 'confirmed_tb/$ida/visit.json')) as Map<String, Object?>;
    expect((visitJson['recordings'] as List), hasLength(2));
    expect(visitJson['values'], containsPair('fever_days', 'not_applicable'));
    final bJson = jsonDecode(text(archive, 'confirmed_tb/$idb/visit.json')) as Map<String, Object?>;
    expect(bJson['recordings'], isEmpty);
    expect(bJson['audio_left_out'], 'no_consent_to_store_audio');
    expect((bJson['change_history'] as List).single, containsPair('action', AuditActions.participantExcluded));

    final info = jsonDecode(text(archive, 'export_info.json')) as Map<String, Object?>;
    expect(info['is_test_data'], isTrue);
    expect(info['participant_count'], 2);
    expect(info['identifiers_included'], isFalse);
    expect(info['not_included'], {'unfinished_visits': 1});
    expect(info['audio_withheld_no_consent'], 1);

    final dictionary = parseCsv(text(archive, 'data_dictionary.csv'));
    final age = dictionary.firstWhere((r) => r[1] == 'age_years');
    expect(age[2], 'Age');
    expect(age[3], 'வயது');
    expect(age[6], 'years');

    expect((await visits.participant(ida))!.exportedAt, isNotNull);
    expect((await visits.participant(idb))!.exportedAt, isNotNull);
    expect((await visits.participant(real.studyId!))!.exportedAt, isNull);
    final exports = await db.select(db.exports).get();
    expect(exports.single.isTest, isTrue);
    expect(exports.single.participantCount, 2);
    expect(exports.single.sha256, sha256.convert(result.file.readAsBytesSync()).toString());
    expect(await ExportRepository(db).watchNotExported(test: true).first, 0);
    expect(await ExportRepository(db).watchNotExported(test: false).first, 1);
  });

  test('study data goes into its own export; X-ray files can be left out', () async {
    await finished();
    final real = await finished(context: _realContext);
    await xray(real, 1);

    final result = await exporter().export(test: false, includeXray: false, context: _realContext);
    expect(result.folderName, 'export_HUB_2026-11-17');
    final archive = unzip(result);
    expect(checkExport(archive, visitForm: _visitForm, labForm: _labForm).errors, isEmpty);
    final manifest = parseCsv(text(archive, 'manifest.csv'));
    expect(manifest.skip(1).map((r) => (r[0], r[1])), [('AI4TB-0001', real.studyId)]);
    expect(row(manifest, real.studyId!)['xray_files_included'], '0');
    expect(archive.files.where((f) => f.name.contains('/xray/')), isEmpty);
    expect(jsonDecode(text(archive, 'export_info.json')), containsPair('xray_files_included', false));
  });

  test('a file that changed after it was saved is reported; a missing one too', () async {
    final a = await finished();
    await recording(a, 'c1', AttemptType.solicited);
    await AudioRepository(db).accept('c1');
    await xray(a, 1);
    await File(p.join(dirs.recordings.path, '${a.studyId}_solicited_a1.wav')).writeAsBytes([1, 2, 3], mode: FileMode.append);
    await File(p.join(dirs.xray.path, '${a.studyId}_xray_1.dcm')).delete();

    final result = await exporter().export(test: true, includeXray: true, context: testAppContext);
    expect(result.problems.map((pr) => (pr.kind, pr.file)), [
      (ExportProblemKinds.checksumMismatch, 'confirmed_tb/${a.studyId}/cough/${a.studyId}_solicited_a1.wav'),
      (ExportProblemKinds.missingFile, 'confirmed_tb/${a.studyId}/xray/${a.studyId}_xray_1.dcm'),
    ]);
    final info = jsonDecode(text(unzip(result), 'export_info.json')) as Map<String, Object?>;
    expect(info['problems'], hasLength(2));
    expect((await db.select(db.exports).getSingle()).problems, contains('checksum_mismatch'));
  });

  test('nothing to export without a finished visit; no half-made files are left behind', () async {
    await visits.createVisit(context: testAppContext, formId: 'visit', formVersion: 'v');
    await expectLater(
      exporter().export(test: true, includeXray: true, context: testAppContext),
      throwsA(isA<NothingToExport>()),
    );
    expect(await db.select(db.exports).get(), isEmpty);
  });

  test('the check finds a changed file, a missing checksum line and a mixed-in participant', () async {
    await finished();
    final good = unzip(await exporter().export(test: true, includeXray: true, context: testAppContext));
    final tampered = Archive();
    for (final f in good.files) {
      if (f.name.endsWith('manifest.csv')) {
        final changed = '${utf8.decode(f.readBytes()!)}TEST-HUB-9999\r\n';
        tampered.add(ArchiveFile.bytes(f.name, utf8.encode(changed)));
      } else if (!f.name.endsWith('labs.json')) {
        tampered.add(ArchiveFile.bytes(f.name, f.readBytes()!));
      }
    }
    final errors = checkExport(tampered, visitForm: _visitForm).errors.join('\n');
    expect(errors, contains('checksum does not match: manifest.csv'));
    expect(errors, contains('listed in checksums but missing'));
    expect(errors, contains('manifest has 2 participants, export_info says 1'));
  });

  test('the check finds a code that is not in the form', () async {
    await finished();
    final good = unzip(await exporter().export(test: true, includeXray: true, context: testAppContext));
    final changed = Archive();
    for (final f in good.files) {
      var bytes = f.readBytes()!;
      if (f.name.endsWith('manifest.csv')) {
        bytes = utf8.encode(utf8.decode(bytes).replaceFirst('cbnaat;afb_smear', 'cbnaat;sputum_smear'));
      }
      changed.add(ArchiveFile.bytes(f.name, bytes));
    }
    expect(checkExport(good, visitForm: _visitForm, labForm: _labForm).errors, isEmpty);
    final errors = checkExport(changed, visitForm: _visitForm, labForm: _labForm).errors.join('\n');
    expect(errors, contains('manifest.csv tests_planned: "sputum_smear" is not an allowed code'));
  });

  test('the check finds a participant in the wrong category folder, or in two', () async {
    final v = await finished();
    final good = unzip(await exporter().export(test: true, includeXray: true, context: testAppContext));
    String errors({required bool copy}) {
      final changed = Archive();
      for (final f in good.files) {
        if (f.name.endsWith(ExportFiles.checksums)) {
          final sums = utf8.decode(f.readBytes()!);
          final moved = sums.replaceAll('  confirmed_tb/', '  healthy_control/');
          changed.add(ArchiveFile.bytes(f.name, utf8.encode(copy ? '$sums$moved' : moved)));
          continue;
        }
        final other = f.name.replaceFirst('/confirmed_tb/', '/healthy_control/');
        if (copy || other == f.name) changed.add(ArchiveFile.bytes(f.name, f.readBytes()!));
        if (other != f.name) changed.add(ArchiveFile.bytes(other, f.readBytes()!));
      }
      return checkExport(changed, visitForm: _visitForm).errors.join('\n');
    }

    expect(errors(copy: false), contains('${v.studyId}: is in healthy_control, should be in confirmed_tb'));
    expect(errors(copy: true), contains('${v.studyId}: expected in one category folder, found in 2'));
  });

  test('deleting test data removes test export files; study-data exports are kept', () async {
    await finished();
    await finished(context: _realContext);
    final testExport = await exporter().export(test: true, includeXray: true, context: testAppContext);
    final studyExport = await exporter().export(test: false, includeXray: true, context: _realContext);

    await TestDataCleaner(db, dirs).deleteAllTestData(adminStamp);
    expect(testExport.file.existsSync(), isFalse);
    expect(studyExport.file.existsSync(), isTrue);
    expect((await db.select(db.exports).get()).map((e) => e.isTest), [false]);
  });

  test('the end of a ZIP over 4 GB is put right for Windows; a normal ZIP is not touched', () {
    final zip = File(p.join(root.path, 'big.zip'));
    final end = [0x50, 0x4b, 5, 6, 0, 0, 0xff, 0xff, for (var i = 0; i < 12; i++) 0xff, 0, 0];
    zip.writeAsBytesSync([1, 2, 3, ...end]);
    repairLargeZip(zip);
    expect(zip.readAsBytesSync(), [1, 2, 3, ...end]..fillRange(9, 11, 0));

    final normal = ZipEncoder().encode(Archive()..addFile(ArchiveFile.string('a.txt', 'a')));
    zip.writeAsBytesSync(normal);
    repairLargeZip(zip);
    expect(zip.readAsBytesSync(), normal);
  });

  test('csv cells with commas, quotes and line breaks survive a round trip', () {
    final doc = csvDocument(['a', 'b'], [
      ['x, y', 'say "hi"'],
      ['line\nbreak', null],
    ]);
    expect(doc.startsWith('﻿'), isTrue);
    expect(parseCsv(doc), [
      ['a', 'b'],
      ['x, y', 'say "hi"'],
      ['line\nbreak', ''],
    ]);
  });
}

extension on AuditStamp {
  AuditStamp copyWithReason(String reason) =>
      AuditStamp(operatorId: operatorId, deviceId: deviceId, appVersion: appVersion, reason: reason, isAdmin: isAdmin);
}
