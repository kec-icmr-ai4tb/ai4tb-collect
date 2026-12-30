import 'dart:convert';
import 'dart:io';

import 'package:ai4tb_collect/app.dart';
import 'package:ai4tb_collect/core/auth/auth_controller.dart';
import 'package:ai4tb_collect/core/audio/audio_providers.dart';
import 'package:ai4tb_collect/core/context/app_context.dart';
import 'package:ai4tb_collect/core/db/app_database.dart';
import 'package:ai4tb_collect/core/db/audio_repository.dart';
import 'package:ai4tb_collect/core/db/db_providers.dart';
import 'package:ai4tb_collect/core/db/settings_store.dart';
import 'package:ai4tb_collect/core/ui/illustrations.dart';
import 'package:ai4tb_collect/core/db/visit_repository.dart';
import 'package:ai4tb_collect/core/export/export_check.dart';
import 'package:ai4tb_collect/core/forms/form_definition.dart';
import 'package:ai4tb_collect/core/forms/form_providers.dart';
import 'package:ai4tb_collect/core/i18n/locale_controller.dart';
import 'package:ai4tb_collect/core/storage/download_saver.dart';
import 'package:ai4tb_collect/core/storage/media_dirs.dart';
import 'package:ai4tb_collect/features/upload/upload_providers.dart';
import 'package:ai4tb_collect/features/xray/xray_section.dart';
import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import '../helpers/dicom_builder.dart';
import '../helpers/fake_cloud.dart';
import '../helpers/fake_devices.dart';
import '../helpers/motion_off.dart';
import '../helpers/test_db.dart';

final _form = FormDefinition.parse(File(visitFormAsset).readAsStringSync());

late Directory _media;
late File _xraySource;
late FakeXrayPicker _picker;

Widget _app(AppDatabase db, {List<int> Function(double)? samples}) => ProviderScope(
  key: UniqueKey(),
  retry: (retryCount, error) => null,
  overrides: [
    appDatabaseProvider.overrideWithValue(db),
    initialLanguageProvider.overrideWithValue('en'),
    appContextProvider.overrideWith((ref) async => testAppContext),
    authProvider.overrideWith(() => AuthController(SignedIn(testAdmin))),
    pinHasherProvider.overrideWithValue(fastHasher),
    visitFormProvider.overrideWith((ref) async => _form),
    mediaDirsProvider.overrideWith((ref) async => MediaDirs.under(_media.path)),
    nativeRecorderProvider.overrideWithValue(FakeRecorder(samples ?? goodCoughs)),
    micAccessProvider.overrideWithValue(const FakeMic()),
    xrayPickerProvider.overrideWithValue(_picker),
    labFormProvider.overrideWith((ref) async => _labForm),
    downloadSaverProvider.overrideWithValue(_downloads),
    cloudAccountProvider.overrideWithValue(_account),
    cloudStoreFactoryProvider.overrideWithValue(() => _cloud),
  ],
  child: const Ai4tbApp(),
);

final _labForm = FormDefinition.parse(File(labFormAsset).readAsStringSync());
late _FakeDownloads _downloads;
late FakeCloud _cloud;
late FakeCloudAccount _account;

class _FakeDownloads implements DownloadSaver {
  final saved = <String>[];

  @override
  Future<bool> available() async => true;

  @override
  Future<String> save(File file, {String mimeType = 'application/zip'}) async {
    saved.add(file.path);
    return 'Download/AI4TB/${p.basename(file.path)}';
  }
}

/// Waits for work that runs outside the test's fake clock (files, background isolates).
Future<void> _waitFor(WidgetTester t, Finder finder) async {
  for (var i = 0; i < 200 && finder.evaluate().isEmpty; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 25)));
    await t.pump(const Duration(milliseconds: 100));
  }
  await t.pumpAndSettle();
}

/// Like [_waitFor], and also waits until no spinner is turning (so the screen can settle).
Future<void> _waitQuiet(WidgetTester t, Finder finder) async {
  bool busy() =>
      finder.evaluate().isEmpty ||
      find.byType(CircularProgressIndicator).evaluate().isNotEmpty ||
      find.byType(LinearProgressIndicator).evaluate().isNotEmpty;
  for (var i = 0; i < 300 && busy(); i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 25)));
    await t.pump(const Duration(milliseconds: 100));
  }
  await t.pumpAndSettle();
}

Finder _in(String questionKey, Finder matching) =>
    find.descendant(of: find.byKey(ValueKey(questionKey)), matching: matching);

Future<void> _choose(WidgetTester t, String key, String label) async {
  await t.tap(_in(key, find.text(label)));
  await t.pumpAndSettle();
}

Future<void> _type(WidgetTester t, String key, String text) async {
  await t.enterText(_in(key, find.byType(TextField)), text);
  await t.pumpAndSettle();
}

Future<void> _tap(WidgetTester t, String text) async {
  await t.tap(find.text(text));
  await t.pumpAndSettle();
}

/// Lets real file reads and writes finish (they do not run on the test's fake clock).
Future<void> _settleFiles(WidgetTester t) async {
  for (var i = 0; i < 40; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await t.pump(const Duration(milliseconds: 100));
  }
  await t.pumpAndSettle();
}

Future<void> _tapAndWaitForFiles(WidgetTester t, Finder finder) async {
  await t.tap(finder);
  await t.pump();
  await _settleFiles(t);
}

bool _enabled(WidgetTester t, String label) {
  final button = t.widget<ButtonStyleButton>(
    find.ancestor(of: find.text(label), matching: find.byWidgetPredicate((w) => w is ButtonStyleButton)).first,
  );
  return button.onPressed != null;
}

bool _nextEnabled(WidgetTester t) => _enabled(t, 'Next');

Future<void> _start(WidgetTester t, AppDatabase db, {List<int> Function(double)? samples}) async {
  t.view.physicalSize = const Size(1000, 6000);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  turnOffAnimations(t);
  addTearDown(() => _close(t));
  await t.pumpWidget(_app(db, samples: samples));
  await t.pumpAndSettle();
  await _newVisit(t);
}

/// Home: start a visit and confirm the hospital.
Future<void> _newVisit(WidgetTester t) async {
  await _tap(t, 'Start new participant');
  expect(find.byKey(const ValueKey('visit_site_yes')), findsOneWidget, reason: 'every visit confirms the hospital');
  await t.tap(find.byKey(const ValueKey('visit_site_yes')));
  await t.pumpAndSettle();
}

Future<void> _typeTwice(WidgetTester t, String key, String text, {String? again}) async {
  final boxes = _in(key, find.byType(TextField));
  await t.enterText(boxes.at(0), text);
  await t.enterText(boxes.at(1), again ?? text);
  await t.pumpAndSettle();
}


Future<void> _eligibility(WidgetTester t) async {
  await _choose(t, 'cohort', 'A · Confirmed TB');
  await _choose(t, 'recruitment_source', 'Outpatient department (OPD)');
  await _tap(t, 'Next');
}

Future<void> _consent(WidgetTester t, {String audio = 'Yes'}) async {
  await _choose(t, 'consent_written', 'Yes');
  await _type(t, 'consent_serial', 'CF-001');
  await _choose(t, 'consent_given_by', 'The participant');
  await _choose(t, 'consent_audio_storage', audio);
  await _choose(t, 'consent_future_research', 'Yes');
  await _tap(t, 'Next');
}

