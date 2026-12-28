import 'dart:io';

import 'package:ai4tb_collect/core/auth/auth_controller.dart';
import 'package:ai4tb_collect/core/context/app_context.dart';
import 'package:ai4tb_collect/core/forms/form_definition.dart';
import 'package:ai4tb_collect/core/forms/form_providers.dart';
import 'package:ai4tb_collect/core/i18n/app_localizations.dart';
import 'package:ai4tb_collect/core/scan/report_parser.dart';
import 'package:ai4tb_collect/core/scan/report_terms.dart';
import 'package:ai4tb_collect/core/scan/report_text.dart';
import 'package:ai4tb_collect/core/theme/app_theme.dart';
import 'package:ai4tb_collect/features/scan/paddle_report_reader.dart';
import 'package:ai4tb_collect/features/scan/report_check_screen.dart';
import 'package:ai4tb_collect/features/scan/report_photo.dart';
import 'package:ai4tb_collect/features/scan/scan_test_log.dart';
import 'package:ai4tb_collect/features/scan/scan_test_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import '../helpers/motion_off.dart';
import '../helpers/test_db.dart';

final _form = FormDefinition.parse(File(labFormAsset).readAsStringSync());
final _terms = ReportTerms.parse(File(reportTermsAsset).readAsStringSync());
final _parser = ReportParser(_terms);

List<TextPiece> _page(List<String> lines) => [
  for (final (i, line) in lines.indexed) TextPiece(line, left: 0, right: 300, top: i * 40, bottom: i * 40 + 30),
];

ReportReading _read(String test, List<String> lines) =>
    _parser.parse(_page(lines), testCode: test, today: DateTime(2026, 12, 28), minDate: DateTime(2020));

