import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:paddle_ocr_native/paddle_ocr_native.dart';

import '../../core/scan/report_parser.dart';
import '../../core/scan/report_terms.dart';
import '../../core/scan/report_text.dart';

const reportTermsAsset = 'assets/forms/lab_report_terms_v1.json';

/// PaddleOCR, packed inside the app: works on the phone, without internet.
class PaddleReportReader implements ReportTextReader {
  final _ocr = PaddleOcr();

  @override
  String get id => 'paddle_ocr_native 0.1.1, PP-OCRv6 small';

  @override
  Future<List<TextPiece>> read(String imagePath) async {
    await _ocr.init(config: const PaddleOcrConfig.handwrittenRows());
    final run = await _ocr.recognize(imagePath);
    return [
      for (final r in run.results)
        if (r.boundingBox case final box)
          TextPiece(r.text, confidence: r.confidence, left: box.left, top: box.top, right: box.right, bottom: box.bottom),
    ];
  }

  @override
  Future<void> close() => _ocr.dispose();
}

final reportTextReaderProvider = Provider.autoDispose<ReportTextReader>((ref) {
  final reader = PaddleReportReader();
  ref.onDispose(reader.close);
  return reader;
});

final reportParserProvider = FutureProvider<ReportParser>(
  (ref) async => ReportParser(ReportTerms.parse(await rootBundle.loadString(reportTermsAsset))),
);

/// The reader needs Android 8 and a 64-bit phone; on others results are typed as before.
final reportScanSupportProvider = FutureProvider<bool>((ref) async {
  if (!Platform.isAndroid) return false;
  final info = await DeviceInfoPlugin().androidInfo;
  return info.version.sdkInt >= 26 && info.supported64BitAbis.isNotEmpty;
});

/// The tests whose report can be scanned on this phone; empty when scanning is not possible.
final scannableTestsProvider = FutureProvider<Set<String>>((ref) async {
  if (!await ref.watch(reportScanSupportProvider.future)) return const {};
  return (await ref.watch(reportParserProvider.future)).terms.tests.keys.toSet();
});
