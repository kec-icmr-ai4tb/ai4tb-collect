import 'dart:io';

import 'package:ai4tb_collect/core/context/app_context.dart';
import 'package:ai4tb_collect/core/db/app_database.dart';
import 'package:ai4tb_collect/core/db/audio_repository.dart';
import 'package:ai4tb_collect/core/db/test_data_cleaner.dart';
import 'package:ai4tb_collect/core/db/visit_repository.dart';
import 'package:ai4tb_collect/core/db/xray_repository.dart';
import 'package:ai4tb_collect/core/storage/media_dirs.dart';
import 'package:ai4tb_collect/features/xray/xray_import.dart';
import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import '../../helpers/test_db.dart';

AudioAttemptsCompanion _attempt(VisitRow visit, String id, String type, {String? flags, int n = 1}) =>
    AudioAttemptsCompanion.insert(
      id: id,
      visitId: visit.id,
      studyId: visit.studyId!,
      type: type,
      attempt: n,
      fileName: '${visit.studyId}_${type}_a$n.wav',
      status: AttemptStatus.pending,
      recordedAt: DateTime.utc(2026, 11, 16, 10, n),
      formVersion: 'v',
      operatorId: 'DEV',
      deviceId: 'd',
      deviceModel: 'm',
      androidVersion: 'a',
      appVersion: '1',
      isTest: visit.isTest,
      maxSeconds: 10,
      stopReason: 'max_duration',
      frames: 441000,
      fileSizeBytes: 882044,
      sha256: 'x' * 64,
      formatOk: true,
      qualityFlags: Value(flags ?? ''),
      quality: Value(flags == null || flags.isEmpty ? 'good' : 'retry'),
    );

