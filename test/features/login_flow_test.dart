import 'dart:io';

import 'package:ai4tb_collect/app.dart';
import 'package:ai4tb_collect/core/auth/auth_controller.dart';
import 'package:ai4tb_collect/core/auth/auto_lock.dart';
import 'package:ai4tb_collect/core/auth/roles.dart';
import 'package:ai4tb_collect/core/context/app_context.dart';
import 'package:ai4tb_collect/core/db/app_database.dart';
import 'package:ai4tb_collect/core/db/audit_repository.dart';
import 'package:ai4tb_collect/core/db/db_providers.dart';
import 'package:ai4tb_collect/core/db/settings_store.dart';
import 'package:ai4tb_collect/core/db/worker_repository.dart';
import 'package:ai4tb_collect/core/forms/form_definition.dart';
import 'package:ai4tb_collect/core/forms/form_providers.dart';
import 'package:ai4tb_collect/core/i18n/locale_controller.dart';
import 'package:ai4tb_collect/core/storage/media_dirs.dart';
import 'package:drift/drift.dart' show OrderingTerm;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/motion_off.dart';
import '../helpers/test_db.dart';

final _visitForm = FormDefinition.parse(File(visitFormAsset).readAsStringSync());
final _labForm = FormDefinition.parse(File(labFormAsset).readAsStringSync());
late Directory _media;

Widget _app(AppDatabase db, {AuthState? signedIn}) => ProviderScope(
  key: UniqueKey(),
  retry: (retryCount, error) => null,
  overrides: [
    appDatabaseProvider.overrideWithValue(db),
    initialLanguageProvider.overrideWithValue('en'),
    deviceFactsProvider.overrideWith(
      (ref) async => const DeviceFacts(deviceModel: 'Test Phone', androidVersion: '16 (API 36)', appVersion: '1.0.0+1'),
    ),
    pinHasherProvider.overrideWithValue(fastHasher),
    visitFormProvider.overrideWith((ref) async => _visitForm),
    labFormProvider.overrideWith((ref) async => _labForm),
    mediaDirsProvider.overrideWith((ref) async => MediaDirs.under(_media.path)),
    if (signedIn != null) authProvider.overrideWith(() => AuthController(signedIn)),
  ],
  child: const Ai4tbApp(),
);

/// Waits for work outside the test's fake clock (PIN hashing runs in a background isolate).
Future<void> _waitFor(WidgetTester t, Finder finder) async {
  for (var i = 0; i < 200 && finder.evaluate().isEmpty; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 25)));
    await t.pump(const Duration(milliseconds: 100));
  }
  await t.pumpAndSettle();
  expect(finder, findsWidgets);
}

Future<void> _start(WidgetTester t, AppDatabase db, {AuthState? signedIn}) async {
  t.view.physicalSize = const Size(1000, 4000);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  turnOffAnimations(t);
  addTearDown(() => _close(t));
  await t.pumpWidget(_app(db, signedIn: signedIn));
  await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
  await t.pumpAndSettle();
}

Future<void> _close(WidgetTester t) async {
  await t.pumpWidget(const SizedBox());
  await t.pump(Duration.zero);
}

Future<void> _tap(WidgetTester t, String text) async {
  await t.tap(find.text(text));
  await t.pumpAndSettle();
}

Future<void> _pin(WidgetTester t, String digits) async {
  for (final d in digits.split('')) {
    await t.tap(find.byKey(ValueKey('pin_key_$d')));
    await t.pump();
  }
  await t.pumpAndSettle();
}

/// A phone that has been set up, with the admin (W-01, PIN 123456) and Kavitha (W-02, PIN 4321).
/// Hashing runs in a background isolate, which needs real time ([WidgetTester.runAsync]).
Future<(WorkerRow, WorkerRow)> _setUpPhone(WidgetTester t, AppDatabase db) async {
  final repo = WorkerRepository(db, hasher: fastHasher);
  late WorkerRow admin;
  late WorkerRow worker;
  await t.runAsync(() async {
    admin = await repo.completeSetup(
      const SetupAnswers(
        language: 'en',
        siteCode: 'HUB',
        deviceId: 'HUB-01',
        firstSerial: 1,
        lastSerial: 999,
        adminName: 'Thiyagu',
        adminPin: '123456',
        recoveryCode: 'ABCD-EFGH-JKMN',
      ),
      deviceIdBefore: 'old',
      appVersion: '1.0.0+1',
    );
    worker = await repo.addWorker(name: 'Kavitha S', role: WorkerRoles.worker, pin: '4321', by: adminStamp.as(admin.id, isAdmin: true));
  });
  return (admin, worker);
}

