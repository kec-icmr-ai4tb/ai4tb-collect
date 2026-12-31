import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:ai4tb_collect/core/audio/audio_providers.dart';
import 'package:ai4tb_collect/core/audio/native_recorder.dart';
import 'package:ai4tb_collect/core/auth/roles.dart';
import 'package:ai4tb_collect/core/cloud/dataset_uploader.dart';
import 'package:ai4tb_collect/core/context/app_context.dart';
import 'package:ai4tb_collect/core/db/amend_repository.dart';
import 'package:ai4tb_collect/core/db/app_database.dart';
import 'package:ai4tb_collect/core/db/audio_repository.dart';
import 'package:ai4tb_collect/core/db/audit_repository.dart';
import 'package:ai4tb_collect/core/db/db_providers.dart';
import 'package:ai4tb_collect/core/db/participant_deleter.dart';
import 'package:ai4tb_collect/core/db/visit_repository.dart';
import 'package:ai4tb_collect/core/export/csv.dart';
import 'package:ai4tb_collect/core/export/dataset_exporter.dart';
import 'package:ai4tb_collect/core/export/export_check.dart';
import 'package:ai4tb_collect/core/forms/form_definition.dart';
import 'package:ai4tb_collect/core/forms/form_providers.dart';
import 'package:ai4tb_collect/core/storage/media_dirs.dart';
import 'package:ai4tb_collect/features/cough/cough_step_controller.dart';
import 'package:ai4tb_collect/features/visit/visit_controller.dart';
import 'package:ai4tb_collect/features/xray/xray_import.dart';
import 'package:archive/archive.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import '../helpers/fake_cloud.dart';
import '../helpers/fake_devices.dart';
import '../helpers/test_db.dart';
import '../helpers/wav_builder.dart';

const _sites = ['HUB', 'OTY', 'CHN'];
const _cohorts = ['A', 'B', 'C', 'D'];
const _folders = {'A': 'confirmed_tb', 'B': 'presumptive_tb', 'C': 'other_respiratory', 'D': 'healthy_control'};
const _count = 24;

final _visitJson = jsonDecode(File(visitFormAsset).readAsStringSync()) as Map<String, Object?>;
final _labJson = jsonDecode(File(labFormAsset).readAsStringSync()) as Map<String, Object?>;
final _visitForm = FormDefinition.parse(File(visitFormAsset).readAsStringSync());
final _labForm = FormDefinition.parse(File(labFormAsset).readAsStringSync());

AppContext _at(String site, {bool test = false}) => AppContext(
  siteCode: site,
  deviceId: 'PH01',
  deviceModel: 'Test Phone',
  androidVersion: '16 (API 36)',
  appVersion: '1.0.0+1',
  operatorId: 'W-01',
  role: WorkerRoles.admin,
  registered: true,
  isTest: test,
);

List<Map<String, Object?>> _questions(Object? step) =>
    (((step as Map<String, Object?>)['questions'] ?? const <Object?>[]) as List).cast<Map<String, Object?>>();

/// The show-if rules read straight from the form file, apart from the app's own code for them.
bool _matches(Object? rule, Map<String, String?> shown) {
  if (rule == null) return true;
  final r = rule as Map<String, Object?>;
  if (r['all'] case final List<Object?> all) return all.every((x) => _matches(x, shown));
  if (r['any'] case final List<Object?> any) return any.any((x) => _matches(x, shown));
  final value = shown[r['field']];
  if (r.containsKey('equals')) return value == r['equals'];
  return (r['in']! as List).contains(value);
}