void main() {
  late AppDatabase db;
  late VisitRepository visits;
  late AudioRepository audio;
  late XrayRepository xray;
  late Directory root;
  late MediaDirs dirs;

  setUp(() {
    db = memoryDatabase();
    visits = VisitRepository(db);
    audio = AudioRepository(db);
    xray = XrayRepository(db);
    root = Directory.systemTemp.createTempSync('ai4tb_test');
    dirs = MediaDirs.under(root.path);
  });

  tearDown(() async {
    await db.close();
    root.deleteSync(recursive: true);
  });

  Future<VisitRow> newVisit({AppContext context = testAppContext}) async {
    final v = await visits.createVisit(context: context, formId: 'visit', formVersion: 'v');
    await visits.assignStudyId(v.id);
    return (await visits.visit(v.id))!;
  }

  Future<String?> statusOf(String id) async => (await audio.attempt(id))?.status;

  group('cough recordings', () {
    test('a new quiet-room sample sets the old one aside', () async {
      final v = await newVisit();
      await audio.addAmbient(_attempt(v, 'amb1', AttemptType.ambient));
      await audio.addAmbient(_attempt(v, 'amb2', AttemptType.ambient, n: 2));
      expect(await statusOf('amb1'), AttemptStatus.rejected);
      expect((await audio.attempt('amb1'))!.statusReason, RejectReasons.reRecorded);
      expect(await statusOf('amb2'), AttemptStatus.accepted);
    });

    test('a failed recording set aside keeps its problems as the reason', () async {
      final v = await newVisit();
      await audio.addCough(_attempt(v, 'c1', AttemptType.solicited, flags: 'too_quiet,few_coughs'));
      expect(await statusOf('c1'), AttemptStatus.pending);
      await audio.reject('c1');
      final row = (await audio.attempt('c1'))!;
      expect(row.status, AttemptStatus.rejected);
      expect(row.statusReason, 'too_quiet,few_coughs');
    });

    test('recording again while one is waiting sets the waiting one aside', () async {
      final v = await newVisit();
      await audio.addCough(_attempt(v, 'c1', AttemptType.solicited));
      await audio.addCough(_attempt(v, 'c2', AttemptType.solicited, n: 2));
      expect((await audio.attempt('c1'))!.statusReason, RejectReasons.workerRetry);
      expect(await statusOf('c2'), AttemptStatus.pending);
    });

    test('only one cough recording is in use; the replaced one is kept', () async {
      final v = await newVisit();
      await audio.addCough(_attempt(v, 'c1', AttemptType.solicited));
      await audio.accept('c1');
      await audio.addCough(_attempt(v, 'c2', AttemptType.solicited, n: 2));
      expect(await statusOf('c1'), AttemptStatus.accepted);
      await audio.accept('c2', flaggedReason: 'weak_cough');
      expect(await statusOf('c1'), AttemptStatus.rejected);
      expect((await audio.attempt('c1'))!.statusReason, RejectReasons.replaced);
      final c2 = (await audio.attempt('c2'))!;
      expect(c2.status, AttemptStatus.acceptedFlagged);
      expect(c2.statusReason, 'weak_cough');
      expect(await audio.forVisit(v.id), hasLength(2));
    });

    test('real recordings can never be deleted', () async {
      final v = await newVisit(context: _real);
      await audio.addCough(_attempt(v, 'c1', AttemptType.solicited));
      expect(() => audio.deleteTestAttempt('c1'), throwsStateError);
      expect(await statusOf('c1'), AttemptStatus.pending);
    });
  });

  group('X-ray files', () {
    test('are copied byte for byte with a checksum, and never overwrite', () async {
      final v = await newVisit();
      final source = File(p.join(root.path, 'patient scan.DCM'))
        ..writeAsBytesSync(List<int>.generate(20000, (i) => (i * 31) % 256));
      final importer = XrayImporter(xray, dirs);

      final first = await importer.import(
        source: source,
        originalName: 'patient scan.DCM',
        visit: v,
        sourceType: 'digital_file',
        formVersion: 'v',
        operatorId: 'DEV',
      );
      expect(first.fileName, 'TEST-HUB-0001_xray_1.dcm');
      final copy = File(p.join(dirs.xray.path, first.fileName));
      expect(copy.readAsBytesSync(), source.readAsBytesSync());
      expect(first.sha256, sha256.convert(source.readAsBytesSync()).toString());
      expect(first.sizeBytes, 20000);
      expect(first.mayContainIdentifiers, isTrue);

      final second = await importer.import(
        source: source,
        originalName: 'no_extension',
        visit: v,
        sourceType: 'film_photo',
        formVersion: 'v',
        operatorId: 'DEV',
      );
      expect(second.fileName, 'TEST-HUB-0001_xray_2.bin');
      expect(copy.readAsBytesSync(), source.readAsBytesSync());
    });

    test('a real X-ray set aside is kept with its reason', () async {
      final v = await newVisit(context: _real);
      final source = File(p.join(root.path, 'a.png'))..writeAsBytesSync([1, 2, 3]);
      final row = await XrayImporter(xray, dirs).import(
        source: source,
        originalName: 'a.png',
        visit: v,
        sourceType: 'screen_photo',
        formVersion: 'v',
        operatorId: 'DEV',
      );
      await xray.reject(row.id, XrayRejectReasons.duplicate);
      final kept = (await xray.forVisit(v.id)).single;
      expect(kept.status, XrayStatus.rejected);
      expect(kept.statusReason, 'duplicate');
      expect(() => xray.deleteTestFile(row.id), throwsStateError);
    });
  });

  group('deleting test data', () {
    test('removes test visits, rows and files, but never real data', () async {
      final test = await newVisit();
      final real = await newVisit(context: _real);
      await visits.saveAnswer(visitId: test.id, key: 'cohort', value: 'A', formVersion: 'v');
      await visits.saveAnswer(visitId: real.id, key: 'cohort', value: 'B', formVersion: 'v');
      await visits.saveIdentifier(visitId: test.id, studyId: test.studyId!, key: 'contact_phone', value: '1');
      await visits.saveIdentifier(visitId: real.id, studyId: real.studyId!, key: 'contact_phone', value: '2');
      await audio.addCough(_attempt(test, 't1', AttemptType.solicited));
      await audio.addCough(_attempt(real, 'r1', AttemptType.solicited));

      dirs.recordings.createSync(recursive: true);
      for (final name in ['TEST-HUB-0001_solicited_a1.wav', 'HUB-0001_solicited_a1.wav', 'PROTO_solicited_a1.wav', 'PROTO_solicited_a1.json']) {
        File(p.join(dirs.recordings.path, name)).writeAsBytesSync([0]);
      }

      final result = await TestDataCleaner(db, dirs).deleteAllTestData();
      expect(result.visits, 1);

      expect((await db.select(db.visits).get()).map((v) => v.id), [real.id]);
      expect((await db.select(db.participants).get()).map((r) => r.studyId), ['HUB-0001']);
      expect((await db.select(db.identifiers).get()).map((r) => r.value), ['2']);
      expect((await db.select(db.answers).get()).map((r) => r.value), ['B']);
      expect((await db.select(db.audioAttempts).get()).map((r) => r.id), ['r1']);
      expect(dirs.recordings.listSync().map((f) => p.basename(f.path)), ['HUB-0001_solicited_a1.wav']);
    });

    test('a single test visit can be deleted; a real one cannot', () async {
      final test = await newVisit();
      final real = await newVisit(context: _real);
      await TestDataCleaner(db, dirs).deleteTestVisit(test.id);
      expect(await visits.visit(test.id), isNull);
      expect(() => TestDataCleaner(db, dirs).deleteTestVisit(real.id), throwsStateError);
      expect(await visits.visit(real.id), isNotNull);
    });

    test('only practice file names count as test files', () {
      expect(isTestFileName('TEST-HUB-0001_solicited_a1.wav'), isTrue);
      expect(isTestFileName('PROTO_ambient_a1.wav'), isTrue);
      expect(isTestFileName('HUB-0001_solicited_a1.wav'), isFalse);
    });
  });

  test('a finished visit is locked and leaves the unfinished list', () async {
    final v = await newVisit();
    await visits.completeVisit(v.id, finishStep: 10);
    final done = (await visits.visit(v.id))!;
    expect(done.status, VisitStatus.completed);
    expect(done.currentStep, 10);
    expect(done.completedAt, isNotNull);
    expect(await visits.watchIncomplete().first, isEmpty);
  });
}

const _real = AppContext(
  siteCode: 'HUB',
  deviceId: 'device-1',
  deviceModel: 'Test Phone',
  androidVersion: '16 (API 36)',
  appVersion: '1.0.0+1',
  operatorId: 'DEV',
  isTest: false,
);