/// Another app comes to the front, the way Android reports it, step by step.
void _goAway(WidgetTester t) {
  for (final s in [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused]) {
    t.binding.handleAppLifecycleStateChanged(s);
  }
}

void _comeBack(WidgetTester t) {
  for (final s in [AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]) {
    t.binding.handleAppLifecycleStateChanged(s);
  }
}

Future<List<String>> _actions(AppDatabase db) async =>
    (await (db.select(db.auditLog)..orderBy([(t) => OrderingTerm.asc(t.at)])).get()).map((e) => e.action).toList();

void main() {
  late AppDatabase db;

  setUp(() {
    db = memoryDatabase();
    _media = Directory.systemTemp.createTempSync('ai4tb_login');
  });
  tearDown(() async {
    await db.close();
    _media.deleteSync(recursive: true);
  });

  testWidgets('a fresh install goes through setup and opens Home as the admin, in test mode', (t) async {
    await _start(t, db);
    expect(find.text('Welcome to AI4TB Collect'), findsOneWidget);
    await _tap(t, 'Start');

    await _tap(t, 'English');
    await _tap(t, 'Next');
    await _tap(t, 'Ooty · GMCH');
    await _tap(t, 'Next');

    expect(find.text('Which tests are done at this hospital?'), findsOneWidget);
    await _tap(t, 'TrueNat');
    await _tap(t, 'Next');

    await t.enterText(find.byKey(const ValueKey('setup_name')), 'Thiyagu');
    await _pin(t, '123456');
    await _pin(t, '654321');
    expect(find.text('The two PINs were different. Please start again.'), findsOneWidget);
    await _pin(t, '123456');
    await _pin(t, '123456');
    expect(find.text('PIN set'), findsOneWidget);
    await _tap(t, 'Next');

    expect(find.text('The first study ID will be OTY-0001.'), findsOneWidget);
    await _tap(t, 'Next');

    final code = t.widget<SelectableText>(find.byKey(const ValueKey('recovery_code'))).data!;
    expect(code, matches(RegExp(r'^[A-Z2-9]{4}-[A-Z2-9]{4}-[A-Z2-9]{4}$')));
    final next = find.ancestor(of: find.text('Next'), matching: find.byType(FilledButton));
    expect(t.widget<FilledButton>(next).onPressed, isNull, reason: 'the code must be written down first');
    await _tap(t, 'I have written it down');
    await _tap(t, 'Next');

    expect(find.text('Test mode is ON'), findsOneWidget);
    await t.tap(find.text('Finish setup'));
    await _waitFor(t, find.text('Start new participant'));

    expect(find.text('Admin only'), findsOneWidget);
    expect(find.text('TEST MODE · entries are practice data'), findsOneWidget);
    final admin = (await db.select(db.workers).get()).single;
    expect((admin.id, admin.displayName, admin.role), ('W-01', 'Thiyagu', WorkerRoles.admin));
    expect(await SettingsStore(db).get(SettingKeys.siteCode), 'OTY');
    expect(await SettingsStore(db).get(SettingKeys.siteTests('OTY')), 'cbnaat;afb_smear;culture;chest_xray');
    expect(await _actions(db), [AuditActions.deviceRegistered, AuditActions.workerAdded, AuditActions.testModeOn]);
  });

  testWidgets('a worker sees no admin actions; the admin can take over; wrong PINs lock out', (t) async {
    await _setUpPhone(t, db);
    await _start(t, db);
    expect(find.text('Who is collecting today?'), findsOneWidget);

    await _tap(t, 'Kavitha S');
    expect(find.text('Enter your 4-digit PIN'), findsOneWidget);
    await _pin(t, '4321');
    await _waitFor(t, find.text('Start new participant'));
    expect(find.text('Admin only'), findsNothing);
    expect(find.text('Export dataset'), findsNothing);
    expect(find.text('Settings'), findsNothing);

    await t.tap(find.byKey(const ValueKey('lock_switch')));
    await t.pumpAndSettle();
    expect(find.text('PIN for Kavitha S'), findsOneWidget, reason: 'the last person is preselected');
    await _tap(t, 'Thiyagu');
    expect(find.text('Use recovery code'), findsOneWidget);
    await _pin(t, '123456');
    await _waitFor(t, find.text('Admin only'));
    expect(await _actions(db), contains(AuditActions.switchedPerson));

    await t.tap(find.byKey(const ValueKey('lock_switch')));
    await t.pumpAndSettle();
    await _tap(t, 'Kavitha S');
    await _pin(t, '0000');
    await _waitFor(t, find.text('Wrong PIN · 4 tries left'));
    for (var i = 0; i < 4; i++) {
      await _pin(t, '0000');
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await t.pumpAndSettle();
    }
    await _waitFor(t, find.textContaining('Too many wrong PINs'));
    expect(await _actions(db), contains(AuditActions.lockedOut));
    expect((await (db.select(db.workers)..where((w) => w.id.equals('W-02'))).getSingle()).lockedUntil, isNotNull);
  });

  testWidgets('the admin adds a person and turns test mode off in Settings; both show in the activity log', (t) async {
    final (admin, _) = await _setUpPhone(t, db);
    await _start(t, db, signedIn: SignedIn(admin));
    expect(find.text('TEST MODE · entries are practice data'), findsOneWidget);

    await _tap(t, 'Settings');
    await _waitFor(t, find.text('Kavitha S'));
    await _tap(t, 'Add a person');
    await t.enterText(find.byKey(const ValueKey('person_name')), 'Ravi K');
    await t.pumpAndSettle();
    await _pin(t, '1111');
    await _pin(t, '1111');
    await _waitFor(t, find.textContaining('W-03 · Worker'));
    expect(find.text('Ravi K'), findsOneWidget);

    await t.tap(find.byKey(const ValueKey('test_mode_switch')));
    await t.pumpAndSettle();
    expect(find.text('Turn test mode off?'), findsOneWidget);
    await t.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text('Turn off')));
    await _waitFor(t, find.text('Test mode is off: entries are real participant data'));
    expect(find.text('TEST MODE · entries are practice data'), findsNothing);
    expect(await SettingsStore(db).get(SettingKeys.testMode), 'false');

    await t.pageBack();
    await t.pumpAndSettle();
    await _tap(t, 'Activity log');
    await _waitFor(t, find.text('Added Ravi K (W-03, Worker)'));
    expect(find.text('Test mode turned off: entries are now real data'), findsOneWidget);
    await _tap(t, 'People');
    expect(find.text('Test mode turned off: entries are now real data'), findsNothing);
    expect(find.text('Added Ravi K (W-03, Worker)'), findsOneWidget);
  });

  testWidgets('the app locks after 5 idle minutes and after a minute away, never while held; the screen stays', (t) async {
    final (admin, _) = await _setUpPhone(t, db);
    var now = DateTime(2026, 11, 19, 10);
    t.view.physicalSize = const Size(1000, 4000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    turnOffAnimations(t);
    addTearDown(() => _close(t));
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          initialLanguageProvider.overrideWithValue('en'),
          deviceFactsProvider.overrideWith(
            (ref) async => const DeviceFacts(deviceModel: 'Test Phone', androidVersion: '16', appVersion: '1.0.0+1'),
          ),
          pinHasherProvider.overrideWithValue(fastHasher),
          visitFormProvider.overrideWith((ref) async => _visitForm),
          labFormProvider.overrideWith((ref) async => _labForm),
          mediaDirsProvider.overrideWith((ref) async => MediaDirs.under(_media.path)),
          authProvider.overrideWith(() => AuthController(SignedIn(admin))),
          autoLockClockProvider.overrideWithValue(() => now),
        ],
        child: const Ai4tbApp(),
      ),
    );
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await t.pumpAndSettle();
    await _tap(t, 'Records');
    expect(find.text('Records'), findsWidgets);

    await t.pump(const Duration(minutes: 4));
    expect(find.text('Who is collecting today?'), findsNothing);
    await t.pump(const Duration(minutes: 1, seconds: 1));
    await _waitFor(t, find.text('Who is collecting today?'));
    expect(find.text('PIN for Thiyagu'), findsOneWidget);
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    expect(await _actions(db), contains(AuditActions.autoLocked));

    await _pin(t, '123456');
    await _waitFor(t, find.text('Search by study ID'));
    expect(find.text('Who is collecting today?'), findsNothing);
    expect(find.text('Start new participant'), findsNothing, reason: 'back on the Records screen, not Home');

    final container = ProviderScope.containerOf(t.element(find.byType(Ai4tbApp)));
    container.read(autoLockHoldsProvider.notifier).hold('recording_test');
    await t.pump(const Duration(minutes: 6));
    expect(find.text('Who is collecting today?'), findsNothing, reason: 'never locks during a recording');
    container.read(autoLockHoldsProvider.notifier).release('recording_test');

    _goAway(t);
    now = now.add(const Duration(seconds: 30));
    _comeBack(t);
    await t.pump();
    expect(find.text('Who is collecting today?'), findsNothing, reason: 'away less than a minute');

    _goAway(t);
    now = now.add(const Duration(minutes: 2));
    _comeBack(t);
    await _waitFor(t, find.text('Who is collecting today?'));
  });
}
