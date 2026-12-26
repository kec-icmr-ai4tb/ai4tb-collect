// Makes the pictures of README.md in docs/readme/, from the app's own screens.
// Every participant shown is invented. Run after changing how the app looks:
//
//   flutter test tool/readme/make_readme_pictures.dart
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:ai4tb_collect/app.dart';
import 'package:ai4tb_collect/core/audio/audio_providers.dart';
import 'package:ai4tb_collect/core/audio/native_recorder.dart';
import 'package:ai4tb_collect/core/auth/auth_controller.dart';
import 'package:ai4tb_collect/core/auth/roles.dart';
import 'package:ai4tb_collect/core/context/app_context.dart';
import 'package:ai4tb_collect/core/db/app_database.dart';
import 'package:ai4tb_collect/core/db/audio_repository.dart';
import 'package:ai4tb_collect/core/db/audit_repository.dart';
import 'package:ai4tb_collect/core/db/db_providers.dart';
import 'package:ai4tb_collect/core/db/lab_repository.dart';
import 'package:ai4tb_collect/core/db/settings_store.dart';
import 'package:ai4tb_collect/core/db/visit_repository.dart';
import 'package:ai4tb_collect/core/db/worker_repository.dart';
import 'package:ai4tb_collect/core/forms/form_definition.dart';
import 'package:ai4tb_collect/core/forms/form_providers.dart';
import 'package:ai4tb_collect/core/i18n/locale_controller.dart';
import 'package:ai4tb_collect/core/storage/media_dirs.dart';
import 'package:ai4tb_collect/core/theme/app_theme.dart';
import 'package:ai4tb_collect/core/ui/app_mark.dart';
import 'package:ai4tb_collect/core/ui/illustrations.dart';
import 'package:ai4tb_collect/features/xray/xray_section.dart';
import 'package:archive/archive.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import '../../test/helpers/fake_devices.dart';
import '../../test/helpers/motion_off.dart';
import '../../test/helpers/rows.dart';
import '../../test/helpers/test_db.dart';
import '../../test/helpers/wav_builder.dart';

const _outDir = 'docs/readme';
const _phone = Size(412, 892);
const _tall = Size(700, 5000);
const _statusBar = 30.0;

final _visitForm = FormDefinition.parse(File(visitFormAsset).readAsStringSync());
final _labForm = FormDefinition.parse(File(labFormAsset).readAsStringSync());
final _screenKey = GlobalKey();
final _shots = <String, ui.Image>{};

late Directory _media;
late File _xray;
late _HeldRecorder _recorder;

/// A stand-in microphone whose cough recording runs until [finish], so it can be photographed.
class _HeldRecorder extends FakeRecorder {
  _HeldRecorder() : super(goodCoughs);

  final _events = StreamController<RecorderEvent>.broadcast();
  String? _path;

  @override
  Stream<RecorderEvent> get events => _events.stream;

  @override
  Future<RecordingStart> start({required String path, required double maxSeconds}) async {
    if (maxSeconds > 3) {
      _path = path;
    } else {
      _finish(path, maxSeconds);
    }
    return const RecordingStart(
      audioSource: 'UNPROCESSED',
      unprocessedSupported: true,
      effects: {'autoGain': 'not_present', 'noiseSuppressor': 'off', 'echoCanceler': 'off'},
      reportedSampleRate: 44100,
      reportedChannels: 1,
      reportedBits: 16,
    );
  }

  void level(double peak, double seconds) => _events.add(LevelEvent(peak: peak, seconds: seconds));

  void finish() => _finish(_path!, 10);

  void _finish(String path, double seconds) {
    final samples = samplesFor(seconds);
    File(path).writeAsBytesSync(buildWav(samples: samples));
    scheduleMicrotask(() => _events.add(FinishedEvent(path: path, frames: samples.length, reason: 'max_duration')));
  }
}

