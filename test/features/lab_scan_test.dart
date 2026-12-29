import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:ai4tb_collect/app.dart';
import 'package:ai4tb_collect/core/auth/auth_controller.dart';
import 'package:ai4tb_collect/core/context/app_context.dart';
import 'package:ai4tb_collect/core/db/app_database.dart';
import 'package:ai4tb_collect/core/db/db_providers.dart';
import 'package:ai4tb_collect/core/db/visit_repository.dart';
import 'package:ai4tb_collect/core/forms/form_definition.dart';
import 'package:ai4tb_collect/core/forms/form_providers.dart';
import 'package:ai4tb_collect/core/i18n/app_localizations.dart';
import 'package:ai4tb_collect/core/i18n/app_localizations_en.dart';
import 'package:ai4tb_collect/core/i18n/locale_controller.dart';
import 'package:ai4tb_collect/core/scan/report_parser.dart';
import 'package:ai4tb_collect/core/scan/report_terms.dart';
import 'package:ai4tb_collect/core/scan/report_text.dart';
import 'package:ai4tb_collect/features/scan/paddle_report_reader.dart';
import 'package:ai4tb_collect/features/scan/report_photo.dart';
import 'package:ai4tb_collect/features/scan/scan_report.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import '../helpers/motion_off.dart';
import '../helpers/test_db.dart';

final _visitForm = FormDefinition.parse(File(visitFormAsset).readAsStringSync());
final _labForm = FormDefinition.parse(File(labFormAsset).readAsStringSync());
final _parser = ReportParser(ReportTerms.parse(File(reportTermsAsset).readAsStringSync()));
final _l10n = AppLocalizationsEn();

class _FakeReader implements ReportTextReader {
  List<String> lines = const [];

  @override
  String get id => 'fake';

  @override
  Future<List<TextPiece>> read(String imagePath) async => [
    for (final (i, line) in lines.indexed) TextPiece(line, left: 0, right: 300, top: i * 40, bottom: i * 40 + 30),
  ];

  @override
  Future<void> close() async {}
}

/// The app's own fonts: the test font is about twice as wide, so nothing would fit at the largest size.
Future<void> _loadAppFonts() async {
  for (final (family, folder) in [('NotoSans', 'noto_sans'), ('NotoSansTamil', 'noto_sans_tamil')]) {
    final loader = FontLoader(family);
    for (final file in Directory('assets/fonts/$folder').listSync().whereType<File>().where((f) => f.path.endsWith('.ttf'))) {
      loader.addFont(Future.value(ByteData.sublistView(file.readAsBytesSync())));
    }
    await loader.load();
  }
}