/// What the export must say for every question of a form, given what was entered. A question this
/// form version no longer asks is "not asked" (in the visit only where its show-if rule fits).
Map<String, String> _expected(Map<String, Object?> form, Map<String, String?> entered, {bool Function(Object? step)? only}) {
  final shown = <String, String?>{};
  final out = <String, String>{};
  for (final step in form['steps']! as List) {
    if (only != null && !only(step)) continue;
    final stepShown = _matches((step as Map)['showIf'], shown);
    for (final q in _questions(step)) {
      if (q['store'] == 'identifiers') continue;
      final key = q['key']! as String;
      final implied = q['implied'] as Map<String, Object?>?;
      final settled = implied != null && _matches(implied['if'], shown);
      if (only != null && q['retired'] != null) {
        out[key] = 'not_asked';
        continue;
      }
      if (!stepShown || !(settled || _matches(q['showIf'], shown))) {
        out[key] = 'not_applicable';
        continue;
      }
      final value = settled ? implied['value']! as String : entered[key];
      shown[key] = value;
      out[key] = value ?? (q['retired'] != null ? 'not_asked' : 'not_answered');
    }
  }
  return out;
}

class _Person {
  _Person(this.site, this.cohort);

  final String site;
  final String cohort;
  late String studyId;
  late String visitId;
  final entered = <String, String?>{};
  final xrays = <String, Uint8List>{};
  String? coughInUse;
  final labs = <({Map<String, String?> values, bool setAside})>[];
  final followUp = <String, String?>{};
  bool excluded = false;
  int amendments = 0;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late Directory dir;
  late MediaDirs dirs;
  late ProviderContainer container;
  late AppContext now;

  /// What the microphone "heard", by file name.
  final heard = <String, List<int>>{};
  final random = math.Random(7);