Widget _app(AppDatabase db, {required WorkerRow user}) => RepaintBoundary(
  key: _screenKey,
  child: ProviderScope(
    key: UniqueKey(),
    retry: (retryCount, error) => null,
    overrides: [
      appDatabaseProvider.overrideWithValue(db),
      initialLanguageProvider.overrideWithValue('en'),
      deviceFactsProvider.overrideWith(
        (ref) async => const DeviceFacts(deviceModel: 'Phone', androidVersion: '16 (API 36)', appVersion: '1.0.0+1'),
      ),
      authProvider.overrideWith(() => AuthController(SignedIn(user))),
      pinHasherProvider.overrideWithValue(fastHasher),
      visitFormProvider.overrideWith((ref) async => _visitForm),
      labFormProvider.overrideWith((ref) async => _labForm),
      mediaDirsProvider.overrideWith((ref) async => MediaDirs.under(_media.path)),
      nativeRecorderProvider.overrideWithValue(_recorder),
      micAccessProvider.overrideWithValue(const FakeMic()),
      xrayPickerProvider.overrideWithValue(FakeXrayPicker(_xray)),
    ],
    child: const Ai4tbApp(),
  ),
);

Future<void> _loadFonts() async {
  final manifest = jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
  for (final family in manifest.cast<Map<String, Object?>>()) {
    final loader = FontLoader(family['family']! as String);
    for (final font in (family['fonts']! as List).cast<Map<String, Object?>>()) {
      loader.addFont(rootBundle.load(font['asset']! as String));
    }
    await loader.load();
  }
}

/// Files, pictures and the database need real time; the screen needs the test's clock.
Future<void> _settle(WidgetTester t, [int rounds = 12]) async {
  for (var i = 0; i < rounds; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 25)));
    await t.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _until(WidgetTester t, Finder finder) async {
  for (var i = 0; i < 30 && finder.evaluate().isEmpty; i++) {
    await _settle(t, 5);
  }
  expect(finder, findsWidgets);
}

void _size(WidgetTester t, Size size) {
  t.view.devicePixelRatio = 2;
  t.view.physicalSize = size * 2;
  t.view.padding = const FakeViewPadding(top: _statusBar * 2);
  t.view.viewPadding = const FakeViewPadding(top: _statusBar * 2);
}

Future<ui.Image> _capture(WidgetTester t, GlobalKey key, {double scale = 2}) async {
  final box = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  return (await t.runAsync(() => box.toImage(pixelRatio: scale)))!;
}

/// Photographs the screen at phone size, scrolled so that [show] is at the top, and saves it in a phone frame.
Future<void> _shoot(WidgetTester t, String name, {Finder? show}) async {
  _size(t, _phone);
  await _settle(t);
  if (show != null) {
    await t.scrollUntilVisible(show, 200, scrollable: find.byType(Scrollable).first);
    await Scrollable.ensureVisible(t.element(show.first), alignment: 0.02);
    await _settle(t, 4);
  }
  expect(t.takeException(), isNull, reason: name);
  _shots[name] = await _capture(t, _screenKey);
  _size(t, _tall);
  await _settle(t, 4);
}

Future<Uint8List> _png(ui.Image image) async =>
    (await image.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();

/// Draws [child] on its own, on a see-through background, and returns the picture.
Future<ui.Image> _draw(WidgetTester t, Size size, Widget child) async {
  final key = GlobalKey();
  t.view.reset();
  t.view.devicePixelRatio = 2;
  t.view.physicalSize = size * 2;
  await t.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: DefaultTextStyle(
        style: const TextStyle(fontFamily: AppFonts.sans, color: AppColors.ink),
        child: RepaintBoundary(key: key, child: SizedBox.fromSize(size: size, child: child)),
      ),
    ),
  );
  await _settle(t, 4);
  return _capture(t, key);
}

Future<void> _save(WidgetTester t, String name, ui.Image image) =>
    t.runAsync(() async => File('$_outDir/$name.png').writeAsBytesSync(await _png(image))).then((_) {});

