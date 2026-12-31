import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:ai4tb_collect/core/auth/roles.dart';
import 'package:ai4tb_collect/core/cloud/cloud_store.dart';
import 'package:ai4tb_collect/core/cloud/dataset_uploader.dart';
import 'package:ai4tb_collect/core/context/app_context.dart';
import 'package:ai4tb_collect/core/db/amend_repository.dart';
import 'package:ai4tb_collect/core/db/app_database.dart';
import 'package:ai4tb_collect/core/db/audio_repository.dart';
import 'package:ai4tb_collect/core/db/audit_repository.dart';
import 'package:ai4tb_collect/core/db/participant_deleter.dart';
import 'package:ai4tb_collect/core/db/settings_store.dart';
import 'package:ai4tb_collect/core/db/visit_repository.dart';
import 'package:ai4tb_collect/core/db/xray_repository.dart';
import 'package:ai4tb_collect/core/export/dataset_exporter.dart';
import 'package:ai4tb_collect/core/export/export_check.dart';
import 'package:ai4tb_collect/core/forms/form_definition.dart';
import 'package:ai4tb_collect/core/forms/form_providers.dart';
import 'package:ai4tb_collect/core/storage/media_dirs.dart';
import 'package:archive/archive.dart' show Archive, ArchiveFile;
import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import '../../helpers/fake_cloud.dart';
import '../../helpers/rows.dart';
import '../../helpers/test_db.dart';
import '../../helpers/wav_builder.dart';

final _visitForm = FormDefinition.parse(File(visitFormAsset).readAsStringSync());
final _labForm = FormDefinition.parse(File(labFormAsset).readAsStringSync());

const _secret = 'OPD-SECRET-77';
const _root = 'AI4TB/TEST/TEST_HUB_device-1';