  setUp(() async {
    db = memoryDatabase();
    dir = Directory.systemTemp.createTempSync('ai4tb_whole');
    dirs = MediaDirs.under(dir.path);
    await dirs.recordings.create(recursive: true);
    await dirs.xray.create(recursive: true);
    now = _at('HUB');
    container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        appContextProvider.overrideWith((ref) async => now),
        mediaDirsProvider.overrideWith((ref) async => dirs),
        visitFormProvider.overrideWith((ref) async => _visitForm),
        labFormProvider.overrideWith((ref) async => _labForm),
        nativeRecorderProvider.overrideWithValue(_ListeningRecorder(heard)),
        micAccessProvider.overrideWithValue(const FakeMic()),
      ],
    );
  });

  tearDown(() async {
    container.dispose();
    await db.close();
    dir.deleteSync(recursive: true);
  });

  String randomAnswer(Map<String, Object?> q) {
    T pick<T>(List<T> from) => from[random.nextInt(from.length)];
    switch (q['type']) {
      case 'yes_no':
        return pick(['yes', 'no']);
      case 'yes_no_dk':
        return pick(['yes', 'no', 'dont_know']);
      case 'number':
        final min = (q['min']! as num).toDouble();
        final max = (q['max']! as num).toDouble();
        final value = min + random.nextDouble() * (max - min);
        if (q['decimals'] == 0) return '${value.round()}';
        final text = value.toStringAsFixed(1);
        return text.endsWith('.0') ? text.substring(0, text.length - 2) : text;
      case 'year':
        return '${1950 + random.nextInt(77)}';
      case 'date':
        return '2026-0${1 + random.nextInt(9)}-1${random.nextInt(9)}';
      case 'text':
        return 'CF "${random.nextInt(999)}", x';
      case 'multi_choice':
        final codes = [
          for (final c in q['choices']! as List)
            if ((c as Map)['exclusive'] != true && c['retired'] == null) c['value'] as String,
        ];
        final chosen = [for (final c in codes) if (random.nextBool()) c];
        return chosen.isEmpty ? 'none' : chosen.join(';');
      default:
        return pick([
          for (final c in q['choices']! as List)
            if ((c as Map)['retired'] == null && c['showIf'] == null) c['value']! as String,
        ]);
    }
  }

  Future<void> cough(_Person person) async {
    final provider = coughStepProvider(person.visitId);
    final sub = container.listen(provider, (_, _) {});
    Future<AudioAttemptRow> record() async {
      await container.read(provider.notifier).recordBoth(ambientSeconds: 3, coughSeconds: 4, environment: const {}, formVersion: 'v');
      while (container.read(provider).busy) {
        await Future<void>.delayed(const Duration(milliseconds: 2));
      }
      expect(container.read(provider).errorCode, isNull);
      final all = await container.read(audioRepositoryProvider).forVisit(person.visitId);
      return all.lastWhere((a) => a.status == AttemptStatus.pending);
    }

    var row = await record();
    if (random.nextInt(3) == 0) {
      await container.read(provider.notifier).recordAgain(row.id);
      row = await record();
    }
    random.nextInt(4) == 0
        ? await container.read(provider.notifier).acceptFlagged(row.id, 'weak_cough')
        : await container.read(provider.notifier).accept(row.id);
    person.coughInUse = row.fileName;
    sub.close();
  }

  Future<void> addXrays(_Person person) async {
    final visit = (await container.read(visitRepositoryProvider).visit(person.visitId))!;
    for (var i = 0; i <= random.nextInt(2); i++) {
      final bytes = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, for (var b = 0; b < 5000; b++) random.nextInt(256)]);
      final source = File(p.join(dir.path, 'picked.jpg'))..writeAsBytesSync(bytes);
      final row = await XrayImporter(container.read(xrayRepositoryProvider), dirs).import(
        source: source,
        visit: visit,
        sourceType: 'digital_file',
        formVersion: _visitForm.version,
        operatorId: 'W-01',
      );
      person.xrays[row.fileName] = bytes;
    }
  }

  /// Goes through every page as a worker would; returns null when [stopAt] is reached.
  Future<_Person?> visit(String site, String cohort, String hospitalId, {bool test = false, String? stopAt}) async {
    now = _at(site, test: test);
    container.invalidate(appContextProvider);
    final person = _Person(site, cohort);
    final created = await container
        .read(visitRepositoryProvider)
        .createVisit(context: now, formId: _visitForm.formId, formVersion: _visitForm.version);
    person.visitId = created.id;
    final provider = visitControllerProvider(created.id);
    final sub = container.listen(provider, (_, _) {});
    await container.read(provider.future);
    final controller = container.read(provider.notifier);
    VisitState state() => container.read(provider).requireValue;

    while (state().currentStep.kind != StepKind.review) {
      final step = state().currentStep;
      if (step.key == stopAt) {
        sub.close();
        return null;
      }
      final asked = _questions((_visitJson['steps']! as List)[state().step]);
      for (final q in asked) {
        final key = q['key']! as String;
        if (q['type'] == 'computed' || state().visibility[key] != true) continue;
        final question = _visitForm.questions[key]!;
        final value = switch (key) {
          'cohort' => cohort,
          'consent_written' => 'yes',
          'consent_audio_storage' => random.nextInt(5) == 0 ? 'no' : 'yes',
          'hospital_reg_no' => hospitalId,
          _ => randomAnswer(q),
        };
        if (q['required'] != true && random.nextInt(3) == 0) continue;
        // Workers change their mind: the first answer must leave no trace.
        if (key != 'hospital_reg_no' && key != 'cohort' && random.nextInt(3) == 0) {
          await controller.answer(question, randomAnswer(q));
        }
        await controller.answer(question, value);
        if (q['store'] != 'identifiers') person.entered[key] = value;
      }
      if (step.kind == StepKind.cough) await cough(person);
      if (step.kind == StepKind.xray && person.entered['xray_available'] == 'yes') await addXrays(person);
      await pumpEventQueue();
      final outcome = await controller.next();
      expect(outcome, isA<NextMoved>(), reason: '${step.key}: missing ${state().status.missing.map((q) => q.key)}, needs ${state().needs(state().step)}');
    }
    person.studyId = state().visit.studyId!;
    final kg = double.parse(person.entered['weight_kg']!);
    final m = double.parse(person.entered['height_cm']!) / 100;
    final bmi = (kg / (m * m)).toStringAsFixed(1);
    person.entered['bmi'] = bmi.endsWith('.0') ? bmi.substring(0, bmi.length - 2) : bmi;
    expect(await controller.finish(), isTrue);
    sub.close();
    return person;
  }

  /// Answers one page of the lab form as the lab screen would store it.
  Map<String, String?> labPage(int step, Map<String, String?> fixed) {
    final values = <String, String?>{};
    for (final q in _questions((_labJson['steps']! as List)[step])) {
      final key = q['key']! as String;
      if (q['retired'] != null || !_matches(q['showIf'], values)) continue;
      values[key] = fixed[key] ?? randomAnswer(q);
    }
    return values;
  }

  test('everything entered comes out in the dataset exactly as entered, at every hospital', () async {
    final lab = container.read(labRepositoryProvider);
    const stamp = AuditStamp(operatorId: 'W-01', deviceId: 'PH01', appVersion: '1', reason: EntryReasons.firstEntry, isAdmin: true);
    final people = <_Person>[];
    for (var i = 0; i < _count; i++) {
      // The same hospital number at another hospital is another person.
      final person = (await visit(_sites[i % 3], _cohorts[(i ~/ 3) % 4], 'OPD/${i ~/ 3}'))!;
      people.add(person);
      if (i == 5) {
        await visit('HUB', 'A', 'OPD/TEST', test: true);
        await visit('OTY', 'B', 'OPD/UNFINISHED', stopAt: 'symptoms');
        final mistake = (await visit('CHN', 'C', 'OPD/MISTAKE'))!;
        await ParticipantDeleter(db, dirs).delete(
          mistake.studyId,
          const AuditStamp(operatorId: 'W-01', deviceId: 'PH01', appVersion: '1', reason: 'entered_by_mistake', isAdmin: true),
        );
        heard.removeWhere((name, _) => name.startsWith(mistake.studyId));
      }
    }

    for (final person in people) {
      for (final code in splitCodes(person.entered['tests_planned'])) {
        if (code == 'none' || code == 'chest_xray' || random.nextInt(4) == 0) continue;
        final values = labPage(0, {'lab_test_type': code});
        final row = await lab.addTest(
          studyId: person.studyId,
          formId: _labForm.formId,
          formVersion: _labForm.version,
          values: values,
          summaryKey: 'lab_test_type',
          stamp: stamp,
        );
        final setAside = random.nextInt(6) == 0;
        if (setAside) await lab.setAsideTest(row.id, stamp);
        person.labs.add((values: values, setAside: setAside));
      }
      for (final step in [1, 2]) {
        if (random.nextInt(3) == 0) continue;
        final values = labPage(step, const {});
        await lab.saveClassification(
          studyId: person.studyId,
          formId: _labForm.formId,
          formVersion: _labForm.version,
          values: values,
          summaryKey: values.keys.first,
          stamp: stamp,
        );
        person.followUp.addAll(values);
      }
    }

    final amend = container.read(amendRepositoryProvider);
    for (final person in [people[2], people[9]]) {
      final before = person.entered['spo2'];
      await amend.amendAnswers(
        visitId: person.visitId,
        formVersion: _visitForm.version,
        changes: [AnswerChange(key: 'spo2', oldValue: before, newValue: '77')],
        stamp: stamp,
      );
      person
        ..entered['spo2'] = '77'
        ..amendments = before == '77' ? 0 : 1;
    }
    await amend.exclude(people[4].studyId, stamp);
    people[4].excluded = true;

    final exporter = DatasetExporter(db: db, dirs: dirs, visitForm: _visitForm, labForm: _labForm);
    final cloud = FakeCloud();
    final uploader = DatasetUploader(db: db, exporter: exporter, store: cloud, wait: (_) async {});
    final uploaded = await uploader.upload(test: false, includeXray: true, context: _at('OTY'));
    final result = await exporter.export(test: false, includeXray: true, context: _at('CHN'));
    expect(result.problems, isEmpty);
    expect(uploaded.complete, isTrue);

    final zip = ZipDecoder().decodeBytes(result.file.readAsBytesSync());
    final check = checkExport(zip, visitForm: _visitForm, labForm: _labForm);
    expect(check.errors, isEmpty);
    final files = {for (final f in zip.files) f.name.substring(f.name.indexOf('/') + 1): f.readBytes()!};
    List<Map<String, String>> table(String name) {
      final rows = parseCsv(utf8.decode(files[name]!));
      return [for (final r in rows.skip(1)) Map.fromIterables(rows.first, r)];
    }

    final manifest = table('manifest.csv');
    expect(manifest.map((r) => r['study_id']), people.map((x) => x.studyId));
    expect(manifest.map((r) => r['dataset_id']).toSet(), hasLength(_count));
    for (final site in _sites) {
      final ids = [for (final x in people) if (x.site == site) x.studyId];
      expect(ids.toSet(), hasLength(_count ~/ 3));
      expect(ids, everyElement(startsWith('$site-')));
    }

    final used = <String>{};
    for (final (i, person) in people.indexed) {
      final row = manifest[i];
      final who = person.studyId;
      final folder = '${_folders[person.cohort]}/$who';
      final expected = _expected(_visitJson, person.entered);
      expect({for (final k in expected.keys) k: row[k]}, expected, reason: who);

      expect(row['site_code'], person.site);
      expect(row['folder'], folder);
      expect(files.keys, containsAll(['$folder/visit.json', '$folder/labs.json']));
      expect(row['is_test'], 'no');
      expect(row['excluded'], person.excluded ? 'yes' : 'no');
      expect(row['amendments_count'], '${person.amendments}');
      expect(row['cough_file'], person.coughInUse ?? '', reason: who);
      expect(row['xray_file_names'], person.xrays.keys.join('; '), reason: who);
      expect(row['lab_tests_count'], '${person.labs.where((l) => !l.setAside).length}');
      expect(row['lab_status'], person.followUp['final_classification'] == null ? 'pending' : 'classified');

      for (final step in [1, 2]) {
        final keys = [for (final q in _questions((_labJson['steps']! as List)[step])) q['key']! as String];
        if (keys.every((k) => person.followUp[k] == null)) {
          expect(keys.map((k) => row[k]), everyElement(anyOf('', 'not_applicable')), reason: who);
          continue;
        }
        final want = _expected(_labJson, person.followUp, only: (s) => s == (_labJson['steps']! as List)[step]);
        expect({for (final k in want.keys) k: row[k]}, want, reason: who);
      }

      final inFolder = {
        for (final name in files.keys)
          if (name.startsWith('$folder/') && !name.endsWith('.json')) name,
      };
      final sounds = [for (final name in heard.keys) if (name.startsWith('${who}_')) name];
      expect(inFolder, {
        for (final name in sounds) '$folder/cough/$name',
        for (final name in person.xrays.keys) '$folder/xray/$name',
      }, reason: who);
      expect(sounds.isEmpty, person.entered['consent_audio_storage'] == 'no');
      for (final name in sounds) {
        expect(files['$folder/cough/$name'], buildWav(samples: heard[name]!), reason: name);
      }
      for (final MapEntry(:key, :value) in person.xrays.entries) {
        expect(files['$folder/xray/$key'], value, reason: key);
      }
      used.addAll(inFolder);
    }
    expect(files.keys.where((k) => k.endsWith('.wav') || k.endsWith('.jpg')).toSet(), used, reason: 'nothing extra');

    final labRows = table('lab_results.csv');
    final wantLabs = [
      for (final person in people)
        for (final (n, l) in person.labs.indexed)
          {
            'study_id': person.studyId,
            'test_number': '${n + 1}',
            'test_status': l.setAside ? 'rejected' : 'kept',
            ..._expected(_labJson, l.values, only: (s) => s == (_labJson['steps']! as List)[0]),
          },
    ];
    expect([for (final (i, r) in labRows.indexed) {for (final k in wantLabs[i].keys) k: r[k]}], wantLabs);

    final inFolders = {for (final k in files.keys) if (k.contains('/')) k.split('/').take(2).join('/')};
    expect(inFolders, {for (final x in people) '${_folders[x.cohort]}/${x.studyId}'}, reason: 'each in one category only');

    final everything = files.values.map((b) => utf8.decode(b, allowMalformed: true)).join();
    expect(everything.contains('OPD/'), isFalse, reason: 'hospital numbers never leave the phone');

    final onCloud = cloud.under(uploaded.root);
    expect(onCloud.keys.where((k) => !k.startsWith('uploads/')).toSet(), files.keys.toSet());
    for (final MapEntry(:key, :value) in files.entries) {
      if (const {'README.txt', 'export_info.json', 'checksums.sha256'}.contains(key)) continue;
      expect(onCloud[key], value, reason: 'cloud copy of $key');
    }

    final again = await uploader.upload(test: false, includeXray: true, context: _at('HUB'));
    expect(again.root, uploaded.root, reason: 'changing hospital keeps the same folder');
    expect((again.sent, again.replaced), (0, 0));
  }, timeout: const Timeout(Duration(minutes: 3)));

  test('an answer whose save failed is saved again before the visit is locked', () async {
    final failing = _FailingRepository(db);
    final c = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        visitRepositoryProvider.overrideWithValue(failing),
        visitFormProvider.overrideWith((ref) async => _visitForm),
      ],
    );
    addTearDown(c.dispose);
    final person = (await visit('HUB', 'A', 'OPD/9'))!;
    await (db.update(db.visits)..where((v) => v.id.equals(person.visitId))).write(
      const VisitsCompanion(status: Value(VisitStatus.inProgress)),
    );

    final provider = visitControllerProvider(person.visitId);
    c.listen(provider, (_, _) {});
    await c.read(provider.future);
    failing.failNext = true;
    await c.read(provider.notifier).answer(_visitForm.questions['heart_rate']!, '91');
    expect(c.read(provider).requireValue.saveFailed, isTrue);
    expect((await failing.answers(person.visitId))['heart_rate'], person.entered['heart_rate']);

    expect(await c.read(provider.notifier).finish(), isTrue);
    expect((await failing.answers(person.visitId))['heart_rate'], '91');
  });
}

class _FailingRepository extends VisitRepository {
  _FailingRepository(super.db);

  bool failNext = false;

  @override
  Future<void> saveAnswer({
    required String visitId,
    required String key,
    required String? value,
    required String formVersion,
    String? savedBy,
  }) {
    if (failNext) {
      failNext = false;
      throw const FileSystemException('disk full');
    }
    return super.saveAnswer(visitId: visitId, key: key, value: value, formVersion: formVersion, savedBy: savedBy);
  }
}

/// Every recording is different, and what was "heard" is remembered by file name.
class _ListeningRecorder extends FakeRecorder {
  _ListeningRecorder(this.heard) : super(goodCoughs);

  final Map<String, List<int>> heard;
  var _seed = 0;
  String _path = '';

  @override
  List<int> Function(double) get samplesFor =>
      (seconds) => heard[p.basename(_path)] = coughSamples(
        seconds: seconds,
        burstsAt: seconds <= 3 ? const [] : const [0.5, 1.5, 2.5, 3.5],
        seed: ++_seed,
      );

  @override
  Future<RecordingStart> start({required String path, required double maxSeconds}) {
    _path = path;
    return super.start(path: path, maxSeconds: maxSeconds);
  }
}