const _bezel = 11.0;
final _framed = Size(_phone.width + 2 * _bezel, _phone.height + 2 * _bezel);

class _PhoneFrame extends StatelessWidget {
  const _PhoneFrame(this.screen);

  final ui.Image screen;

  @override
  Widget build(BuildContext context) => Container(
    width: _framed.width,
    height: _framed.height,
    decoration: BoxDecoration(
      color: const Color(0xFF0B1420),
      borderRadius: BorderRadius.circular(50),
      border: Border.all(color: const Color(0xFF5B6B7D), width: 2),
    ),
    padding: const EdgeInsets.all(_bezel - 2),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(39),
      child: Stack(
        children: [
          Positioned.fill(child: RawImage(image: screen, fit: BoxFit.fill, filterQuality: FilterQuality.medium)),
          Positioned(
            top: 9,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                width: 13,
                height: 13,
                decoration: const BoxDecoration(color: Color(0xFF0B1420), shape: BoxShape.circle),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _Hero extends StatelessWidget {
  const _Hero();

  Widget _tilted(String shot, {required double left, required double top, required double height}) => Positioned(
    left: left,
    top: top,
    height: height,
    child: DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(50 * height / _framed.height),
        boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 30, offset: Offset(0, 14))],
      ),
      child: FittedBox(child: _PhoneFrame(_shots[shot]!)),
    ),
  );

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(28),
    child: DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1767AD), AppColors.primary, AppColors.primaryDark],
        ),
      ),
      child: Stack(
        children: [
          _tilted('home', left: 560, top: 74, height: 560),
          _tilted('finish', left: 902, top: 74, height: 560),
          _tilted('recording', left: 717, top: 34, height: 620),
          const Positioned(
            left: 56,
            top: 0,
            bottom: 0,
            width: 470,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DecoratedBox(
                  position: DecorationPosition.foreground,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.all(Radius.circular(20)),
                    border: Border.fromBorderSide(BorderSide(color: Color(0x55FFFFFF), width: 2)),
                  ),
                  child: AppMark(size: 92),
                ),
                SizedBox(height: 24),
                Text(
                  'AI4TB Collect',
                  style: TextStyle(fontSize: 58, height: 1.1, fontWeight: FontWeight.w800, color: Colors.white),
                ),
                SizedBox(height: 16),
                Text(
                  'Coughs, symptoms, X-rays\nand lab results for TB research,\nall on one phone.',
                  style: TextStyle(fontSize: 25, height: 1.4, fontWeight: FontWeight.w400, color: Color(0xFFE3EEF8)),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _DownloadButton extends StatelessWidget {
  const _DownloadButton();

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(color: AppColors.good, borderRadius: BorderRadius.circular(22)),
    padding: const EdgeInsets.symmetric(horizontal: 26),
    child: const Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.download_rounded, size: 52, color: Colors.white),
        SizedBox(width: 18),
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Download for Android',
              style: TextStyle(fontSize: 29, height: 1.25, fontWeight: FontWeight.w800, color: Colors.white),
            ),
            Text(
              'Works on Android 7.0 or newer',
              style: TextStyle(fontSize: 18, height: 1.35, fontWeight: FontWeight.w600, color: Colors.white),
            ),
          ],
        ),
      ],
    ),
  );
}

