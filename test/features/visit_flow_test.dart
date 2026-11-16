import 'dart:io';

import 'package:ai4tb_collect/app.dart';
import 'package:ai4tb_collect/core/context/app_context.dart';
import 'package:ai4tb_collect/core/db/app_database.dart';
import 'package:ai4tb_collect/core/db/db_providers.dart';
import 'package:ai4tb_collect/core/db/settings_store.dart';
import 'package:ai4tb_collect/core/db/visit_repository.dart';
import 'package:ai4tb_collect/core/forms/form_definition.dart';
import 'package:ai4tb_collect/core/forms/form_providers.dart';
import 'package:ai4tb_collect/core/i18n/locale_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_db.dart';

final _form = FormDefinition.parse(File(visitFormAsset).readAsStringSync());

Widget _app(AppDatabase db, {String language = 'en'}) => ProviderScope(
  key: UniqueKey(),
  retry: (retryCount, error) => null,
  overrides: [
    appDatabaseProvider.overrideWithValue(db),
    initialLanguageProvider.overrideWithValue(language),
    appContextProvider.overrideWith((ref) async => testAppContext),
    visitFormProvider.overrideWith((ref) async => _form),
  ],
  child: const Ai4tbApp(),
);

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

bool _nextEnabled(WidgetTester t) {
  final button = t.widget<ButtonStyleButton>(
    find.ancestor(of: find.text('Next'), matching: find.byWidgetPredicate((w) => w is FilledButton)),
  );
  return button.onPressed != null;
}

Future<void> _start(WidgetTester t, AppDatabase db) async {
  t.view.physicalSize = const Size(1000, 5000);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(_app(db));
  await t.pumpAndSettle();
  await _tap(t, 'Start new participant');
}

Future<void> _eligibility(WidgetTester t) async {
  await _choose(t, 'cohort', 'A · Confirmed TB');
  await _choose(t, 'recruitment_source', 'Outpatient department (OPD)');
  await _tap(t, 'Next');
}

Future<void> _consent(WidgetTester t) async {
  await _choose(t, 'consent_written', 'Yes');
  await _type(t, 'consent_serial', 'CF-001');
  await _choose(t, 'consent_given_by', 'The participant');
  await _choose(t, 'consent_audio_storage', 'Yes');
  await _choose(t, 'consent_future_research', 'Yes');
  await _tap(t, 'Next');
}

Future<void> _registration(WidgetTester t) async {
  await _type(t, 'hospital_reg_no', 'OPD-123');
  await _type(t, 'contact_phone', '9876543210');
  await _tap(t, 'Next');
}

Future<void> _demographics(WidgetTester t) async {
  await _type(t, 'age_years', '45');
  await _choose(t, 'sex', 'Male');
  await _choose(t, 'occupation', 'Farming / agricultural work');
  await _choose(t, 'residence', 'Rural (village)');
  await _choose(t, 'education', 'Primary (up to 5th)');
  await _choose(t, 'ses_category', 'Middle');
  await _tap(t, 'Next');
}

/// Closes the app and lets the database finish closing its live queries.
Future<void> _close(WidgetTester t) async {
  await t.pumpWidget(const SizedBox());
  await t.pump(Duration.zero);
}

Future<VisitRow> _onlyVisit(AppDatabase db) async => (await db.select(db.visits).get()).single;