Widget _app(Widget home, {Locale locale = const Locale('en'), Directory? folder}) => ProviderScope(
  overrides: [
    appContextProvider.overrideWith((ref) async => testAppContext),
    authProvider.overrideWith(() => AuthController(SignedIn(testAdmin))),
    labFormProvider.overrideWith((ref) async => _form),
    reportScanSupportProvider.overrideWith((ref) async => true),
    if (folder != null) ...[
      reportPhotosProvider.overrideWith((ref) async => ReportPhotos(Directory(p.join(folder.path, 'photos')))),
      scanTestLogProvider.overrideWith((ref) async => ScanTestLog(File(p.join(folder.path, 'log.json')))),
    ],
  ],
  child: MaterialApp(
    theme: buildAppTheme(),
    locale: locale,
    supportedLocales: const [Locale('en'), Locale('ta')],
    localizationsDelegates: const [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
    home: home,
  ),
);

void _phone(WidgetTester t, {double textScale = 1}) {
  t.view.physicalSize = const Size(1080, 2400);
  t.view.devicePixelRatio = 2.6;
  t.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(t.view.reset);
  addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
  turnOffAnimations(t);
}

void main() {
  test('the page transform lays the four corners flat', () {
    const corners = [Offset(120, 80), Offset(900, 140), Offset(960, 1300), Offset(60, 1200)];
    final m = pageTransform(corners, 800, 1100);
    const target = [Offset.zero, Offset(800, 0), Offset(800, 1100), Offset(0, 1100)];
    for (final (i, c) in corners.indexed) {
      final to = MatrixUtils.transformPoint(m, c);
      expect((to - target[i]).distance, lessThan(.01), reason: 'corner $i');
    }
  });

  group('counting the scan test', () {
    test('right, left empty and wrong', () {
      final reading = _read('afb_smear', ['AFB smear 2+', 'Specimen: sputum']);
      expect(
        compareScan(reading, {
          'lab_result': 'mtb_detected',
          'lab_smear_grade': '3plus',
          'lab_sample_type': 'sputum',
          'lab_result_date': '2026-12-05',
        }, _terms),
        {
          ReportField.result: ScanOutcome.correct,
          ReportField.grade: ScanOutcome.wrong,
          ReportField.sample: ScanOutcome.correct,
          ReportField.date: ScanOutcome.empty,
        },
      );
    });

    test('something the report does not say is not counted', () {
      final reading = _read('cbnaat', ['CBNAAT', 'MTB detected']);
      expect(
        compareScan(reading, {'lab_result': 'mtb_detected', 'lab_rif_resistance': 'not_written'}, _terms),
        {ReportField.result: ScanOutcome.correct},
      );
    });

    test('the log keeps counts only, and can be cleared', () async {
      final folder = await Directory.systemTemp.createTemp('scan_log');
      addTearDown(() => folder.delete(recursive: true));
      final log = ScanTestLog(File(p.join(folder.path, 'log.json')));
      for (final outcome in [ScanOutcome.correct, ScanOutcome.correct, ScanOutcome.wrong]) {
        await log.add(testCode: 'cbnaat', handwritten: true, reader: 'r', terms: '1', outcomes: {ReportField.result: outcome});
      }
      final tally = tallyOf(await log.entries());
      expect(tally.scans, 3);
      expect(tally.fields[ReportField.result], {ScanOutcome.correct: 2, ScanOutcome.empty: 0, ScanOutcome.wrong: 1});
      await log.clear();
      expect(await log.entries(), isEmpty);
    });
  });

  test('photos are deleted after use, with the copy the camera left', () async {
    final cache = await Directory.systemTemp.createTemp('scan_cache');
    addTearDown(() => cache.delete(recursive: true));
    final photos = ReportPhotos(Directory(p.join(cache.path, 'report_scan')));
    final fromCamera = await File(p.join(cache.path, 'CAP1.jpg')).writeAsBytes([1, 2, 3]);
    final kept = await photos.take(fromCamera.path);
    expect(await kept.readAsBytes(), [1, 2, 3]);
    expect(await fromCamera.exists(), isFalse);
    await photos.clear();
    expect(await kept.exists(), isFalse);

    final otherName = Link(p.join((await Directory.systemTemp.createTemp('scan_link')).path, 'cache'));
    addTearDown(() => otherName.parent.delete(recursive: true));
    if (Platform.isWindows) {
      await Process.run('cmd', ['/c', 'mklink', '/J', otherName.path, cache.path]);
    } else {
      await otherName.create(cache.path);
    }
    final picked = await File(p.join(cache.path, 'picked.png')).writeAsBytes([5]);
    await photos.take(p.join(otherName.path, 'picked.png'));
    expect(await picked.exists(), isFalse, reason: 'Android gives the same folder under two names');

    final outside = await Directory.systemTemp.createTemp('scan_outside');
    addTearDown(() => outside.delete(recursive: true));
    final original = await File(p.join(outside.path, 'report.jpg')).writeAsBytes([4]);
    await photos.take(original.path);
    expect(await original.exists(), isTrue, reason: "a file outside the app's own temporary storage is not ours to delete");
  });

  Future<void> openCheck(WidgetTester t, ReportReading reading, String test, void Function(Map<String, String>?) done) async {
    await t.pumpWidget(
      _app(
        Builder(
          builder: (context) => TextButton(
            onPressed: () async => done(
              await ReportCheckScreen.show(
                context,
                ReportCheckScreen(photo: File('none.png'), reading: reading, testCode: test, form: _form, terms: _terms),
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await t.tap(find.text('open'));
    await t.pumpAndSettle();
    t.takeException();
  }

  testWidgets('the check screen shows what was read, and a correction wins', (t) async {
    _phone(t);
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    Map<String, String>? answers;
    await openCheck(t, _read('afb_smear', ['AFB smear 2+', 'Specimen: sputum']), 'afb_smear', (a) => answers = a);

    final list = find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable)).first;
    expect(find.text(l10n.scanFromScan), findsWidgets);
    await t.scrollUntilVisible(find.text('3+'), 150, scrollable: list);
    await t.pumpAndSettle();
    await t.tap(find.text('3+'));
    await t.pumpAndSettle();
    expect(find.text(l10n.scanChangedByYou), findsOneWidget);
    await t.scrollUntilVisible(find.text(l10n.scanNotRead), 150, scrollable: list);
    await t.tap(find.byKey(const ValueKey('scan_matches')));
    await t.pumpAndSettle();
    expect(answers, {'lab_result': 'mtb_detected', 'lab_smear_grade': '3plus', 'lab_sample_type': 'sputum'});
  });

  testWidgets('correcting Positive to Negative drops the rifampicin answer', (t) async {
    _phone(t);
    Map<String, String>? answers;
    final reading = _read('cbnaat', ['CBNAAT', 'MTB detected', 'Rif resistance not detected']);
    await openCheck(t, reading, 'cbnaat', (a) => answers = a);
    await t.tap(find.text('Negative (MTB not detected)'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('scan_matches')));
    await t.pumpAndSettle();
    expect(answers, {'lab_result': 'mtb_not_detected'});
  });

  for (final locale in const [Locale('en'), Locale('ta')]) {
    testWidgets('the scan screens fit with the largest font (${locale.languageCode})', (t) async {
      _phone(t, textScale: 2);
      final folder = Directory.systemTemp.createTempSync('scan_screen');
      addTearDown(() => folder.deleteSync(recursive: true));
      await t.pumpWidget(_app(const ScanTestScreen(), locale: locale, folder: folder));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      final l10n = await AppLocalizations.delegate.load(locale);
      await t.scrollUntilVisible(find.text(l10n.scanTestWhich), 200, scrollable: find.byType(Scrollable).first);
      await t.scrollUntilVisible(find.byKey(const ValueKey('scan_file')), 200, scrollable: find.byType(Scrollable).first);
      await t.pumpAndSettle();
      expect(t.widget<OutlinedButton>(find.byKey(const ValueKey('scan_file'))).onPressed, isNull);
      expect(t.takeException(), isNull);
    });
  }
}