/// Joins PNG pictures of the same size into one moving PNG.
Uint8List _movingPng(List<Uint8List> frames, {required int milliseconds}) {
  final out = BytesBuilder();
  var sequence = 0;
  Uint8List u32(int v) => (ByteData(4)..setUint32(0, v)).buffer.asUint8List();
  void chunk(String type, List<int> data) {
    final body = Uint8List.fromList([...ascii.encode(type), ...data]);
    out
      ..add(u32(data.length))
      ..add(body)
      ..add(u32(getCrc32(body)));
  }

  Iterable<(String, Uint8List)> chunks(Uint8List png) sync* {
    for (var at = 8; at < png.length;) {
      final length = ByteData.sublistView(png, at, at + 4).getUint32(0);
      yield (ascii.decode(png.sublist(at + 4, at + 8)), Uint8List.sublistView(png, at + 8, at + 8 + length));
      at += length + 12;
    }
  }

  out.add(frames.first.sublist(0, 8));
  final header = chunks(frames.first).firstWhere((c) => c.$1 == 'IHDR').$2;
  chunk('IHDR', header);
  chunk('acTL', [...u32(frames.length), ...u32(0)]);
  for (final (i, frame) in frames.indexed) {
    chunk('fcTL', [
      ...u32(sequence++),
      ...header.sublist(0, 8),
      ...u32(0),
      ...u32(0),
      milliseconds >> 8, milliseconds & 0xFF, 1000 >> 8, 1000 & 0xFF, //
      0, 0,
    ]);
    for (final (type, data) in chunks(frame)) {
      if (type != 'IDAT') continue;
      i == 0 ? chunk('IDAT', data) : chunk('fdAT', [...u32(sequence++), ...data]);
    }
  }
  chunk('IEND', const []);
  return out.toBytes();
}

const _stamp = AuditStamp(
  operatorId: 'W-01',
  deviceId: 'HUB-01',
  appVersion: '1.0.0+1',
  reason: EntryReasons.firstEntry,
  isAdmin: true,
);

/// A phone in normal use: set up, test mode off, with invented participants from the last weeks.
Future<WorkerRow> _fillPhone(AppDatabase db) async {
  final user = await WorkerRepository(db, hasher: fastHasher).completeSetup(
    const SetupAnswers(
      language: 'en',
      siteCode: 'HUB',
      deviceId: 'HUB-01',
      firstSerial: 1,
      lastSerial: 999,
      adminName: 'Demo',
      adminPin: '0000',
      recoveryCode: 'ABCD-EFGH-JKMN',
    ),
    deviceIdBefore: 'old',
    appVersion: '1.0.0+1',
  );
  await SettingsStore(db).set(SettingKeys.testMode, 'false');
  await SettingsStore(db).set(SettingKeys.defaultPinSet, 'true');

  const context = AppContext(
    siteCode: 'HUB',
    deviceId: 'HUB-01',
    deviceModel: 'Phone',
    androidVersion: '16 (API 36)',
    appVersion: '1.0.0+1',
    operatorId: 'W-01',
    role: WorkerRoles.admin,
    registered: true,
    isTest: false,
  );
  final visits = VisitRepository(db);
  final people = [
    ('A', '52', 'male', 'cbnaat;chest_xray', 36, 'confirmed_ptb'),
    ('B', '34', 'female', 'cbnaat;afb_smear', 30, 'not_tb'),
    ('D', '27', 'female', 'none', 23, 'not_tb'),
    ('C', '61', 'male', 'afb_smear;chest_xray', 17, 'not_tb'),
    ('A', '45', 'female', 'cbnaat;culture', 15, 'confirmed_ptb'),
    ('B', '39', 'male', 'cbnaat', 5, null),
    ('D', '22', 'male', 'none', 0, null),
    ('A', '58', 'male', 'cbnaat;culture', 0, null),
  ];
  for (final (i, (group, age, sex, tests, daysAgo, diagnosis)) in people.indexed) {
    final visit = await visits.createVisit(context: context, formId: 'visit', formVersion: _visitForm.version);
    final studyId = await visits.assignStudyId(visit.id, cohort: group);
    final answers = {
      'cohort': group,
      'consent_written': 'yes',
      'consent_audio_storage': 'yes',
      'consent_future_research': 'yes',
      'age_years': age,
      'sex': sex,
      'cough': group == 'D' ? 'no' : 'yes',
      'fever': group == 'A' ? 'yes' : 'no',
      'xray_available': 'no',
      'tests_planned': tests,
    };
    for (final MapEntry(:key, :value) in answers.entries) {
      await visits.saveAnswer(visitId: visit.id, key: key, value: value, formVersion: _visitForm.version);
    }
    final row = (await visits.visit(visit.id))!;
    await db
        .into(db.audioAttempts)
        .insert(
          attemptRow(row, 'demo$i', AttemptType.solicited).copyWith(
            status: const Value(AttemptStatus.accepted),
            coughCount: const Value(5),
          ),
        );
    await visits.completeVisit(visit.id, finishStep: 11);
    final day = DateTime.now().toUtc().subtract(Duration(days: daysAgo));
    await (db.update(db.visits)..where((v) => v.id.equals(visit.id))).write(
      VisitsCompanion(createdAt: Value(day), updatedAt: Value(day), completedAt: Value(day)),
    );
    await (db.update(db.participants)..where((x) => x.studyId.equals(studyId))).write(ParticipantsCompanion(createdAt: Value(day)));
    if (diagnosis == null) continue;
    await LabRepository(db).saveClassification(
      studyId: studyId,
      formId: 'labs',
      formVersion: _labForm.version,
      values: {'xray_read': 'not_read', 'final_classification': diagnosis},
      summaryKey: 'final_classification',
      stamp: _stamp,
    );
  }
  return user;
}