void main() {
  late AppDatabase db;

  setUp(() => db = memoryDatabase());

  tearDown(() => db.close());

  testWidgets('a full participant can be entered through steps 1 to 7', (t) async {
    await _start(t, db);
    expect(find.text('Step 1 of 7'), findsOneWidget);
    expect(find.text('TEST DATA · this phone is not registered yet'), findsOneWidget);
    expect(_nextEnabled(t), isFalse);
    expect(find.textContaining('Still to answer: Study group'), findsOneWidget);

    await _eligibility(t);
    expect(find.text('Step 2 of 7'), findsOneWidget);
    await _consent(t);

    expect(find.text('Step 3 of 7'), findsOneWidget);
    expect(find.text('TEST-HUB-0001'), findsNWidgets(2));
    await _registration(t);
    await _demographics(t);

    await _type(t, 'height_cm', '165');
    await _type(t, 'weight_kg', '58');
    expect(_in('bmi', find.text('21.3 kg/m²')), findsOneWidget);
    await _type(t, 'temperature_f', '98.6');
    await _type(t, 'heart_rate', '80');
    await _type(t, 'respiratory_rate', '18');
    await _tap(t, 'Next');

    expect(find.text('Step 6 of 7'), findsOneWidget);
    expect(find.byKey(const ValueKey('cough_days')), findsNothing);
    await _choose(t, 'cough', 'Yes');
    await _type(t, 'cough_days', '21');
    await _choose(t, 'cough_productive', 'Yes');
    for (final key in ['haemoptysis', 'night_sweats', 'chest_pain', 'breathlessness', 'appetite_loss']) {
      await _choose(t, key, 'No');
    }
    await _choose(t, 'fever', "Don't know");
    expect(find.byKey(const ValueKey('fever_days')), findsNothing);
    await _choose(t, 'weight_loss', 'Yes');
    await _choose(t, 'fatigue', 'Yes');
    await _tap(t, 'Next');

    await _choose(t, 'smoking', 'Never smoked');
    expect(find.byKey(const ValueKey('smoking_type')), findsNothing);
    await _choose(t, 'alcohol', 'Never');
    await _choose(t, 'diabetes', 'No');
    await _choose(t, 'hiv_status', 'Negative');
    await _choose(t, 'prev_tb_treatment', 'No');
    await _choose(t, 'tb_contact', 'No');
    await _choose(t, 'known_copd', 'No');
    await _choose(t, 'known_asthma', 'No');
    await _choose(t, 'on_tb_treatment', 'No');
    await _tap(t, 'Next');

    expect(find.text('Steps 1 to 7 are complete'), findsOneWidget);

    final visit = await _onlyVisit(db);
    expect(visit.currentStep, 7);
    expect(visit.studyId, 'TEST-HUB-0001');
    final repo = VisitRepository(db);
    final answers = await repo.answers(visit.id);
    expect(answers['cohort'], 'A');
    expect(answers['fever'], 'dont_know');
    expect(answers['haemoptysis'], 'no');
    expect(answers['spo2'], 'not_answered');
    expect(answers['other_symptoms'], 'not_answered');
    expect(answers['bmi'], '21.3');
    expect(answers['temperature_f'], '98.6');
    expect(answers.containsKey('fever_days'), isFalse);
    for (final key in ['hospital_reg_no', 'nikshay_id', 'contact_phone']) {
      expect(answers.containsKey(key), isFalse, reason: '$key must never be in answers');
    }
    expect(await repo.identifiers('TEST-HUB-0001'), {'hospital_reg_no': 'OPD-123', 'contact_phone': '9876543210'});
    expect(await repo.consent(visit.id), isNotNull);
    expect((await repo.participant('TEST-HUB-0001'))!.cohort, 'A');
    expect((await db.select(db.answers).get()).every((a) => a.formVersion == _form.version), isTrue);
    await _close(t);
  });

  testWidgets('a visit closed mid-way resumes at the same step with its answers', (t) async {
    await _start(t, db);
    await _eligibility(t);
    await _consent(t);
    await _type(t, 'hospital_reg_no', 'OPD-9');

    // Close the app without pressing anything, then open it again.
    await _close(t);
    await t.pumpWidget(_app(db));
    await t.pumpAndSettle();

    expect(find.text('1'), findsWidgets);
    await _tap(t, 'Continue unfinished visit');
    expect(find.text('TEST-HUB-0001'), findsOneWidget);
    expect(find.text('Step 3 of 7: Registration'), findsOneWidget);
    await _tap(t, 'TEST-HUB-0001');

    expect(find.text('Step 3 of 7'), findsOneWidget);
    expect(_in('hospital_reg_no', find.text('OPD-9')), findsOneWidget);

    await _tap(t, 'Back');
    expect(find.text('Step 2 of 7'), findsOneWidget);
    expect(_in('consent_serial', find.text('CF-001')), findsOneWidget);
    expect(_nextEnabled(t), isTrue);
    await _close(t);
  });

  testWidgets('Save & exit keeps the visit in the unfinished list', (t) async {
    await _start(t, db);
    await _choose(t, 'cohort', 'D · Healthy control');
    await _tap(t, 'Save & exit');
    expect(find.text('Start new participant'), findsOneWidget);
    await _tap(t, 'Continue unfinished visit');
    expect(find.text('No study ID yet'), findsOneWidget);
    expect(await VisitRepository(db).answers((await _onlyVisit(db)).id), {'cohort': 'D'});
    await _close(t);
  });

  testWidgets('the language switch works on every screen and is remembered', (t) async {
    await _start(t, db);
    await _tap(t, 'தமிழ்');
    expect(find.text('படி 1 / 7'), findsOneWidget);
    expect(find.text('ஆய்வுக் குழு'), findsOneWidget);
    expect(find.text('சேமித்து வெளியேறு'), findsOneWidget);
    expect(find.text('அடுத்து'), findsOneWidget);

    await _tap(t, 'சேமித்து வெளியேறு');
    expect(find.text('புதிய பங்கேற்பாளரைத் தொடங்கு'), findsOneWidget);
    await _tap(t, 'முடிக்கப்படாத வருகையைத் தொடர்');
    expect(find.text('முடிக்கப்படாத வருகைகள்'), findsOneWidget);
    await _tap(t, 'EN');
    expect(find.text('Unfinished visits'), findsOneWidget);
    await _tap(t, 'தமிழ்');

    expect(await loadSavedLanguage(SettingsStore(db)), 'ta');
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
    await _type(t, 'respiratory_rate', '18');

    await _type(t, 'weight_kg', '400');
    expect(find.text('✕ Allowed: 2 to 300 kg'), findsOneWidget);
    expect(find.textContaining('Please correct: Weight'), findsOneWidget);
    expect(_nextEnabled(t), isFalse);
    expect((await VisitRepository(db).answers((await _onlyVisit(db)).id))['weight_kg'], isNull);

    await _type(t, 'weight_kg', '250');
    expect(_in('weight_kg', find.text('⚠ Unusual value. Please check it is correct.')), findsOneWidget);
    expect(_nextEnabled(t), isTrue);

    await _tap(t, 'Next');
    expect(find.text('⚠ Are you sure?'), findsOneWidget);
    await _tap(t, 'Go back and change');
    expect(find.text('Step 5 of 7'), findsOneWidget);

    await _tap(t, 'Next');
    await _tap(t, 'Yes, they are correct');
    expect(find.text('Step 6 of 7'), findsOneWidget);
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
}
