import 'dart:io';

import 'package:ai4tb_collect/app.dart';
import 'package:ai4tb_collect/core/auth/auth_controller.dart';
import 'package:ai4tb_collect/core/auth/auto_lock.dart';
import 'package:ai4tb_collect/core/auth/roles.dart';
import 'package:ai4tb_collect/core/context/app_context.dart';
import 'package:ai4tb_collect/core/db/app_database.dart';
import 'package:ai4tb_collect/core/db/audit_repository.dart';
import 'package:ai4tb_collect/core/db/dataset_ids.dart';
import 'package:ai4tb_collect/core/db/db_providers.dart';
import 'package:ai4tb_collect/core/db/settings_store.dart';
import 'package:ai4tb_collect/core/db/worker_repository.dart';
import 'package:ai4tb_collect/core/forms/form_definition.dart';
import 'package:ai4tb_collect/core/forms/form_providers.dart';
import 'package:ai4tb_collect/core/i18n/locale_controller.dart';
import 'package:ai4tb_collect/core/storage/media_dirs.dart';
import 'package:ai4tb_collect/core/ui/illustrations.dart';
import 'package:ai4tb_collect/core/ui/motion.dart';
import 'package:ai4tb_collect/features/login/login_screen.dart';
import 'package:drift/drift.dart' show OrderingTerm, Value;
import 'package:flutter/services.dart';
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