Future<void> _registration(WidgetTester t, {String id = 'OPD-123'}) async {
  await _typeTwice(t, 'hospital_reg_no', id);
  await _tap(t, 'Next');
}

Future<void> _demographics(WidgetTester t, {String sex = 'Male'}) async {
  await _type(t, 'age_years', '45');
  await _choose(t, 'sex', sex);
  await _tap(t, 'Next');
}

Future<void> _vitals(WidgetTester t) async {
  await _type(t, 'height_cm', '165');
  await _type(t, 'weight_kg', '58');
  await _type(t, 'temperature_f', '98.6');
  await _type(t, 'heart_rate', '80');
  await _tap(t, 'Next');
}

Future<void> _symptoms(WidgetTester t) async {
  await _choose(t, 'cough', 'Yes');
  await _type(t, 'cough_days', '21');
  await _choose(t, 'cough_productive', 'Yes');
  await _choose(t, 'haemoptysis', 'No');
  await _choose(t, 'night_sweats', 'No');
  await _choose(t, 'fever', "Don't know");
  await _choose(t, 'weight_loss', 'Yes');
  for (final key in ['chest_pain', 'breathlessness', 'fatigue', 'appetite_loss']) {
    await _choose(t, key, 'No');
  }
  await _tap(t, 'Next');
}

Future<void> _riskFactors(WidgetTester t) async {
  expect(find.byKey(const ValueKey('smoked_7d')).hitTestable(), findsNothing);
  await _choose(t, 'smoking', 'Smokes now');
  await _choose(t, 'smoked_7d', 'No');
  expect(find.byKey(const ValueKey('smoking_type')), findsNothing);
  await _choose(t, 'alcohol', 'Never');
  await _choose(t, 'diabetes', 'No');
  await _choose(t, 'hiv_status', 'Negative');
  await _choose(t, 'prev_tb_treatment', 'No');
  await _choose(t, 'known_copd', 'No');
  await _choose(t, 'known_asthma', 'No');
  await _choose(t, 'on_tb_treatment', 'No');
  await _tap(t, 'Next');
}

Future<void> _toCoughStep(WidgetTester t, AppDatabase db, {List<int> Function(double)? samples, String sex = 'Male'}) async {
  await _start(t, db, samples: samples);
  await _eligibility(t);
  await _consent(t);
  await _registration(t);
  await _demographics(t, sex: sex);
  await _vitals(t);
  await _symptoms(t);
  await _riskFactors(t);
}

String _picture(WidgetTester t) => t.widget<IllustrationView>(find.byType(IllustrationView)).illustration.id;

Future<void> _checklist(WidgetTester t) async {
  if (find.text('Skip guide').evaluate().isNotEmpty) await _tap(t, 'Skip guide');
  for (final key in ['env_room_quiet', 'env_fan_off', 'env_mask_removed', 'env_no_talking']) {
    await _choose(t, key, 'Yes');
  }
  await _choose(t, 'env_location', 'OPD room');
}

/// Closes the app and lets the database finish closing its live queries.
Future<void> _close(WidgetTester t) async {
  await t.pumpWidget(const SizedBox());
  await t.pump(Duration.zero);
}

Future<VisitRow> _onlyVisit(AppDatabase db) async => (await db.select(db.visits).get()).single;

Finder _inDialog(String text) => find.descendant(of: find.byType(AlertDialog), matching: find.text(text));

/// Drives a whole visit to Finish (a good cough, no X-ray) and goes back to Home.
Future<void> _finishVisit(WidgetTester t, AppDatabase db) async {
  await _toCoughStep(t, db);
  await _checklist(t);
  await _tapAndWaitForFiles(t, find.text('Tap to start'));
  await _tapAndWaitForFiles(t, find.text('Keep this recording'));
  await _tap(t, 'Next');
  await _choose(t, 'xray_available', 'No');
  await _tap(t, 'Next');
  await _tests(t, ['Sputum CBNAAT (GeneXpert)']);
  await _tap(t, 'Finish visit');
  await t.tap(_inDialog('Finish visit'));
  await t.pumpAndSettle();
  await _tap(t, 'Back to home');
}

/// On the record screen: taps Amend on the section called [stepTitle] and picks [reason].
Future<void> _amendStep(WidgetTester t, String stepTitle, String reason) async {
  final title = find.text(stepTitle);
  await t.scrollUntilVisible(title, 300, scrollable: find.byType(Scrollable).first);
  final card = find.ancestor(of: title, matching: find.byType(Card));
  await t.tap(find.descendant(of: card, matching: find.text('Amend')));
  await t.pumpAndSettle();
  await _tap(t, reason);
}

/// The tests step: ticks [labels] (the hospital's tests are offered) and goes on to Review.
Future<void> _tests(WidgetTester t, List<String> labels) async {
  for (final label in labels) {
    await _choose(t, 'tests_planned', label);
  }
  await _tap(t, 'Next');
}

Future<void> _scrollTo(WidgetTester t, String text) =>
    t.scrollUntilVisible(find.text(text), 300, scrollable: find.byType(Scrollable).first);

