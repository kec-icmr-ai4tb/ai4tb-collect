import 'dart:convert';
import 'dart:io';

import 'package:ai4tb_collect/core/scan/report_parser.dart';
import 'package:ai4tb_collect/core/scan/report_terms.dart';
import 'package:ai4tb_collect/core/scan/report_text.dart';
import 'package:ai4tb_collect/features/scan/paddle_report_reader.dart';
import 'package:ai4tb_collect/features/scan/report_photo.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Reads a folder of report pictures with the real reader and writes what it understood. For an
/// emulator, not for the project phone (it replaces the installed app):
///
///   flutter build apk --debug --target-platform android-x64 -t tool/scan/read_reports.dart
///   adb install -r build/app/outputs/flutter-apk/app-debug.apk
///   adb shell am start -n icmr.ai4tb.app/.MainActivity        (once first: the app makes the folder)
///   adb push my_folder/. /sdcard/Android/data/icmr.ai4tb.app/files/reports/
///   adb shell am force-stop icmr.ai4tb.app
///   adb shell am start -n icmr.ai4tb.app/.MainActivity
///   adb logcat                                                (wait for "READ_REPORTS done")
///   adb pull /sdcard/Android/data/icmr.ai4tb.app/files/reports/results.json
///
/// File names start with the test's code: `afb_smear-01.jpg`, `cbnaat-02.png`.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SizedBox());
  final folder = Directory(p.join((await getExternalStorageDirectory())!.path, 'reports'));
  await folder.create(recursive: true);
  final results = <Map<String, Object?>>[];
  final out = File(p.join(folder.path, 'results.json'));
  final reader = PaddleReportReader();
  try {
    final parser = ReportParser(ReportTerms.parse(await rootBundle.loadString(reportTermsAsset)));
    final photos = ReportPhotos(Directory(p.join((await getTemporaryDirectory()).path, 'read_reports')));
    final files = [
      await for (final f in folder.list())
        if (f is File && const {'.jpg', '.jpeg', '.png'}.contains(p.extension(f.path).toLowerCase())) f,
    ]..sort((a, b) => a.path.compareTo(b.path));
    for (final f in files) {
      final watch = Stopwatch()..start();
      final photo = await decodePhoto(f);
      final page = await photos.save(photo);
      final size = '${photo.width}x${photo.height}';
      photo.dispose();
      final prepared = watch.elapsedMilliseconds;
      final pieces = await reader.read(page.path);
      final reading = parser.parse(
        pieces,
        testCode: p.basename(f.path).split('-').first,
        today: DateTime.now(),
        minDate: DateTime(2020),
      );
      results.add({
        'file': p.basename(f.path),
        'size': size,
        'prepareMs': prepared,
        'readMs': watch.elapsedMilliseconds - prepared,
        'fields': {for (final e in reading.fields.entries) e.key.name: '${e.value}'},
        'notices': [for (final n in reading.notices) n.name],
        'text': [
          for (final line in groupLines(pieces))
            line.map((t) => '${t.text} [${(t.confidence * 100).round()}]').join(' | '),
        ],
      });
    }
    await photos.clear();
  } catch (e, s) {
    results.add({'error': '$e', 'stack': '$s'});
  }
  await out.writeAsString(const JsonEncoder.withIndent(' ').convert(results));
  debugPrint('READ_REPORTS done: ${results.length}');
}