Future<void> _start(WidgetTester t, AppDatabase db, {AuthState? signedIn, Size size = const Size(1000, 4000)}) async {
  t.view.physicalSize = size;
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

/// A phone that has been set up, with its one user Thiyagu (W-01, PIN 0000).
/// Hashing runs in a background isolate, which needs real time ([WidgetTester.runAsync]).
Future<WorkerRow> _setUpPhone(WidgetTester t, AppDatabase db) async {
  final repo = WorkerRepository(db, hasher: fastHasher);
  late WorkerRow admin;
  await t.runAsync(() async {
    admin = await repo.completeSetup(
      const SetupAnswers(
        language: 'en',
        siteCode: 'HUB',
        deviceId: 'HUB-01',
        firstSerial: 1,
        lastSerial: 999,
        adminName: 'Thiyagu',
        adminPin: '0000',
        recoveryCode: 'ABCD-EFGH-JKMN',
      ),
      deviceIdBefore: 'old',
      appVersion: '1.0.0+1',
    );
  });
  return admin;
}

/// The app's own font, so texts wrap as they do on a phone.
Future<void> _loadAppFont(WidgetTester t) => t.runAsync(() async {
  final font = FontLoader('NotoSans');
  for (final weight in ['Regular', 'SemiBold', 'Bold', 'ExtraBold']) {
    font.addFont(Future.value(ByteData.sublistView(File('assets/fonts/noto_sans/NotoSans-$weight.ttf').readAsBytesSync())));
  }
  await font.load();
});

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

  testWidgets('a fresh install goes through setup (name only; the PIN is 0000) and opens Home in test mode', (t) async {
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

    expect(find.text('Your name'), findsOneWidget);
    expect(find.byKey(const ValueKey('pin_key_0')), findsNothing);
    await t.enterText(find.byKey(const ValueKey('setup_name')), 'Thiyagu');
    await t.pumpAndSettle();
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

    expect(find.text('Admin only'), findsNothing);
    expect(find.text('TEST MODE · entries are practice data'), findsOneWidget);
    final admin = (await db.select(db.workers).get()).single;
    expect((admin.id, admin.displayName, admin.role), ('W-01', 'Thiyagu', WorkerRoles.admin));
    expect(await SettingsStore(db).get(SettingKeys.siteCode), 'OTY');
    expect(await SettingsStore(db).get(SettingKeys.siteTests('OTY')), 'cbnaat;afb_smear;culture;chest_xray');
    expect(await _actions(db), [AuditActions.deviceRegistered, AuditActions.workerAdded, AuditActions.testModeOn]);
    final check = await t.runAsync(() => WorkerRepository(db, hasher: fastHasher).checkPin('W-01', '0000', adminStamp));
    expect(check, isA<PinOk>());
  });

  testWidgets('opening the app asks for the one PIN; every task is on Home; locking returns to it; wrong PINs lock out', (t) async {
    await _setUpPhone(t, db);
    await _start(t, db);
    expect(find.text('Welcome'), findsOneWidget);
    expect(find.text('Thiyagu', findRichText: true), findsNothing, reason: 'the name is not shown');
    expect(find.text('Enter your 4-digit PIN'), findsOneWidget);
    expect(find.textContaining('Perundurai'), findsNothing, reason: 'the hospital is not shown');
    expect(find.text('தமிழ்'), findsNothing, reason: 'the language is changed in Settings only');
    expect(find.textContaining('recovery code'), findsNothing, reason: 'only asked for after "Forgot your PIN?"');

    await _pin(t, '9999');
    await _waitFor(t, find.text('Wrong PIN · 4 tries left'));
    await _pin(t, '0000');
    await _waitFor(t, find.text('Start new participant'));
    expect(find.textContaining('Thiyagu', findRichText: true), findsNothing, reason: 'Home does not show the name');
    for (final task in ['Export dataset', 'Upload to Google Drive', 'How to use this app', 'Settings', 'Activity log']) {
      await t.scrollUntilVisible(find.text(task), 200, scrollable: find.byType(Scrollable).first);
      expect(find.text(task), findsOneWidget, reason: task);
    }

    expect(find.byIcon(Icons.lock_rounded), findsNothing, reason: 'no lock button on Home');
    ProviderScope.containerOf(t.element(find.byType(Scaffold).first)).read(authProvider.notifier).lock();
    await t.pumpAndSettle();
    expect(find.text('Welcome'), findsOneWidget);
    for (var i = 0; i < 5; i++) {
      await _pin(t, '9999');
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await t.pumpAndSettle();
    }
    await _waitFor(t, find.textContaining('Too many wrong PINs'));
    expect(await _actions(db), containsAll([AuditActions.login, AuditActions.lockedOut]));
    expect((await (db.select(db.workers)..where((w) => w.id.equals('W-01'))).getSingle()).lockedUntil, isNotNull);
  });

  for (final (name, size, scale, picture) in [
    ('a tall phone', const Size(437, 975), 1.0, true as bool?),
    ('a small phone', const Size(360, 640), 1.0, false),
    ('a large font', const Size(437, 975), 1.6, null),
  ]) {
    testWidgets('the PIN screen fits on $name; the picture shows only when there is space', (t) async {
      await _setUpPhone(t, db);
      t.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      await _start(t, db, size: size);
      expect(t.takeException(), isNull);
      if (picture != null) expect(find.byType(IllustrationView), picture ? findsOneWidget : findsNothing);
      final title = t.getRect(find.text('AI4TB Collect'));
      final welcome = t.getRect(find.text('Welcome'));
      expect(welcome.top, greaterThan(title.bottom));
      final mark = t.getRect(find.byKey(const ValueKey('app_mark')));
      expect((mark.left + title.right) / 2, closeTo(size.width / 2, 1), reason: 'logo and name are centred');
      if (picture == true) {
        final drawn = t.getRect(find.byType(IllustrationView));
        expect(drawn.top, greaterThan(title.bottom));
        expect(drawn.bottom, lessThan(welcome.top));
      }
    });
  }

  for (final (name, size, scale) in [
    ('a tall phone', const Size(437, 975), 1.0),
    ('a small phone with a large font', const Size(360, 640), 1.6),
  ]) {
    testWidgets('after the right PIN the welcome plays in the middle of the screen, then Home opens: $name', (t) async {
      await _loadAppFont(t);
      await _setUpPhone(t, db);
      t.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      await _start(t, db, size: size);
      t.platformDispatcher.clearAccessibilityFeaturesTestValue();
      await t.pump();
      for (final d in '0000'.split('')) {
        await t.ensureVisible(find.byKey(ValueKey('pin_key_$d')));
        await t.tap(find.byKey(ValueKey('pin_key_$d')));
        await t.pump();
      }
      for (var i = 0; i < 100 && find.byType(Celebrate).evaluate().isEmpty; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 25)));
        await t.pump();
      }
      for (var ms = 0; ms < 700; ms += 100) {
        await t.pump(const Duration(milliseconds: 100));
      }
      final welcome = t.getRect(find.byType(Celebrate));
      expect(find.textContaining('locks itself'), findsNothing);
      expect(welcome.center.dx, closeTo(size.width / 2, 1));
      expect(welcome.center.dy, closeTo(size.height / 2, 1));
      expect(welcome.top, greaterThan(t.getRect(find.text('AI4TB Collect').last).bottom));
      expect(t.takeException(), isNull);
      turnOffAnimations(t);
      await t.pump(const Duration(milliseconds: 400));
      await _waitFor(t, find.byKey(const ValueKey('home_header')));
    });
  }

  testWidgets('locking covers the app in the very first frame, with animations on', (t) async {
    final admin = await _setUpPhone(t, db);
    await _start(t, db, signedIn: SignedIn(admin));
    t.platformDispatcher.clearAccessibilityFeaturesTestValue();
    await t.pump();
    ProviderScope.containerOf(t.element(find.byType(Scaffold).first)).read(authProvider.notifier).lock();
    await t.pump();
    final login = find.byType(LoginScreen);
    expect(login, findsOneWidget);
    for (final fade in t.widgetList<FadeTransition>(find.ancestor(of: login, matching: find.byType(FadeTransition)))) {
      expect(fade.opacity.value, 1);
    }
    expect(find.byKey(const ValueKey('home_header')), findsNothing);
    turnOffAnimations(t);
    await t.pumpAndSettle();
  });

  testWidgets('"Forgot your PIN?" asks for the recovery code, then a new PIN opens the app', (t) async {
    await _setUpPhone(t, db);
    await _start(t, db);
    await _tap(t, 'Forgot your PIN?');
    expect(find.text('Recovery code'), findsOneWidget);

    await t.enterText(find.byKey(const ValueKey('recovery_input')), 'ABCD-EFGH-JKMN');
    await t.pumpAndSettle();
    await t.tap(find.text('Check code'));
    await _waitFor(t, find.byKey(const ValueKey('pin_key_0')));
    await _pin(t, '2468');
    for (final d in '2468'.split('')) {
      await t.tap(find.byKey(ValueKey('pin_key_$d')));
      await t.pump();
    }
    await _waitFor(t, find.text('I have written it down'));
    await _tap(t, 'I have written it down');
    await t.tap(find.text('Continue'));
    await _waitFor(t, find.text('Start new participant'));
    final check = await t.runAsync(() => WorkerRepository(db, hasher: fastHasher).checkPin('W-01', '2468', adminStamp));
    expect(check, isA<PinOk>());
  });

  testWidgets('Settings has no people; the PIN is changed and test mode turned off; both show in the activity log', (t) async {
    final admin = await _setUpPhone(t, db);
    await _start(t, db, signedIn: SignedIn(admin));
    expect(find.text('TEST MODE · entries are practice data'), findsOneWidget);

    await t.scrollUntilVisible(find.text('Settings'), 200, scrollable: find.byType(Scrollable).first);
    await _tap(t, 'Settings');
    await _waitFor(t, find.text('This phone'));
    expect(find.text('People'), findsNothing);
    expect(find.text('Add a person'), findsNothing);

    await t.scrollUntilVisible(find.byKey(const ValueKey('change_pin')), 200, scrollable: find.byType(Scrollable).first);
    await t.tap(find.byKey(const ValueKey('change_pin')));
    await t.pumpAndSettle();
    expect(find.text('Enter your current PIN'), findsOneWidget);
    await _pin(t, '0000');
    await _pin(t, '4321');
    await _pin(t, '4321');
    await _waitFor(t, find.text('✓ The new PIN is saved.'));

    await t.scrollUntilVisible(find.byKey(const ValueKey('test_mode_switch')), -200, scrollable: find.byType(Scrollable).first);
    await t.tap(find.byKey(const ValueKey('test_mode_switch')));
    await t.pumpAndSettle();
    expect(find.text('Turn test mode off?'), findsOneWidget);
    await t.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text('Turn off')));
    await _waitFor(t, find.text('Test mode is off: entries are real participant data'));
    expect(find.text('TEST MODE · entries are practice data'), findsNothing);
    expect(await SettingsStore(db).get(SettingKeys.testMode), 'false');

    await t.pageBack();
    await t.pumpAndSettle();
    await t.scrollUntilVisible(find.text('Activity log'), 200, scrollable: find.byType(Scrollable).first);
    await _tap(t, 'Activity log');
    await _waitFor(t, find.text('New PIN for W-01'));
    expect(find.text('Test mode turned off: entries are now real data'), findsOneWidget);
    final check = await t.runAsync(() => WorkerRepository(db, hasher: fastHasher).checkPin('W-01', '4321', adminStamp));
    expect(check, isA<PinOk>());
  });

  testWidgets('a phone set up before the 4-digit PIN opens with 0000', (t) async {
    final repo = WorkerRepository(db, hasher: fastHasher);
    await _setUpPhone(t, db);
    await t.runAsync(() async {
      await repo.changeOwnPin('0000', '5678', adminStamp.as('W-01', isAdmin: true));
      await SettingsStore(db).remove(SettingKeys.defaultPinSet);
    });
    await _start(t, db);
    await _waitFor(t, find.text('Welcome'));
    await _pin(t, '0000');
    await _waitFor(t, find.text('Start new participant'));
    expect(await SettingsStore(db).get(SettingKeys.defaultPinSet), 'true');
  });

  testWidgets('Settings → Delete a participant: study ID, reason, the ID typed again; logged without data', (t) async {
    final admin = await _setUpPhone(t, db);
    await t.runAsync(() async {
      for (final (id, serial) in [('HUB-0001', 1), ('HUB-0002', 2)]) {
        await db.into(db.participants).insert(
          ParticipantsCompanion.insert(
            studyId: id,
            siteCode: 'HUB',
            serial: serial,
            datasetSerial: Value(serial),
            datasetId: Value(datasetIdOf(serial, isTest: false)),
            isTest: false,
            createdBy: 'W-01',
            createdAt: DateTime.utc(2026, 12, 1),
          ),
        );
      }
      final recordings = MediaDirs.under(_media.path).recordings..createSync(recursive: true);
      File('${recordings.path}/HUB-0001_solicited_a1.wav').writeAsBytesSync([0]);
    });
    await _start(t, db, signedIn: SignedIn(admin));
    await t.scrollUntilVisible(find.text('Settings'), 200, scrollable: find.byType(Scrollable).first);
    await _tap(t, 'Settings');
    await _waitFor(t, find.text('This phone'));

    Future<void> open() async {
      await t.scrollUntilVisible(find.byKey(const ValueKey('delete_participant')), 200, scrollable: find.byType(Scrollable).first);
      await t.tap(find.byKey(const ValueKey('delete_participant')));
      await _waitFor(t, find.byKey(const ValueKey('delete_study_id')));
    }

    await open();
    await t.enterText(find.byKey(const ValueKey('delete_study_id')), 'HUB-0009');
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('delete_next')));
    await _waitFor(t, find.text('No participant with study ID HUB-0009 on this phone.'));

    await open();
    await t.enterText(find.byKey(const ValueKey('delete_study_id')), ' hub-0001 ');
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('delete_next')));
    await _waitFor(t, find.text('Why delete HUB-0001?'));
    await _tap(t, 'Entered by mistake');

    expect(find.text('Delete HUB-0001 for good?'), findsOneWidget);
    expect(find.textContaining('Afterwards, HUB-0001 and its dataset ID are free again'), findsOneWidget);
    final confirm = find.byKey(const ValueKey('delete_confirm'));
    await t.enterText(find.byKey(const ValueKey('delete_confirm_id')), 'HUB-0002');
    await t.pumpAndSettle();
    expect(t.widget<FilledButton>(confirm).onPressed, isNull, reason: 'only the same study ID unlocks the button');
    await t.enterText(find.byKey(const ValueKey('delete_confirm_id')), 'HUB-0001');
    await t.pumpAndSettle();
    await t.tap(confirm);
    await _waitFor(t, find.text('Deleted HUB-0001 (0 visits, 1 files).'));

    expect((await db.select(db.participants).get()).map((r) => r.studyId), ['HUB-0002']);
    expect(MediaDirs.under(_media.path).recordings.listSync(), isEmpty);
    final entry = await (db.select(db.auditLog)..where((e) => e.action.equals(AuditActions.participantDeleted))).getSingle();
    expect((entry.target, entry.studyId, entry.reason, entry.operatorId, entry.oldValue), ('HUB-0001', null, 'entered_by_mistake', 'W-01', 'AI4TB-0001'));

    await t.pageBack();
    await t.pumpAndSettle();
    await t.scrollUntilVisible(find.text('Activity log'), 200, scrollable: find.byType(Scrollable).first);
    await _tap(t, 'Activity log');
    await _waitFor(t, find.text('Deleted participant HUB-0001 · AI4TB-0001 (0 visits, 1 files)'));
  });

  testWidgets('the app locks after 5 idle minutes and after a minute away, never while held; the screen stays', (t) async {
    final admin = await _setUpPhone(t, db);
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
    expect(find.text('Welcome'), findsNothing);
    await t.pump(const Duration(minutes: 1, seconds: 1));
    await _waitFor(t, find.text('Welcome'));
    expect(find.text('Welcome'), findsOneWidget);
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    expect(await _actions(db), contains(AuditActions.autoLocked));

    await _pin(t, '0000');
    await _waitFor(t, find.text('Search by study ID or dataset ID'));
    expect(find.text('Welcome'), findsNothing);
    expect(find.text('Start new participant'), findsNothing, reason: 'back on the Records screen, not Home');

    final container = ProviderScope.containerOf(t.element(find.byType(Ai4tbApp)));
    container.read(autoLockHoldsProvider.notifier).hold('recording_test');
    await t.pump(const Duration(minutes: 6));
    expect(find.text('Welcome'), findsNothing, reason: 'never locks during a recording');
    container.read(autoLockHoldsProvider.notifier).release('recording_test');

    _goAway(t);
    now = now.add(const Duration(seconds: 30));
    _comeBack(t);
    await t.pump();
    expect(find.text('Welcome'), findsNothing, reason: 'away less than a minute');

    _goAway(t);
    now = now.add(const Duration(minutes: 2));
    _comeBack(t);
    await _waitFor(t, find.text('Welcome'));
  });
}