void main() {
  late AppDatabase db;
  late Directory dir;
  late MediaDirs dirs;
  late VisitRepository visits;
  late FakeCloud cloud;

  setUp(() async {
    db = memoryDatabase();
    dir = Directory.systemTemp.createTempSync('ai4tb_upload');
    dirs = MediaDirs.under(dir.path);
    await dirs.recordings.create(recursive: true);
    await dirs.xray.create(recursive: true);
    visits = VisitRepository(db);
    cloud = FakeCloud();
    await SettingsStore(db).set(SettingKeys.cloudFolder, 'HUB_device-1');
  });

  tearDown(() async {
    await db.close();
    dir.deleteSync(recursive: true);
  });

  DatasetUploader uploader() => DatasetUploader(
    db: db,
    exporter: DatasetExporter(db: db, dirs: dirs, visitForm: _visitForm, labForm: _labForm),
    store: cloud,
    clock: () => DateTime.utc(2026, 11, 21, 9, 30),
    wait: (_) async {},
  );

  Future<UploadResult> upload({AppContext context = testAppContext, bool includeXray = true}) =>
      uploader().upload(test: true, includeXray: includeXray, context: context);

  Future<VisitRow> finished(String cohort, {AppContext context = testAppContext}) async {
    final v = await visits.createVisit(context: context, formId: 'visit', formVersion: _visitForm.version);
    final studyId = await visits.assignStudyId(v.id, cohort: cohort);
    for (final e in {
      'cohort': cohort,
      'consent_written': 'yes',
      'consent_audio_storage': 'yes',
      'age_years': '40',
    }.entries) {
      await visits.saveAnswer(visitId: v.id, key: e.key, value: e.value, formVersion: _visitForm.version);
    }
    await visits.saveIdentifier(visitId: v.id, studyId: studyId, key: 'hospital_reg_no', value: _secret);
    await visits.completeVisit(v.id, finishStep: 10);
    return (await visits.visit(v.id))!;
  }

  Future<File> recording(VisitRow v, String id) async {
    final bytes = buildWav(samples: List<int>.generate(4410, (i) => (i * 37) % 2000 - 1000));
    final row = attemptRow(v, id, AttemptType.solicited);
    final file = File(p.join(dirs.recordings.path, row.fileName.value));
    await file.writeAsBytes(bytes);
    await AudioRepository(db).addCough(row.copyWith(sha256: Value(sha256.convert(bytes).toString())));
    await AudioRepository(db).accept(id);
    return file;
  }

  Future<File> xray(VisitRow v, int n) async {
    final bytes = Uint8List.fromList(List<int>.generate(3000 + n, (i) => (i * 13 + n) % 256));
    final name = '${v.studyId}_xray_$n.dcm';
    final file = File(p.join(dirs.xray.path, name));
    await file.writeAsBytes(bytes);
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
        addedAt: DateTime.utc(2026, 11, 21),
        formVersion: 'v',
        operatorId: 'DEV',
        isTest: v.isTest,
      ),
    );
    return file;
  }

  /// The cloud folder as a downloaded ZIP would hold it, for the same check as an export.
  Archive downloaded() {
    final name = _root.split('/').last;
    final archive = Archive();
    for (final MapEntry(:key, :value) in cloud.under(_root).entries) {
      archive.addFile(ArchiveFile.bytes('$name/$key', value));
    }
    return archive;
  }

  test(
    'the first upload sends the whole dataset in the export layout, passes the export check, and deletes nothing',
    () async {
      final a = await finished('A');
      final cough = await recording(a, 'c1');
      final x = await xray(a, 1);
      await finished('B');

      final result = await upload();
      expect(result.complete, isTrue);
      expect(result.root, _root);
      expect(result.participants, 2);
      expect(result.participantsChanged, 2);
      expect(result.replaced, 0);
      expect(result.alreadyThere, 0);

      final onCloud = cloud.under(_root);
      expect(
        onCloud.keys,
        containsAll([
          ExportFiles.manifest,
          ExportFiles.labResults,
          ExportFiles.dictionary,
          ExportFiles.readme,
          ExportFiles.checksums,
          ExportFiles.info,
          'confirmed_tb/${a.studyId}/visit.json',
          'confirmed_tb/${a.studyId}/labs.json',
          'confirmed_tb/${a.studyId}/cough/${p.basename(cough.path)}',
          'confirmed_tb/${a.studyId}/xray/${p.basename(x.path)}',
          'uploads/upload_2026-11-21_093000Z.json',
        ]),
      );
      expect(onCloud['confirmed_tb/${a.studyId}/xray/${p.basename(x.path)}'], x.readAsBytesSync());
      expect(onCloud.values.any((b) => utf8.decode(b, allowMalformed: true).contains(_secret)), isFalse);
      expect(checkExport(downloaded(), visitForm: _visitForm).errors, isEmpty);
      expect(
        cloud.puts.indexOf(ExportFiles.manifest),
        greaterThan(cloud.puts.indexOf('confirmed_tb/${a.studyId}/visit.json')),
      );
      expect(cloud.puts.last, ExportFiles.checksums);

      expect(cough.existsSync() && x.existsSync(), isTrue);
      expect((await db.select(db.audioAttempts).get()), hasLength(1));
      final logged = (await AuditRepository(db).all(actions: {AuditActions.uploadDone})).single;
      expect(logged.target, _root);
      expect(logged.newValue, '${result.sent}');
      final pending = await uploader().pending(test: true, includeXray: true, context: testAppContext);
      expect(pending.files, 0);
      expect(pending.lastUpload, DateTime.utc(2026, 11, 21, 9, 30));
    },
  );

  test(
    'an X-ray added after an upload: only the new file and the changed CSV/JSON go up, replacing their copies',
    () async {
      final a = await finished('A');
      await recording(a, 'c1');
      await finished('B');
      await upload();

      final again = await upload();
      expect(again.sent + again.replaced, 0);
      expect(again.complete, isTrue);

      final manifestId = cloud.files['$_root/${ExportFiles.manifest}']!.id;
      final x = await xray(a, 1);
      final pending = await uploader().pending(test: true, includeXray: true, context: testAppContext);
      expect(pending.participantsChanged, 1);
      expect(pending.files, 3);

      cloud.puts.clear();
      final result = await upload();
      expect(result.sent, 1);
      expect(result.replaced, 2);
      expect(result.participantsChanged, 1);
      expect(cloud.puts.where((path) => path.endsWith('.wav')), isEmpty);
      expect(cloud.under(_root)['confirmed_tb/${a.studyId}/xray/${p.basename(x.path)}'], x.readAsBytesSync());
      expect(cloud.files['$_root/${ExportFiles.manifest}']!.id, manifestId);
      expect(utf8.decode(cloud.under(_root)[ExportFiles.manifest]!), contains(p.basename(x.path)));
      expect(checkExport(downloaded(), visitForm: _visitForm).errors, isEmpty);
      expect(cloud.under(_root).keys.where((k) => k.startsWith('uploads/')), hasLength(1));
    },
  );

  Future<void> correctGroup(VisitRow v, String from, String to) => AmendRepository(db).amendAnswers(
    visitId: v.id,
    formVersion: _visitForm.version,
    changes: [AnswerChange(key: 'cohort', oldValue: from, newValue: to, isCohort: true)],
    stamp: const AuditStamp(operatorId: 'DEV', deviceId: 'd', appVersion: '1', reason: 'typing_mistake'),
  );

  Set<String> foldersOf(VisitRow v) => {
    for (final parts in cloud.under(_root).keys.map((k) => k.split('/')))
      if (parts.length > 2 && parts[1] == v.studyId) parts[0],
  };

  test('a corrected study group moves the participant to the right category, without sending the sound again', () async {
    final a = await finished('A');
    final cough = await recording(a, 'c1');
    final b = await finished('B');
    await upload();
    expect(foldersOf(a), {'confirmed_tb'});
    expect(foldersOf(b), {'presumptive_tb'});

    await correctGroup(a, 'A', 'C');
    final pending = await uploader().pending(test: true, includeXray: true, context: testAppContext);
    expect((pending.files, pending.participantsChanged), (2, 1), reason: 'visit.json and manifest.csv');

    cloud.puts.clear();
    final result = await upload();
    expect((result.complete, result.moved, result.sent, result.replaced), (true, 1, 0, 2));
    expect(cloud.moves, [('confirmed_tb/${a.studyId}', 'other_respiratory/${a.studyId}')]);
    expect(cloud.puts.where((path) => path.endsWith('.wav')), isEmpty);
    expect(foldersOf(a), {'other_respiratory'});
    expect(foldersOf(b), {'presumptive_tb'});
    expect(
      cloud.under(_root)['other_respiratory/${a.studyId}/cough/${p.basename(cough.path)}'],
      cough.readAsBytesSync(),
    );
    expect(checkExport(downloaded(), visitForm: _visitForm).errors, isEmpty);

    final again = await upload();
    expect((again.moved, again.sent, again.replaced), (0, 0, 0));
  });

  test('a move that fails never leaves a participant in two categories, and is tried again', () async {
    final a = await finished('A');
    await recording(a, 'c1');
    await upload();
    await correctGroup(a, 'A', 'D');

    cloud.failMove = const CloudUnavailable('offline');
    cloud.puts.clear();
    expect((await upload()).stoppedBecause, UploadStops.offline);
    expect(cloud.puts, isEmpty);
    expect(foldersOf(a), {'confirmed_tb'});

    cloud.failMove = const CloudRejected(403, 'no');
    final refused = await upload();
    expect(refused.complete, isFalse);
    expect(refused.failed.single.path, 'confirmed_tb/${a.studyId}');
    expect(foldersOf(a), {'confirmed_tb'});

    cloud.failMove = null;
    expect((await upload()).complete, isTrue);
    expect(foldersOf(a), {'healthy_control'});
    expect(checkExport(downloaded(), visitForm: _visitForm).errors, isEmpty);
  });

  test('when the connection drops, the next upload carries on with only what is missing', () async {
    final a = await finished('A');
    await recording(a, 'c1');
    await xray(a, 1);
    await finished('B');
    cloud.failAfter = 2;

    final first = await upload();
    expect(first.stoppedBecause, UploadStops.offline);
    expect(first.sent, 2);
    expect(cloud.under(_root).containsKey(ExportFiles.manifest), isFalse);
    final pending = await uploader().pending(test: true, includeXray: true, context: testAppContext);
    expect(pending.files, greaterThan(0));

    cloud
      ..failAfter = null
      ..puts.clear();
    final second = await upload();
    expect(second.complete, isTrue);
    expect(second.alreadyThere, 2);
    expect(cloud.puts.where((path) => path.endsWith('.wav') || path.endsWith('.dcm')), isEmpty);
    expect(checkExport(downloaded(), visitForm: _visitForm).errors, isEmpty);
  });

  test('an upload cut off half-way (app closed by the phone): the uploaded participant\'s ID is never given out again', () async {
    const study = AppContext(
      siteCode: 'HUB',
      deviceId: 'device-1',
      deviceModel: 'Test Phone',
      androidVersion: '16 (API 36)',
      appVersion: '1.0.0+1',
      operatorId: 'W-01',
      role: WorkerRoles.admin,
      registered: true,
      isTest: false,
    );
    final a = await finished('A', context: study);
    final deleter = ParticipantDeleter(db, dirs);
    final participant = (await deleter.find(a.studyId!))!;
    expect(await deleter.idCanBeFreed(participant), isTrue);

    await expectLater(
      uploader().upload(
        test: false,
        includeXray: true,
        context: study,
        onProgress: (p) => p.filesDone == 2 ? throw StateError('app closed') : null,
      ),
      throwsStateError,
    );
    expect(cloud.puts, hasLength(2));
    expect(await deleter.idCanBeFreed(participant), isFalse);

    final pending = await uploader().pending(test: false, includeXray: true, context: study);
    expect(pending.files, greaterThan(0));
    expect(pending.lastUpload, isNull);

    expect((await uploader().upload(test: false, includeXray: true, context: study)).complete, isTrue);
    expect((await uploader().pending(test: false, includeXray: true, context: study)).files, 0);
  });

  test('every copy is checked: a damaged one is sent again, one that stays wrong is listed', () async {
    final a = await finished('A');
    final cough = await recording(a, 'c1');
    final wav = 'confirmed_tb/${a.studyId}/cough/${p.basename(cough.path)}';
    cloud.garble[wav] = 1;

    final once = await upload();
    expect(once.complete, isTrue);
    expect(cloud.under(_root)[wav], cough.readAsBytesSync());

    final b = await finished('B');
    final other = await recording(b, 'c2');
    final bad = 'presumptive_tb/${b.studyId}/cough/${p.basename(other.path)}';
    cloud.garble[bad] = 99;
    final result = await upload();
    expect(result.complete, isFalse);
    expect(result.failed.single.path, bad);
    expect(jsonDecode(utf8.decode(cloud.under(_root)[ExportFiles.info]!))['failed'], hasLength(1));
  });

  test('works when the cloud reports only MD5, and a recording changed on the phone is not sent', () async {
    cloud.reportSha256 = false;
    final a = await finished('A');
    final cough = await recording(a, 'c1');
    await upload();
    final again = await upload();
    expect(again.sent + again.replaced, 0);

    final b = await finished('B');
    final changed = await recording(b, 'c2');
    await changed.writeAsBytes([1, 2, 3], mode: FileMode.append);
    final result = await upload();
    expect(result.problems.single.kind, ExportProblemKinds.checksumMismatch);
    expect(cloud.puts.where((path) => path.endsWith(p.basename(changed.path))), isEmpty);
    expect(cough.existsSync(), isTrue);
  });

  test('only the admin can upload, and study and test data go to separate folders', () async {
    await finished('A');
    const worker = AppContext(
      siteCode: 'HUB',
      deviceId: 'device-1',
      deviceModel: 'm',
      androidVersion: 'a',
      appVersion: '1',
      operatorId: 'W-02',
      isTest: true,
    );
    expect(() => upload(context: worker), throwsA(isA<NotAllowed>()));
    expect(await uploader().rootFor(testAppContext, test: true), _root);
    expect(await uploader().rootFor(testAppContext, test: false), 'AI4TB/study/HUB_device-1');
    expect(
      () => uploader().upload(
        test: false,
        includeXray: true,
        context: const AppContext(
          siteCode: 'HUB',
          deviceId: 'device-1',
          deviceModel: 'm',
          androidVersion: 'a',
          appVersion: '1',
          operatorId: 'DEV',
          role: WorkerRoles.admin,
          isTest: false,
        ),
      ),
      throwsA(isA<NothingToExport>()),
    );
  });

  test('the folder stays the same at every hospital, and an app installed again never replaces the old files', () async {
    AppContext at(String site, String device) => AppContext(
      siteCode: site,
      deviceId: device,
      deviceModel: 'm',
      androidVersion: 'a',
      appVersion: '1',
      operatorId: 'DEV',
      role: WorkerRoles.admin,
      isTest: true,
    );
    await SettingsStore(db).remove(SettingKeys.cloudFolder);
    await recording(await finished('A'), 'c1');
    final first = await upload(context: at('HUB', 'PH01'));
    expect(first.root, matches(r'^AI4TB/TEST/TEST_PH01_[0-9a-f]{6}$'));
    expect((await upload(context: at('OTY', 'PH02'))).root, first.root);
    final before = cloud.under(first.root);

    await db.close();
    db = memoryDatabase();
    visits = VisitRepository(db);
    await finished('B');
    final second = await upload(context: at('HUB', 'PH01'));
    expect(second.root, isNot(first.root));
    expect(cloud.under(first.root), before);
  });

  test('X-rays can be left out of the upload', () async {
    final a = await finished('A');
    await xray(a, 1);
    await upload(includeXray: false);
    expect(cloud.under(_root).keys.where((k) => k.contains('/xray/')), isEmpty);
  });
}