void main() {
  late AppDatabase db;
  late Directory folder;
  late _FakeReader reader;
  late String studyId;

  setUp(() async {
    db = memoryDatabase();
    folder = Directory.systemTemp.createTempSync('lab_scan');
    reader = _FakeReader();
    final visits = VisitRepository(db);
    final visit = await visits.createVisit(context: testAppContext, formId: 'visit', formVersion: _visitForm.version);
    studyId = await visits.assignStudyId(visit.id, cohort: 'B');
    await visits.saveAnswer(
      visitId: visit.id,
      key: 'tests_planned',
      value: 'cbnaat;truenat;afb_smear;culture;chest_xray',
      formVersion: _visitForm.version,
    );
    await visits.saveIdentifier(visitId: visit.id, studyId: studyId, key: 'hospital_reg_no', value: 'OPD/77-A');
    await visits.completeVisit(visit.id, finishStep: 10);
  });

  tearDown(() async {
    await db.close();
    folder.deleteSync(recursive: true);
  });

  File photo() => File(p.join(folder.path, 'cache', 'CAP1.png'));
  Directory scans() => Directory(p.join(folder.path, 'cache', 'report_scan'));

  Future<void> waitFor(WidgetTester t, Finder finder) async {
    for (var i = 0; i < 200 && finder.evaluate().isEmpty; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await t.pump(const Duration(milliseconds: 100));
    }
    expect(finder, findsWidgets);
    await t.pumpAndSettle();
  }

  Future<void> letFilesFinish(WidgetTester t) async {
    for (var i = 0; i < 15; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await t.pump(const Duration(milliseconds: 50));
    }
    await t.pumpAndSettle();
  }

  Future<void> close(WidgetTester t) async {
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 1));
  }

  Future<void> open(WidgetTester t, {bool supported = true, String language = 'en'}) async {
    t.view.physicalSize = const Size(1000, 6000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    turnOffAnimations(t);
    addTearDown(() => close(t));
    await t.runAsync(() async {
      final recorder = ui.PictureRecorder();
      ui.Canvas(recorder).drawColor(Colors.white, BlendMode.src);
      final png = await (await recorder.endRecording().toImage(60, 80)).toByteData(format: ui.ImageByteFormat.png);
      photo()
        ..createSync(recursive: true)
        ..writeAsBytesSync(png!.buffer.asUint8List());
    });
    await t.pumpWidget(
      ProviderScope(
        retry: (retryCount, error) => null,
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          initialLanguageProvider.overrideWithValue(language),
          appContextProvider.overrideWith((ref) async => testAppContext),
          authProvider.overrideWith(() => AuthController(SignedIn(testAdmin))),
          visitFormProvider.overrideWith((ref) async => _visitForm),
          labFormProvider.overrideWith((ref) async => _labForm),
          reportScanSupportProvider.overrideWith((ref) async => supported),
          reportParserProvider.overrideWith((ref) async => _parser),
          reportTextReaderProvider.overrideWith((ref) => reader),
          reportPhotosProvider.overrideWith((ref) async => ReportPhotos(scans())),
          reportSourcesProvider.overrideWithValue(
            ReportSources(camera: (_) async => photo().path, file: () async => photo().path),
          ),
        ],
        child: const Ai4tbApp(),
      ),
    );
    await t.pumpAndSettle();
    final l10n = await AppLocalizations.delegate.load(Locale(language));
    await t.tap(find.text(l10n.homeLabs));
    await t.pumpAndSettle();
    await t.tap(find.text(studyId));
    await t.pumpAndSettle();
  }

  Future<void> scan(WidgetTester t, Finder button) async {
    await t.tap(button);
    await waitFor(t, find.byKey(const ValueKey('crop_read')));
    await t.tap(find.byKey(const ValueKey('crop_read')));
    await waitFor(t, find.byKey(const ValueKey('scan_matches')));
    // Let the photo on the check screen load: Windows cannot delete a file that is still being read.
    await letFilesFinish(t);
  }

  Future<List<Map<String, Object?>>> saved() async => [
    for (final r in await db.select(db.labResults).get()) jsonDecode(r.answers) as Map<String, Object?>,
  ];

  testWidgets('Scan report on the card: check, read back, save; the photo is gone', (t) async {
    reader.lines = ['UHID: OPD/77-A', 'CBNAAT', 'MTB detected', 'Rif resistance not detected', 'Specimen: sputum', 'Report date: 05/12/2026'];
    await open(t);
    expect(find.byKey(const ValueKey('scan_afb_smear')), findsOneWidget);
    expect(find.byKey(const ValueKey('scan_chest_xray')), findsNothing);

    await scan(t, find.byKey(const ValueKey('scan_cbnaat')));
    expect(find.text(_l10n.scanIdSame), findsOneWidget);
    expect(find.text(_l10n.scanReadText), findsNothing, reason: 'the text of the report is for the scan test only');
    await t.tap(find.byKey(const ValueKey('scan_matches')));
    await waitFor(t, find.text(_l10n.readbackAsk));
    expect(await saved(), isEmpty, reason: 'nothing is saved before the read-back');
    expect(find.text('Hospital ID: OPD/77-A'), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('readback_save')));
    await waitFor(t, find.text(_l10n.labSaved));

    expect(await saved(), [
      {
        'lab_test_type': 'cbnaat',
        'lab_result': 'mtb_detected',
        'lab_rif_resistance': 'not_detected',
        'lab_sample_type': 'sputum',
        'lab_result_date': '2026-12-05',
      },
    ]);
    expect(photo().existsSync(), isFalse);
    expect(scans().existsSync(), isFalse);
    await close(t);
  });

  for (final (test, lines, expected) in [
    ('truenat', ['TrueNat MTB', 'MTB not detected'], {'lab_result': 'mtb_not_detected'}),
    ('afb_smear', ['AFB smear', 'Result: Positive 2+'], {'lab_result': 'mtb_detected', 'lab_smear_grade': '2plus'}),
    ('culture', ['MGIT culture', 'Positive for Mycobacterium tuberculosis'], {'lab_culture_result': 'positive_mtb'}),
    ('culture', ['MGIT culture', 'No growth'], {'lab_culture_result': 'negative'}),
  ]) {
    testWidgets('${expected.values.first} is scanned and saved for $test', (t) async {
      reader.lines = [...lines, 'Specimen: sputum', 'Report date: 05/12/2026'];
      await open(t);
      await scan(t, find.byKey(ValueKey('scan_$test')));
      expect(find.text(_l10n.scanIdNotFound), findsOneWidget);
      await t.tap(find.byKey(const ValueKey('scan_matches')));
      await waitFor(t, find.text(_l10n.readbackAsk));
      await t.tap(find.byKey(const ValueKey('readback_save')));
      await waitFor(t, find.text(_l10n.labSaved));
      expect(await saved(), [
        {'lab_test_type': test, ...expected, 'lab_sample_type': 'sputum', 'lab_result_date': '2026-12-05'},
      ]);
      expect(find.byKey(ValueKey('scan_$test')), findsNothing, reason: 'the report is in');
      expect(find.byKey(ValueKey('another_$test')), findsOneWidget);
      await close(t);
    });
  }

  for (final language in ['en', 'ta']) {
    testWidgets('the scan fits on a phone with the largest font ($language)', (t) async {
      await _loadAppFonts();
      final l10n = await AppLocalizations.delegate.load(Locale(language));
      reader.lines = ['UHID: 999888', 'CBNAAT', 'MTB detected'];
      await open(t, language: language);
      t.view.physicalSize = const Size(1080, 2400);
      t.view.devicePixelRatio = 2.6;
      t.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      await t.pumpAndSettle();
      Finder list() => find.byType(Scrollable).hitTestable().first;
      await t.scrollUntilVisible(find.byKey(const ValueKey('scan_cbnaat')), 200, scrollable: list());
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      await scan(t, find.byKey(const ValueKey('scan_cbnaat')));
      await t.scrollUntilVisible(find.text(l10n.scanIdDifferent('OPD/77-A')), 150, scrollable: list());
      expect(t.takeException(), isNull);
      await t.tap(find.byKey(const ValueKey('scan_matches')));
      await letFilesFinish(t);
      expect(find.text(l10n.labScanReport), findsWidgets);
      expect(t.takeException(), isNull);
      await close(t);
    });
  }

  testWidgets('what the scan could not read stays empty, also where typing has a default', (t) async {
    reader.lines = ['UHID: 999888', 'AFB smear', 'No AFB seen'];
    await open(t);
    await scan(t, find.byKey(const ValueKey('scan_afb_smear')));
    expect(find.text(_l10n.scanIdDifferent('OPD/77-A')), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('scan_matches')));
    await letFilesFinish(t);

    expect(find.text(_l10n.readbackAsk), findsNothing, reason: 'the sample and the date are still missing');
    expect(find.text(_l10n.scanFromScan), findsOneWidget);
    expect(find.text(_l10n.scanNotRead), findsNWidgets(2));
    expect(t.widget<ButtonStyleButton>(find.byKey(const ValueKey('lab_check_save'))).onPressed, isNull);
    expect(await saved(), isEmpty);
    await close(t);
  });

  testWidgets('a report of another test fills in nothing, and cancelling keeps the typed entry', (t) async {
    reader.lines = ['TrueNat', 'MTB detected'];
    await open(t);
    await t.tap(find.byKey(const ValueKey('enter_cbnaat')));
    await t.pumpAndSettle();
    await t.tap(find.text('Negative (MTB not detected)'));
    await t.pumpAndSettle();
    await scan(t, find.byKey(const ValueKey('scan_file')));
    expect(find.text(_l10n.scanNoticeWrongTest), findsOneWidget);
    expect(find.text(_l10n.scanFromScan), findsNothing);
    await t.tap(find.text(_l10n.cancel).last);
    await waitFor(t, find.byKey(const ValueKey('lab_check_save')));
    expect(t.widget<ButtonStyleButton>(find.byKey(const ValueKey('lab_check_save'))).onPressed, isNotNull);
    expect(scans().existsSync(), isFalse);
    await close(t);
  });

  testWidgets('a phone that cannot scan shows only entering by hand', (t) async {
    await open(t, supported: false);
    expect(find.byKey(const ValueKey('scan_cbnaat')), findsNothing);
    await t.tap(find.byKey(const ValueKey('enter_cbnaat')));
    await t.pumpAndSettle();
    expect(find.byType(ReportScanBox), findsNothing);
    expect(find.byKey(const ValueKey('lab_check_save')), findsOneWidget);
    await close(t);
  });
}