Finder _in(String key, Finder matching) => find.descendant(of: find.byKey(ValueKey(key)), matching: matching);

void main() {
  testWidgets('README pictures', timeout: const Timeout(Duration(minutes: 10)), (t) async {
    debugDisableShadows = false;
    await t.runAsync(_loadFonts);
    turnOffAnimations(t);
    addTearDown(t.view.reset);
    final db = memoryDatabase();
    _media = Directory.systemTemp.createTempSync('ai4tb_readme');
    _xray = File(p.join(_media.path, 'scan.dcm'))..writeAsBytesSync(List.generate(2400000, (i) => (i * 7) % 256));
    _recorder = _HeldRecorder();
    Directory(_outDir).createSync(recursive: true);

    Future<void> tap(Finder finder) async {
      await t.ensureVisible(finder.first);
      await t.tap(finder.first);
      await _settle(t, 5);
    }

    Future<void> choose(String key, String label) => tap(_in(key, find.text(label)));
    Future<void> type(String key, String text) async {
      await t.enterText(_in(key, find.byType(TextField)), text);
      await _settle(t, 2);
    }

    Future<void> next() => tap(find.text('Next'));
    Future<void> unfocus() async {
      FocusManager.instance.primaryFocus?.unfocus();
      await _settle(t, 2);
    }

    _size(t, _tall);

    // A phone in normal use.
    final user = (await t.runAsync(() => _fillPhone(db)))!;
    await t.pumpWidget(_app(db, user: user));
    await _until(t, find.text('Start new participant'));
    await _shoot(t, 'home');

    // One visit, step by step.
    await tap(find.text('Start new participant'));
    await tap(find.byKey(const ValueKey('visit_site_yes')));
    await choose('cohort', 'A · Confirmed TB');
    await next();
    await choose('consent_written', 'Yes');
    await type('consent_serial', 'CF-009');
    await choose('consent_given_by', 'The participant');
    await choose('consent_audio_storage', 'Yes');
    await choose('consent_future_research', 'Yes');
    await unfocus();
    await next();
    final ids = _in('hospital_reg_no', find.byType(TextField));
    await t.enterText(ids.at(0), 'DEMO-9');
    await t.enterText(ids.at(1), 'DEMO-9');
    await _settle(t, 4);
    await next();
    await type('age_years', '45');
    await choose('sex', 'Female');
    await next();
    await type('height_cm', '158');
    await type('weight_kg', '51');
    await type('temperature_f', '99.4');
    await type('heart_rate', '84');
    await next();
    await choose('cough', 'Yes');
    await type('cough_days', '21');
    await choose('cough_productive', 'Yes');
    await choose('haemoptysis', 'No');
    await choose('fever', "Don't know");
    await choose('night_sweats', 'No');
    await choose('weight_loss', 'Yes');
    await unfocus();
    await next();
    for (final key in ['smoked_7d', 'diabetes', 'prev_tb_treatment', 'known_copd', 'known_asthma', 'on_tb_treatment']) {
      await choose(key, 'No');
    }
    await choose('hiv_status', 'Negative');
    await next();

    await _until(t, find.text('Skip guide'));
    await tap(find.text('Skip guide'));
    for (final key in ['env_room_quiet', 'env_fan_off', 'env_mask_removed', 'env_no_talking']) {
      await choose(key, 'Yes');
    }
    await choose('env_location', 'OPD room');
    await tap(find.text('Tap to start'));
    await _until(t, find.text('Ask for 5 strong coughs'));
    const loudness = [.03, .04, .5, .9, .6, .2, .05, .04, .7, .95, .4, .1, .04, .05, .8, .7, .3, .06, .04, .6, .85, .5, .1, .05];
    for (final (i, peak) in [...loudness, ...loudness].indexed) {
      _recorder.level(peak, 0.13 * i);
      await t.pump(const Duration(milliseconds: 60));
    }
    await _shoot(t, 'recording', show: find.text('Recording'));
    _recorder.finish();
    await _until(t, find.text('Keep this recording'));
    await tap(find.text('Keep this recording'));
    await _settle(t);
    await next();
    await choose('xray_available', 'Yes');
    await choose('xray_view', 'PA (back to front)');
    await tap(find.text('Choose file'));
    await _until(t, find.text('✓ Copied exactly (checksum matches)'));
    await next();
    await choose('tests_planned', 'Sputum CBNAAT (GeneXpert)');
    await choose('tests_planned', 'Sputum AFB smear');
    await choose('tests_planned', 'Chest X-ray');
    await next();
    await tap(find.text('Finish visit'));
    await tap(find.descendant(of: find.byType(AlertDialog), matching: find.text('Finish visit')));
    await _until(t, find.text('Visit finished'));
    await _shoot(t, 'finish');

    await t.pumpWidget(const SizedBox());
    await _settle(t, 2);

    for (final MapEntry(key: name, value: shot) in _shots.entries) {
      await _save(t, name, await _draw(t, _framed, _PhoneFrame(shot)));
    }
    await _save(t, 'banner', await _draw(t, const Size(1200, 600), const _Hero()));
    await _save(t, 'download', await _draw(t, const Size(480, 104), const _DownloadButton()));

    // The app's own moving pictures of the man and the woman coughing.
    t.platformDispatcher.clearAccessibilityFeaturesTestValue();
    const size = Size(360, 260);
    const step = 120;
    t.view.devicePixelRatio = 2;
    t.view.physicalSize = size * 2;
    for (final (name, people) in [('man', Illustrations.man), ('woman', Illustrations.woman)]) {
      final key = GlobalKey();
      await t.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          home: RepaintBoundary(
            key: key,
            child: ColoredBox(color: AppColors.primaryWash, child: IllustrationView(people.strong)),
          ),
        ),
      );
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 500)));
      await t.pump();
      await t.pump();
      await t.pump(const Duration(seconds: 6));
      final frames = <Uint8List>[];
      for (var i = 0; i < 6000 ~/ step; i++) {
        final image = await _capture(t, key, scale: 1);
        frames.add((await t.runAsync(() => _png(image)))!);
        image.dispose();
        await t.pump(const Duration(milliseconds: step));
      }
      File('$_outDir/$name.png').writeAsBytesSync(_movingPng(frames, milliseconds: step));
      await t.pumpWidget(const SizedBox());
    }

    await t.pumpWidget(const SizedBox());
    await t.pump(Duration.zero);
    await t.runAsync(db.close);
    _media.deleteSync(recursive: true);
    debugDisableShadows = true;
  });
}