void main() {
  late AppDatabase db;

  setUp(() {
    db = memoryDatabase();
    _downloads = _FakeDownloads();
    _cloud = FakeCloud();
    _account = FakeCloudAccount();
    _media = Directory.systemTemp.createTempSync('ai4tb_media');
    _xraySource = File(p.join(_media.path, 'picked_scan.dcm'))
      ..writeAsBytesSync(dicomBytes(width: 60, height: 40));
    _picker = FakeXrayPicker(_xraySource);
  });

  tearDown(() async {
    await db.close();
    _media.deleteSync(recursive: true);
  });

  testWidgets('steps 1 to 7 save every answer in the right place', (t) async {
    await _start(t, db);
    expect(find.text('Step 1 of 12'), findsOneWidget);
    expect(find.text('TEST DATA · this phone is not registered yet'), findsOneWidget);
    expect(_nextEnabled(t), isFalse);
    expect(find.textContaining('Still to answer: Study group'), findsOneWidget);

    await _eligibility(t);
    expect(find.text('Step 2 of 12'), findsOneWidget);
    await _consent(t);

    expect(find.text('Step 3 of 12'), findsOneWidget);
    expect(find.text('TEST-HUB-0001'), findsNothing, reason: 'the study ID is made once the hospital ID is in');
    expect(find.byKey(const ValueKey('nikshay_id')), findsNothing);
    expect(find.byKey(const ValueKey('contact_phone')), findsNothing);
    await _typeTwice(t, 'hospital_reg_no', 'opd-123', again: 'opd-132');
    expect(find.textContaining('The two entries are not the same'), findsOneWidget);
    expect(_nextEnabled(t), isFalse);
    await _registration(t, id: ' opd-123 ');

    expect(find.text('Step 4 of 12'), findsOneWidget);
    expect(find.text('TEST-HUB-0001'), findsWidgets);
    await _demographics(t);

    await _type(t, 'height_cm', '165');
    await _type(t, 'weight_kg', '58');
    expect(_in('bmi', find.text('21.3 kg/m²')), findsOneWidget);
    await _type(t, 'temperature_f', '98.6');
    await _type(t, 'heart_rate', '80');
    expect(_in('spo2', find.textContaining('(optional)', findRichText: true)), findsOneWidget);
    expect(_in('heart_rate', find.textContaining('(optional)', findRichText: true)), findsNothing);
    await _type(t, 'respiratory_rate', '18');
    await _tap(t, 'Next');

    expect(find.text('Step 6 of 12'), findsOneWidget);
    expect(find.byKey(const ValueKey('cough_days')), findsNothing);
    await _symptoms(t);
    await _riskFactors(t);

    expect(find.text('Step 8 of 12'), findsOneWidget);
    expect(find.text('Cough recording'), findsOneWidget);

    final visit = await _onlyVisit(db);
    expect(visit.currentStep, 7);
    expect(visit.studyId, 'TEST-HUB-0001');
    final repo = VisitRepository(db);
    final answers = await repo.answers(visit.id);
    expect(answers['cohort'], 'A');
    expect(answers['fever'], 'dont_know');
    expect(answers['haemoptysis'], 'no');
    expect(answers['respiratory_rate'], '18');
    expect(answers['spo2'], 'not_answered');
    expect(answers['smoked_7d'], 'no');
    expect(answers.containsKey('other_symptoms'), isFalse, reason: 'no longer asked');
    expect(answers['bmi'], '21.3');
    expect(answers['temperature_f'], '98.6');
    expect(answers.containsKey('fever_days'), isFalse);
    for (final key in ['hospital_reg_no', 'nikshay_id', 'contact_phone']) {
      expect(answers.containsKey(key), isFalse, reason: '$key must never be in answers');
    }
    expect(await repo.identifiers('TEST-HUB-0001'), {'hospital_reg_no': 'OPD-123'}, reason: 'trimmed and in capitals');
    expect(await repo.consent(visit.id), isNotNull);
    expect((await repo.participant('TEST-HUB-0001'))!.cohort, 'A');
    expect((await db.select(db.answers).get()).every((a) => a.formVersion == _form.version), isTrue);
    await _close(t);
  });

  testWidgets('a full visit: cough recording, X-ray, review, finish and lock', (t) async {
    await _toCoughStep(t, db);
    expect(find.text('Sit upright, mask off'), findsOneWidget, reason: 'the picture guide comes first');
    expect(_picture(t), 'cough_sit', reason: 'a man for a male participant');
    await _tap(t, 'Skip guide');
    expect(find.text('Answer the questions above first, then record.'), findsOneWidget);
    await _checklist(t);
    expect(_nextEnabled(t), isFalse);

    await _tapAndWaitForFiles(t, find.text('Tap to start'));
    expect(find.text('GOOD'), findsOneWidget);
    expect(find.text('5 coughs detected'), findsOneWidget);
    final recorded = await db.select(db.audioAttempts).get();
    expect(recorded.map((a) => a.type), unorderedEquals([AttemptType.ambient, AttemptType.solicited]), reason: 'silence, then the cough');
    await _tapAndWaitForFiles(t, find.text('Keep this recording'));
    expect(find.text('✓ Cough recording accepted'), findsOneWidget);
    expect(_nextEnabled(t), isTrue);
    await _tap(t, 'Next');

    expect(find.text('Step 9 of 12'), findsOneWidget);
    await _choose(t, 'xray_available', 'No');
    await _tap(t, 'Next');

    expect(find.text('Step 10 of 12'), findsOneWidget);
    expect(_nextEnabled(t), isFalse);
    expect(_in('tests_planned', find.text('TrueNat')), findsNothing, reason: 'not done at this hospital');
    await _choose(t, 'tests_planned', 'None of these yet');
    await _choose(t, 'tests_planned', 'Sputum CBNAAT (GeneXpert)');
    await _tests(t, ['Sputum AFB smear']);
    expect((await VisitRepository(db).answers((await _onlyVisit(db)).id))['tests_planned'], 'cbnaat;afb_smear');

    expect(find.text('Step 11 of 12'), findsOneWidget);
    expect(find.textContaining('TEST-HUB-0001_solicited_a1.wav · 5 coughs'), findsOneWidget);
    expect(_enabled(t, 'Finish visit'), isTrue);

    await t.tap(find.text('Edit').at(4));
    await t.pumpAndSettle();
    expect(find.text('Step 5 of 12'), findsOneWidget);
    await _tap(t, 'Back to review');
    expect(find.text('Step 11 of 12'), findsOneWidget);

    await _tap(t, 'Finish visit');
    expect(find.text('Finish and lock this visit?'), findsOneWidget);
    await t.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text('Finish visit')));
    await t.pumpAndSettle();
    expect(find.text('Visit finished'), findsOneWidget);
    expect(find.text('Step 12 of 12'), findsOneWidget);
    expect(find.text('Hospital ID: OPD-123'), findsOneWidget);

    final visit = await _onlyVisit(db);
    expect(visit.status, VisitStatus.completed);
    expect(visit.completedAt, isNotNull);

    final attempts = await db.select(db.audioAttempts).get();
    expect(attempts, hasLength(2));
    final ambient = attempts.singleWhere((a) => a.type == AttemptType.ambient);
    final cough = attempts.singleWhere((a) => a.type == AttemptType.solicited);
    expect(ambient.status, AttemptStatus.accepted);
    expect(cough.status, AttemptStatus.accepted);
    expect(cough.studyId, 'TEST-HUB-0001');
    expect(cough.fileName, 'TEST-HUB-0001_solicited_a1.wav');
    expect(cough.ambientAttemptId, ambient.id);
    expect(cough.isTest, isTrue);
    expect(cough.formVersion, _form.version);
    expect(cough.operatorId, 'DEV');
    expect(cough.deviceModel, 'Test Phone');

    // Every detail shown on the recording card is stored.
    expect(cough.formatOk, isTrue);
    expect(cough.audioFormat, 'PCM');
    expect(cough.sampleRate, 44100);
    expect(cough.bitsPerSample, 16);
    expect(cough.channels, 1);
    expect(cough.durationSeconds, 10.0);
    expect(cough.audioSource, 'UNPROCESSED');
    expect(cough.autoGain, 'not_present');
    expect(cough.noiseSuppression, 'off');
    expect(cough.echoCancellation, 'off');
    expect(cough.peakDbfs, isNotNull);
    expect(cough.rmsDbfs, isNotNull);
    expect(cough.clippingPercent, 0);
    expect(cough.stopReason, 'max_duration');
    expect(cough.coughCount, 5);
    expect(cough.quality, 'good');
    expect(jsonDecode(cough.environment!), containsPair('env_room_quiet', 'yes'));

    final wav = File(p.join(_media.path, 'recordings', cough.fileName));
    final bytes = await t.runAsync(wav.readAsBytes);
    expect(cough.fileSizeBytes, bytes!.length);
    expect(cough.sha256, sha256.convert(bytes).toString());

    await _tap(t, 'Back to home');
    expect(find.text('Start new participant'), findsOneWidget);
    expect(find.text('0'), findsNWidgets(1));
    await _close(t);
  });

  testWidgets('failed recordings are kept, and after 3 tries one can be used with a reason', (t) async {
    await _toCoughStep(t, db, samples: softCoughs, sex: 'Female');
    expect(_picture(t), 'cough_sit_woman', reason: 'a woman for a female participant');
    await _tap(t, 'Show to participant');
    expect(_picture(t), 'cough_sit_woman');
    await _tap(t, 'Back');
    await _checklist(t);

    for (var attempt = 1; attempt <= 3; attempt++) {
      await _tapAndWaitForFiles(t, find.text('Tap to start'));
      expect(find.text('RETRY'), findsOneWidget);
      expect(_picture(t), 'quality_too_quiet_woman');
      expect(find.text('This attempt is kept and marked "rejected".'), findsOneWidget);
      expect(find.text('Keep this recording'), findsNothing);
      expect(find.text('Use this recording anyway'), attempt < 3 ? findsNothing : findsOneWidget);
      if (attempt < 3) await _tapAndWaitForFiles(t, find.text('Record again'));
    }

    await _tap(t, 'Use this recording anyway');
    await _tapAndWaitForFiles(t, find.text('The participant cannot cough any more'));
    expect(find.text('⚠ Accepted with a flag: The participant cannot cough any more'), findsOneWidget);
    expect(_nextEnabled(t), isTrue);

    final coughs = (await db.select(db.audioAttempts).get()).where((a) => a.type == AttemptType.solicited).toList();
    expect(coughs.map((a) => a.status), [AttemptStatus.rejected, AttemptStatus.rejected, AttemptStatus.acceptedFlagged]);
    expect(coughs.first.statusReason, 'too_quiet,few_coughs');
    expect(coughs.last.statusReason, 'cannot_cough_more');

    // Each attempt has its own quiet-room sample. Test recordings can be deleted for good.
    await _tap(t, 'All recordings for this participant (6)');
    await t.tap(find.byTooltip('Delete (test data)').at(4));
    await t.pumpAndSettle();
    await _tapAndWaitForFiles(t, find.descendant(of: find.byType(AlertDialog), matching: find.text('Delete')));
    final left = await db.select(db.audioAttempts).get();
    expect(left, hasLength(5));
    expect(left.any((a) => a.fileName == 'TEST-HUB-0001_solicited_a1.wav'), isFalse);
    expect(File(p.join(_media.path, 'recordings', 'TEST-HUB-0001_solicited_a1.wav')).existsSync(), isFalse);
    await _close(t);
  });

  testWidgets('no audio consent skips the cough step; an X-ray file is copied exactly', (t) async {
    await _start(t, db);
    await _eligibility(t);
    await _consent(t, audio: 'No');
    await _registration(t);
    await _demographics(t);
    await _vitals(t);
    await _symptoms(t);
    await _riskFactors(t);

    expect(find.text('Step 9 of 12'), findsOneWidget);
    await _tap(t, 'Back');
    expect(find.text('Step 7 of 12'), findsOneWidget);
    await _tap(t, 'Next');

    await _choose(t, 'xray_available', 'Yes');
    expect(find.text('What will you attach?'), findsNothing);
    await _choose(t, 'xray_view', 'PA (back to front)');
    expect(find.text('Attach the X-ray file.'), findsOneWidget);

    await _tapAndWaitForFiles(t, find.text('Choose file'));
    expect(find.text('✓ Copied exactly (checksum matches)'), findsOneWidget);
    expect(find.text('TEST-HUB-0001_xray_1.dcm'), findsOneWidget);
    expect(_picker.cleared, 1, reason: 'no temporary copy stays behind');

    await _waitQuiet(t, find.byType(RawImage));
    await t.ensureVisible(find.text('View X-ray'));
    await t.pumpAndSettle();
    await _tap(t, 'View X-ray');
    expect(find.byType(InteractiveViewer), findsOneWidget);
    await t.pageBack();
    await t.pumpAndSettle();

    final dicom = _xraySource.readAsBytesSync();
    _xraySource.writeAsStringSync('%PDF-1.7 a report');
    await t.ensureVisible(find.text('Choose file'));
    await t.pumpAndSettle();
    await _tapAndWaitForFiles(t, find.text('Choose file'));
    expect(find.textContaining('This is not an X-ray file'), findsOneWidget);
    expect(await t.runAsync(() => db.select(db.xrayFiles).get()), hasLength(1));
    _xraySource.writeAsBytesSync(dicom);
    await _tap(t, 'Next');
    await _tests(t, ['Chest X-ray']);

    expect(find.text('Step 11 of 12'), findsOneWidget);
    expect(find.text('Skipped: the participant did not agree to storing the cough recording.'), findsOneWidget);
    expect(_enabled(t, 'Finish visit'), isTrue);
    await t.scrollUntilVisible(find.text('View X-ray'), -300, scrollable: find.byType(Scrollable).first);
    expect(find.text('View X-ray'), findsOneWidget);

    final row = (await db.select(db.xrayFiles).get()).single;
    final original = _xraySource.readAsBytesSync();
    final copy = File(p.join(_media.path, 'xray', row.fileName)).readAsBytesSync();
    expect(copy, original);
    expect(row.sha256, sha256.convert(original).toString());
    expect(row.sourceType, 'digital_file');
    expect(row.mayContainIdentifiers, isTrue);
    await _close(t);
  });

  testWidgets('a visit closed mid-way resumes at the same step with its answers', (t) async {
    await _start(t, db);
    await _eligibility(t);
    await _consent(t);
    await _registration(t, id: 'OPD-9');
    await _type(t, 'age_years', '45');

    // Close the app without pressing anything, then open it again.
    await _close(t);
    await t.pumpWidget(_app(db));
    await t.pumpAndSettle();

    expect(find.text('1'), findsWidgets);
    await _tap(t, 'Continue unfinished visit');
    expect(find.text('TEST-HUB-0001'), findsOneWidget);
    expect(find.text('Step 4 of 12: About the participant'), findsOneWidget);
    await _tap(t, 'TEST-HUB-0001');

    expect(find.text('Step 4 of 12'), findsOneWidget);
    expect(_in('age_years', find.text('45')), findsOneWidget);

    await _tap(t, 'Back');
    expect(find.text('Step 3 of 12'), findsOneWidget);
    expect(_in('hospital_reg_no', find.text('OPD-9')), findsNWidgets(2));
    await _tap(t, 'Back');
    expect(find.text('Step 2 of 12'), findsOneWidget);
    expect(_in('consent_serial', find.text('CF-001')), findsOneWidget);
    expect(_nextEnabled(t), isTrue);
    await _close(t);
  });

  testWidgets('Save & exit keeps the visit; test data can then be deleted', (t) async {
    await _start(t, db);
    await _choose(t, 'cohort', 'D · Healthy control');
    await _tap(t, 'Save & exit');
    expect(find.text('Start new participant'), findsOneWidget);
    await _tap(t, 'Continue unfinished visit');
    expect(find.text('No study ID yet'), findsOneWidget);
    expect(await VisitRepository(db).answers((await _onlyVisit(db)).id), {'cohort': 'D'});

    await t.pageBack();
    await t.pumpAndSettle();
    await _tap(t, 'Settings');
    await _tap(t, 'Delete all test data');
    expect(find.text('Delete all test data?'), findsOneWidget);
    await _tapAndWaitForFiles(t, find.descendant(of: find.byType(AlertDialog), matching: find.text('Delete')));
    expect(find.text('Deleted 1 test visits and 0 files.'), findsOneWidget);
    expect(await db.select(db.visits).get(), isEmpty);
    await _close(t);
  });

  testWidgets('the language is changed in Settings only, applies everywhere and is remembered', (t) async {
    await _start(t, db);
    expect(find.text('தமிழ்'), findsNothing, reason: 'no language switch in a visit');
    await _tap(t, 'Save & exit');
    expect(find.text('தமிழ்'), findsNothing, reason: 'no language switch on Home');
    expect(t.getSize(find.byKey(const ValueKey('home_header'))).width, 1000, reason: 'the header fills the width');
    await _tap(t, 'Settings');
    await _tap(t, 'தமிழ்');
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    await _tap(t, 'முடிக்கப்படாத வருகையைத் தொடர்');
    expect(find.text('முடிக்கப்படாத வருகைகள்'), findsOneWidget);
    await t.tap(find.text('இன்னும் ஆய்வு எண் இல்லை'));
    await t.pumpAndSettle();
    expect(find.text('படி 1 / 12'), findsOneWidget);
    expect(find.text('ஆய்வுக் குழு'), findsOneWidget);
    expect(find.text('சேமித்து வெளியேறு'), findsOneWidget);
    expect(find.text('அடுத்து'), findsOneWidget);

    await _tap(t, 'சேமித்து வெளியேறு');
    expect(find.text('புதிய பங்கேற்பாளரைத் தொடங்கு'), findsOneWidget);
    expect(await loadSavedLanguage(SettingsStore(db)), 'ta');
    await _close(t);
  });

  testWidgets('the keyboard closes on tapping an answer or scrolling, and stays for the next box', (t) async {
    await _start(t, db);
    await _eligibility(t);
    await _consent(t);
    await _registration(t);
    Future<void> type(String key, String text) async {
      await t.tap(_in(key, find.byType(TextField)));
      await _type(t, key, text);
      expect(t.testTextInput.isVisible, isTrue);
    }

    await type('age_years', '45');
    await _choose(t, 'sex', 'Male');
    expect(t.testTextInput.isVisible, isFalse);
    final visit = await _onlyVisit(db);
    expect(await VisitRepository(db).answers(visit.id), allOf(containsPair('sex', 'male'), containsPair('age_years', '45')));
    await _tap(t, 'Next');

    t.view.physicalSize = const Size(700, 900);
    await t.pumpAndSettle();
    await type('height_cm', '165');
    await t.tap(_in('weight_kg', find.byType(TextField)));
    await t.pumpAndSettle();
    expect(t.testTextInput.isVisible, isTrue, reason: 'going to the next box keeps it open');
    await t.dragFrom(t.getCenter(_in('weight_kg', find.byType(TextField))), const Offset(0, -80));
    await t.pumpAndSettle();
    expect(t.testTextInput.isVisible, isFalse);
    await _close(t);
  });

  testWidgets('impossible values are blocked and unusual ones need a check', (t) async {
    await _start(t, db);
    await _eligibility(t);
    await _consent(t);
    await _registration(t);
    await _demographics(t);

    await _type(t, 'height_cm', '170');
    await _type(t, 'temperature_f', '98.6');
    await _type(t, 'heart_rate', '80');

    await _type(t, 'weight_kg', '400');
    expect(find.text('Allowed: 2 to 300 kg'), findsOneWidget);
    expect(find.textContaining('Please correct: Weight'), findsOneWidget);
    expect(_nextEnabled(t), isFalse);
    expect((await VisitRepository(db).answers((await _onlyVisit(db)).id))['weight_kg'], isNull);

    await _type(t, 'weight_kg', '250');
    expect(_in('weight_kg', find.text('Unusual value. Please check it is correct.')), findsOneWidget);
    expect(_nextEnabled(t), isTrue);

    await _tap(t, 'Next');
    expect(find.text('⚠ Are you sure?'), findsOneWidget);
    await _tap(t, 'Go back and change');
    expect(find.text('Step 5 of 12'), findsOneWidget);

    await _tap(t, 'Next');
    await _tap(t, 'Yes, they are correct');
    expect(find.text('Step 6 of 12'), findsOneWidget);
    await _close(t);
  });

  testWidgets('contradicting answers are pointed out without blocking; never smoked fills in the 7-day question', (t) async {
    Finder check(String key) => find.byKey(ValueKey('check_$key')).hitTestable();
    await _start(t, db);
    await _choose(t, 'cohort', 'D · Healthy control');
    await _choose(t, 'recruitment_source', 'Community volunteer');
    await _tap(t, 'Next');
    await _consent(t, audio: 'No');
    await _registration(t);
    await _demographics(t);
    await _type(t, 'height_cm', '165');
    await _type(t, 'weight_kg', '58');
    await _type(t, 'temperature_f', '101');
    await _type(t, 'heart_rate', '80');
    await _tap(t, 'Next');

    await _choose(t, 'cough', 'No');
    await _choose(t, 'haemoptysis', 'Yes');
    expect(_in('haemoptysis', check('blood_without_cough')), findsOneWidget);
    await _choose(t, 'haemoptysis', 'No');
    expect(check('blood_without_cough'), findsNothing, reason: 'gone once corrected');
    await _choose(t, 'fever', 'No');
    expect(_in('fever', check('hot_without_fever')), findsOneWidget);
    for (final key in ['night_sweats', 'weight_loss', 'chest_pain', 'breathlessness', 'fatigue', 'appetite_loss']) {
      await _choose(t, key, 'No');
    }
    expect(_nextEnabled(t), isTrue, reason: 'a contradiction never blocks');
    await _tap(t, 'Next');

    Future<String?> last7Days() async =>
        (await VisitRepository(db).answers((await _onlyVisit(db)).id))['smoked_7d'];
    await _choose(t, 'smoking', 'Never smoked');
    expect(find.byKey(const ValueKey('smoked_7d')).hitTestable(), findsNothing);
    expect(await last7Days(), 'no');
    await _choose(t, 'smoking', 'Smokes now');
    expect(await last7Days(), isNull, reason: 'the automatic No must not stand in for a real answer');
    await _choose(t, 'smoked_7d', 'Yes');
    expect(await last7Days(), 'yes');
    await _choose(t, 'smoking', 'Never smoked');
    expect(await last7Days(), 'no');

    await _choose(t, 'alcohol', 'Never');
    await _choose(t, 'diabetes', 'No');
    await _choose(t, 'hiv_status', 'Negative');
    await _choose(t, 'prev_tb_treatment', 'No');
    await _choose(t, 'known_copd', 'No');
    await _choose(t, 'known_asthma', 'Yes');
    expect(_in('known_asthma', check('healthy_with_asthma')), findsOneWidget);
    await _choose(t, 'on_tb_treatment', 'No');
    await _tap(t, 'Next');
    await _choose(t, 'xray_available', 'No');
    await _tap(t, 'Next');
    await _tests(t, ['Sputum AFB smear']);

    expect(check('hot_without_fever'), findsOneWidget, reason: 'Review shows each contradiction once');
    expect(check('healthy_with_asthma'), findsOneWidget);
    expect(find.text('Smoked in the last 7 days?').hitTestable(), findsOneWidget, reason: 'Review shows the automatic No');
    await _tap(t, 'Finish visit');
    await t.tap(_inDialog('Finish visit'));
    await t.pumpAndSettle();
    expect((await _onlyVisit(db)).status, VisitStatus.completed);

    // Correcting a finished visit follows the same rule.
    await _tap(t, 'Back to home');
    await _tap(t, 'Records');
    await _tap(t, 'TEST-HUB-0001');
    await _amendStep(t, '7. Risk factors & history', 'A wrong answer was entered');
    expect(check('healthy_with_asthma'), findsOneWidget);
    await _choose(t, 'smoking', 'Smokes now');
    expect(_enabled(t, 'Save changes'), isFalse, reason: 'the 7-day question is really asked now');
    await _choose(t, 'smoked_7d', 'Yes');
    await _tap(t, 'Save changes');
    await t.tap(_inDialog('Save changes'));
    await t.pumpAndSettle();
    expect(await last7Days(), 'yes');
    await _close(t);
  });

  testWidgets('consent = No stops the visit, and ending it keeps the record', (t) async {
    await _start(t, db);
    await _eligibility(t);
    await _choose(t, 'consent_written', 'No');
    expect(find.textContaining('Written consent is needed to continue'), findsOneWidget);
    expect(find.byKey(const ValueKey('consent_serial')), findsNothing);
    expect(_nextEnabled(t), isFalse);

    await _tap(t, 'End visit');
    expect(find.text('End this visit?'), findsOneWidget);
    await t.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text('End visit')));
    await t.pumpAndSettle();

    expect(find.text('Start new participant'), findsOneWidget);
    final visit = await _onlyVisit(db);
    expect(visit.status, VisitStatus.ended);
    expect(visit.endReason, 'consent_written=no');
    expect(visit.studyId, isNull);
    expect(await VisitRepository(db).consent(visit.id), isNull);
    await _close(t);
  });

  testWidgets('a finished visit is found in Records, amended with a reason, and excluded', (t) async {
    await _finishVisit(t, db);
    await _tap(t, 'Records');
    expect(find.text('1 records'), findsOneWidget);
    expect(find.text('✓ Cough recording'), findsOneWidget);
    expect(find.text('Finished'), findsNWidgets(2));

    await _tap(t, 'TEST-HUB-0001');
    expect(find.text('No changes since the visit was finished.'), findsOneWidget);
    expect(find.text('Edit'), findsNothing);

    await _amendStep(t, '4. About the participant', 'A wrong answer was entered');
    expect(find.text('Reason: A wrong answer was entered'), findsOneWidget);
    expect(_enabled(t, 'Done'), isTrue);
    await _type(t, 'age_years', '54');
    await _tap(t, 'Save changes');
    expect(find.text('Save these changes?'), findsOneWidget);
    expect(_inDialog('Age: 45 years → 54 years'), findsOneWidget);
    await t.tap(_inDialog('Save changes'));
    await t.pumpAndSettle();

    expect(find.text('Changes saved.'), findsOneWidget);
    await _scrollTo(t, 'Change history');
    expect(find.text('Age: 45 years → 54 years'), findsOneWidget);
    expect(find.textContaining('DEV · A wrong answer was entered'), findsOneWidget);
    final visit = await _onlyVisit(db);
    expect((await VisitRepository(db).answers(visit.id))['age_years'], '54');
    expect(visit.status, VisitStatus.completed);

    await _amendStep(t, '3. Registration', 'Corrected from hospital records or by the doctor');
    await _typeTwice(t, 'hospital_reg_no', 'opd-124');
    await _tap(t, 'Save changes');
    await t.tap(_inDialog('Save changes'));
    await t.pumpAndSettle();
    await _scrollTo(t, 'Change history');
    expect(find.text('Hospital patient ID (given by the doctor): changed (protected, not shown)'), findsOneWidget);
    expect(await VisitRepository(db).identifiers('TEST-HUB-0001'), {'hospital_reg_no': 'OPD-124'});
    final log = await db.select(db.auditLog).get();
    expect(log, hasLength(2));
    expect(log.map((e) => '${e.oldValue}${e.newValue}${e.note}').join().toUpperCase(), isNot(contains('OPD-12')));

    await _scrollTo(t, 'Exclude from the dataset');
    await _tap(t, 'Exclude from the dataset');
    await _tap(t, 'The same person was entered twice');
    expect(find.text('Exclude TEST-HUB-0001?'), findsOneWidget);
    await t.tap(_inDialog('Exclude'));
    await t.pumpAndSettle();
    expect(find.text('Include in the dataset again'), findsOneWidget);
    await t.scrollUntilVisible(
      find.text('⊘ Excluded from the dataset: The same person was entered twice'),
      -300,
      scrollable: find.byType(Scrollable).first,
    );
    expect((await VisitRepository(db).participant('TEST-HUB-0001'))!.excluded, isTrue);

    await t.pageBack();
    await t.pumpAndSettle();
    expect(find.text('Excluded'), findsNWidgets(2));
    await t.tap(find.widgetWithText(ChoiceChip, 'In progress'));
    await t.pumpAndSettle();
    expect(find.text('No records match. Check the study ID or the filter.'), findsOneWidget);
    await t.tap(find.widgetWithText(ChoiceChip, 'Excluded'));
    await t.pumpAndSettle();
    expect(find.text('TEST-HUB-0001'), findsOneWidget);
    await t.enterText(find.byType(TextField), '2');
    await t.pumpAndSettle();
    expect(find.text('TEST-HUB-0001'), findsNothing);
    await t.enterText(find.byType(TextField), '0001');
    await t.pumpAndSettle();
    expect(find.text('TEST-HUB-0001'), findsOneWidget);
    await _close(t);
  });

  testWidgets('a new cough recording can be added to a finished visit, and every step is logged', (t) async {
    await _finishVisit(t, db);
    await _tap(t, 'Records');
    await _tap(t, 'TEST-HUB-0001');
    await _amendStep(t, '8. Cough recording', 'A new cough recording or X-ray is needed');
    expect(find.text('✓ Cough recording accepted'), findsOneWidget);

    await _tapAndWaitForFiles(t, find.text('Record again').first);
    await _tapAndWaitForFiles(t, find.text('Tap to start'));
    await _tapAndWaitForFiles(t, find.text('Keep this recording'));
    expect(find.text('✓ Cough recording accepted'), findsOneWidget);
    await _tap(t, 'Done');

    await _scrollTo(t, 'Change history');
    expect(find.text('New recording: TEST-HUB-0001_solicited_a2.wav'), findsOneWidget);
    expect(find.text('TEST-HUB-0001_solicited_a1.wav: In use → Set aside'), findsOneWidget);
    expect(find.text('TEST-HUB-0001_solicited_a2.wav: Waiting for your decision → In use'), findsOneWidget);

    final attempts = await db.select(db.audioAttempts).get();
    final a1 = attempts.singleWhere((a) => a.fileName == 'TEST-HUB-0001_solicited_a1.wav');
    final a2 = attempts.singleWhere((a) => a.fileName == 'TEST-HUB-0001_solicited_a2.wav');
    expect(a1.status, AttemptStatus.rejected);
    expect(a1.statusReason, RejectReasons.replaced);
    expect(a2.status, AttemptStatus.accepted);
    final log = await db.select(db.auditLog).get();
    printOnFailure('${log.map((e) => (e.action, e.target, e.oldValue, e.newValue)).toList()}');
    expect(
      log.where((e) => e.action == 'recording_added').map((e) => e.target),
      ['TEST-HUB-0001_ambient_a2.wav', 'TEST-HUB-0001_solicited_a2.wav'],
      reason: 'a fresh quiet-room sample is recorded before the new cough',
    );
    expect(log, hasLength(5));
    expect(log.every((e) => e.reason == 'recording_needed'), isTrue);
    expect((await _onlyVisit(db)).status, VisitStatus.completed);
    await _close(t);
  });

  testWidgets('end to end: hospital ID twice, tests, a blocked repeat, lab reports through the read-back, export', (t) async {
    // 1. Register with the hospital ID typed twice, choose the tests, finish.
    await _start(t, db);
    await _eligibility(t);
    await _consent(t, audio: 'No');
    await _typeTwice(t, 'hospital_reg_no', 'opd/77-a', again: 'opd/77-b');
    expect(find.textContaining('The two entries are not the same'), findsOneWidget);
    expect(_nextEnabled(t), isFalse);
    await _registration(t, id: 'opd/77-a');
    await _demographics(t);
    await _vitals(t);
    await _symptoms(t);
    await _riskFactors(t);
    await _choose(t, 'xray_available', 'Taken, but not received yet');
    await _tap(t, 'Next');
    await _tests(t, ['Sputum CBNAAT (GeneXpert)', 'Sputum AFB smear', 'Sputum culture', 'Chest X-ray']);
    await _tap(t, 'Finish visit');
    await t.tap(_inDialog('Finish visit'));
    await t.pumpAndSettle();
    expect(find.text('Hospital ID: OPD/77-A'), findsOneWidget);
    await _tap(t, 'Back to home');
    expect(_in('reports_waiting_tile', find.text('1')), findsOneWidget);

    // 2. The same hospital ID again is blocked; the second visit is ended and kept.
    await _newVisit(t);
    await _eligibility(t);
    await _consent(t, audio: 'No');
    await _typeTwice(t, 'hospital_reg_no', 'OPD/77-A');
    await _tap(t, 'Next');
    expect(find.text('This patient is already in the study as TEST-HUB-0001. Open that record?'), findsOneWidget);
    await _tap(t, 'Check the number');
    expect(find.text('Step 3 of 12'), findsOneWidget);
    await _tap(t, 'Next');
    await _tap(t, 'Open TEST-HUB-0001');
    await _waitFor(t, find.text('TEST-HUB-0001'));
    final second = (await db.select(db.visits).get()).singleWhere((v) => v.studyId == null);
    expect(second.status, VisitStatus.ended);
    expect(second.endReason, 'already_registered=TEST-HUB-0001');
    expect(await db.select(db.participants).get(), hasLength(1));
    await t.pageBack();
    await t.pumpAndSettle();

    // 3. Find the patient on the lab list by the whole hospital ID, and confirm.
    await _tap(t, 'Add lab results');
    await t.enterText(find.byKey(const ValueKey('labs_search')), 'opd/77');
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('hospital_match_TEST-HUB-0001')), findsNothing, reason: 'only the whole ID matches');
    await t.enterText(find.byKey(const ValueKey('labs_search')), ' opd/77-a');
    await _waitFor(t, find.byKey(const ValueKey('hospital_match_TEST-HUB-0001')));
    await t.tap(find.byKey(const ValueKey('hospital_match_TEST-HUB-0001')));
    await t.pumpAndSettle();
    expect(find.text('Hospital ID OPD/77-A = Study ID TEST-HUB-0001. Is this the right patient?'), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('hospital_match_yes')));
    await t.pumpAndSettle();
    for (final code in ['cbnaat', 'afb_smear', 'culture', 'chest_xray']) {
      expect(_in('card_$code', find.text('Waiting for report')), findsOneWidget, reason: code);
    }

    Future<void> enter(String code) async {
      await t.ensureVisible(find.byKey(ValueKey('enter_$code')));
      await t.tap(find.byKey(ValueKey('enter_$code')));
      await t.pumpAndSettle();
    }

    Future<void> checkAndSave() async {
      await t.tap(find.byKey(const ValueKey('lab_check_save')));
      await t.pumpAndSettle();
      expect(find.text('Is this the same as the written report?'), findsOneWidget);
      await t.tap(find.byKey(const ValueKey('readback_save')));
      await t.pumpAndSettle();
      expect(find.text('Saved.'), findsOneWidget);
    }

    // 4. CBNAAT Positive with rifampicin: "Go back" first saves nothing.
    await enter('cbnaat');
    expect(_in('lab_sample_type', find.text('Sputum')), findsOneWidget);
    await _choose(t, 'lab_result', 'Positive (MTB detected)');
    await _choose(t, 'lab_rif_resistance', 'Not detected');
    await t.tap(find.byKey(const ValueKey('lab_check_save')));
    await t.pumpAndSettle();
    expect(find.text('Hospital ID: OPD/77-A'), findsOneWidget, reason: 'the read-back shows who this is');
    await t.tap(find.byKey(const ValueKey('readback_back')));
    await t.pumpAndSettle();
    expect(await db.select(db.labResults).get(), isEmpty);
    expect(find.byKey(const ValueKey('lab_check_save')), findsOneWidget);
    await checkAndSave();
    expect(await db.select(db.labResults).get(), hasLength(1));

    // 5. Smear Positive with a grade; culture Positive – NTM; the X-ray reading.
    await enter('afb_smear');
    await _choose(t, 'lab_result', 'Positive');
    await _choose(t, 'lab_smear_grade', '2+');
    await checkAndSave();
    await enter('culture');
    await _choose(t, 'lab_culture_result', 'Positive');
    expect(_in('lab_culture_result', find.text('Type written on the report')), findsOneWidget);
    await _choose(t, 'lab_culture_result', 'Positive – NTM');
    await checkAndSave();
    await enter('chest_xray');
    await _choose(t, 'xray_read', 'Abnormal – suggests TB');
    await checkAndSave();
    for (final code in ['cbnaat', 'afb_smear', 'culture', 'chest_xray']) {
      expect(_in('card_$code', find.text('Entered')), findsOneWidget, reason: code);
    }

    // 6. A test that wasn't planned is added, and marked Not done.
    await t.ensureVisible(find.byKey(const ValueKey('lab_add_unplanned')));
    await t.tap(find.byKey(const ValueKey('lab_add_unplanned')));
    await t.pumpAndSettle();
    await t.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text('TrueNat')));
    await t.pumpAndSettle();
    expect(_in('card_truenat', find.text('Waiting for report')), findsOneWidget);
    await enter('truenat');
    await t.tap(find.byKey(const ValueKey('lab_not_done')));
    await t.pumpAndSettle();
    await checkAndSave();
    expect(_in('card_truenat', find.text('Not done')), findsWidgets);

    // 7. Final diagnosis "Not TB" with a Positive test: a warning, and it still saves.
    await t.ensureVisible(find.byKey(const ValueKey('lab_enter_final')));
    await t.tap(find.byKey(const ValueKey('lab_enter_final')));
    await t.pumpAndSettle();
    await _choose(t, 'final_classification', 'Not TB');
    await _choose(t, 'final_not_tb_condition', 'NTM infection');
    await t.tap(find.byKey(const ValueKey('lab_check_save')));
    await t.pumpAndSettle();
    expect(find.text('A test is Positive, but the final diagnosis is Not TB.'), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('readback_save')));
    await t.pumpAndSettle();
    expect(find.text('A test is Positive, but the final diagnosis is Not TB.'), findsOneWidget);

    final results = {
      for (final r in await db.select(db.labResults).get())
        (jsonDecode(r.answers) as Map)['lab_test_type']: jsonDecode(r.answers) as Map<String, Object?>,
    };
    expect(results.keys, unorderedEquals(['cbnaat', 'afb_smear', 'culture', 'truenat']));
    expect(results['cbnaat'], containsPair('lab_rif_resistance', 'not_detected'));
    expect(results['cbnaat'], containsPair('lab_sample_type', 'sputum'));
    expect(results['afb_smear'], containsPair('lab_smear_grade', '2plus'));
    expect(results['culture'], containsPair('lab_culture_result', 'positive_ntm'));
    expect(results['truenat'], containsPair('lab_result', 'not_done'));
    final classification = jsonDecode((await db.select(db.finalClassifications).getSingle()).answers) as Map;
    expect(classification, containsPair('xray_read', 'abnormal_tb'));
    expect(classification, containsPair('final_classification', 'not_tb'));
    final log = await db.select(db.auditLog).get();
    expect(log.where((e) => e.action == 'lab_test_added_later').map((e) => e.target), ['truenat']);
    final logged = log.map((e) => '${e.target}${e.oldValue}${e.newValue}${e.note}').join().toUpperCase();
    expect(logged, isNot(contains('OPD/77')), reason: 'the hospital ID is never written to the log');

    // 8. The export passes every check, with both forms, and has no hospital ID.
    await t.pageBack();
    await t.pumpAndSettle();
    await t.pageBack();
    await t.pumpAndSettle();
    await _tap(t, 'Export dataset');
    await t.tap(find.text('Create export file'));
    await _waitFor(t, find.text('Export file ready'));
    final export = await db.select(db.exports).getSingle();
    final zip = File(p.join(_media.path, 'exports', export.fileName));
    final archive = (await t.runAsync(() async => ZipDecoder().decodeBytes(await zip.readAsBytes())))!;
    expect(checkExport(archive, visitForm: _form, labForm: _labForm).errors, isEmpty);
    for (final f in archive.files.where((f) => f.isFile)) {
      final content = latin1.decode(f.readBytes()!, allowInvalid: true).toUpperCase();
      expect(content.contains('OPD/77'), isFalse, reason: '${f.name} contains the hospital ID');
    }
    final manifest = utf8.decode(archive.files.firstWhere((f) => f.name.endsWith('/manifest.csv')).readBytes()!);
    expect(manifest, contains('cbnaat;afb_smear;culture;chest_xray'));
    await _close(t);
  });

  testWidgets('the Dataset screen shows the finished visit as a summary and as a table', (t) async {
    await _finishVisit(t, db);
    await t.tap(find.byKey(const ValueKey('home_dataset')));
    await _waitFor(t, find.text('Participants'));
    expect(find.text('Test data (1)'), findsOneWidget);
    expect(find.text('With a cough recording'), findsOneWidget);
    expect(find.text('of 1 · 100%'), findsOneWidget);
    expect(find.text('OPD-123'), findsNothing);

    await _tap(t, 'Table');
    expect(find.text('TEST-HUB-0001'), findsOneWidget);
    expect(find.text('A · Confirmed TB'), findsOneWidget);
    final chips = find.descendant(of: find.byKey(const ValueKey('dataset_groups')), matching: find.byType(Scrollable));
    await t.scrollUntilVisible(find.byKey(const ValueKey('group_symptoms')), 200, scrollable: chips);
    await t.ensureVisible(find.byKey(const ValueKey('group_symptoms')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('group_symptoms')));
    await t.pumpAndSettle();
    expect(find.text("Don't know"), findsOneWidget);
    expect(find.text('OPD-123'), findsNothing);

    await t.tap(find.text('TEST-HUB-0001'));
    await t.pumpAndSettle();
    expect(find.text('Amend'), findsWidgets);
    await _close(t);
  });

  testWidgets('the export screen makes a test export file and saves a copy to Downloads', (t) async {
    await _finishVisit(t, db);
    await _tap(t, 'Export dataset');
    expect(find.text('Study data (0)'), findsOneWidget);
    expect(find.text('Test data (1)'), findsOneWidget);
    expect(find.text('1 participant with a finished visit will be exported.'), findsOneWidget);

    await t.tap(find.text('Create export file'));
    await _waitFor(t, find.text('Export file ready'));
    expect(find.text('Export file ready'), findsOneWidget);
    expect(find.textContaining('TEST_export_HUB_'), findsWidgets);

    await t.tap(find.text('Save to Downloads (for USB)').first);
    await _waitFor(t, find.textContaining('Saved: Download/AI4TB/TEST_export_HUB_'));
    expect(_downloads.saved, hasLength(1));

    final export = await db.select(db.exports).getSingle();
    expect(export.isTest, isTrue);
    final zip = File(p.join(_media.path, 'exports', export.fileName));
    final archive = await t.runAsync(() async => ZipDecoder().decodeBytes(await zip.readAsBytes()));
    expect(checkExport(archive!, visitForm: _form, labForm: _labForm).errors, isEmpty);
    expect(archive.files.where((f) => f.name.endsWith('_solicited_a1.wav')), hasLength(1));
    expect((await VisitRepository(db).participant('TEST-HUB-0001'))!.exportedAt, isNotNull);
    await _close(t);
  });

  testWidgets('the upload screen connects the project account, uploads the finished visit once, and logs it', (t) async {
    await _finishVisit(t, db);
    await _scrollTo(t, 'Upload to Google Drive');
    await t.tap(find.text('Upload to Google Drive'));
    await _waitQuiet(t, find.textContaining('new or changed participant'));
    expect(find.text('Not connected yet'), findsOneWidget);
    final uploadNow = find.byKey(const ValueKey('upload_now'));
    await t.scrollUntilVisible(uploadNow, 200, scrollable: find.byType(Scrollable).first);
    expect(t.widget<FilledButton>(uploadNow).onPressed, isNull);
    await t.scrollUntilVisible(find.byKey(const ValueKey('upload_connect')), -200, scrollable: find.byType(Scrollable).first);

    await t.tap(find.byKey(const ValueKey('upload_connect')));
    await _waitQuiet(t, find.text('ai4tb.project@gmail.com'));
    expect(find.text('Test data (1)'), findsOneWidget);
    expect(find.textContaining('From 1 new or changed participant'), findsOneWidget);
    expect(find.text('Nothing uploaded from this phone yet.'), findsOneWidget);

    await t.scrollUntilVisible(uploadNow, 200, scrollable: find.byType(Scrollable).first);
    await t.tap(uploadNow);
    await t.pump();
    await _waitQuiet(t, find.text('Upload finished'));
    expect(find.text('Every file sent was checked against Google\'s copy.'), findsOneWidget);
    await _waitQuiet(t, find.text('Everything is uploaded.'));
    expect(find.textContaining('Last upload: '), findsOneWidget);

    final folder = await SettingsStore(db).get(SettingKeys.cloudFolder);
    final onCloud = _cloud.under('AI4TB/TEST/TEST_$folder');
    expect(onCloud.keys, contains('manifest.csv'));
    expect(onCloud.keys.where((k) => k.endsWith('_solicited_a1.wav')), hasLength(1));
    expect(onCloud.values.any((b) => utf8.decode(b, allowMalformed: true).contains('OPD-123')), isFalse);
    final logged = await (db.select(db.auditLog)..where((a) => a.action.isIn(['cloud_connected', 'upload_done']))).get();
    expect(logged.map((a) => a.action), ['cloud_connected', 'upload_done']);
    expect((await db.select(db.audioAttempts).get()).every((a) => File(p.join(_media.path, 'recordings', a.fileName)).existsSync()), isTrue);

    _cloud.puts.clear();
    await t.scrollUntilVisible(uploadNow, 200, scrollable: find.byType(Scrollable).first);
    await t.tap(uploadNow);
    await t.pump();
    await _waitQuiet(t, find.textContaining('already there'));
    expect(_cloud.puts.where((path) => path.endsWith('.wav')), isEmpty);
    expect(find.text('0 new files, 0 updated, ${onCloud.length - 3} already there.'), findsOneWidget);
    await _close(t);
  });
}
