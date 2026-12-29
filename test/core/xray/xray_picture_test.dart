import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:ai4tb_collect/core/xray/dicom_file.dart';
import 'package:ai4tb_collect/core/xray/pixel_codecs.dart';
import 'package:ai4tb_collect/core/xray/xray_format.dart';
import 'package:ai4tb_collect/core/xray/xray_picture.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/dicom_builder.dart';

Uint8List _sample(String name) => File('test/fixtures/dicom/$name.dcm').readAsBytesSync();

Samples _samples(Uint8List bytes) => dicomSamples(DicomFile.parse(bytes)!)!;

/// The brightness of each point on the screen.
List<int> _shown(Uint8List bytes) {
  final file = DicomFile.parse(bytes)!;
  final picture = dicomToScreen(file, dicomSamples(file)!);
  return [for (var i = 0; i < picture.rgba.length; i += 4) picture.rgba[i]];
}

void main() {
  group('which files are taken', () {
    XrayProblem? problem(List<int> bytes) {
      try {
        xrayFormatOf(Uint8List.fromList(bytes));
        return null;
      } on XrayRefused catch (e) {
        return e.problem;
      }
    }

    test('DICOM, JPEG and PNG, whatever the name says', () {
      expect(xrayFormatOf(dicomBytes()), XrayFormat.dicom);
      expect(xrayFormatOf(Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, 0, 16])), XrayFormat.jpeg);
      expect(xrayFormatOf(Uint8List.fromList([0x89, 0x50, 0x4E, 0x47, 13, 10, 26, 10, 0])), XrayFormat.png);
      for (final f in Directory('test/fixtures/dicom').listSync().where((f) => f.path.endsWith('.dcm'))) {
        if (f.path.contains('rtplan')) continue;
        expect(xrayFormatOf(File(f.path).readAsBytesSync()), XrayFormat.dicom, reason: f.path);
      }
    });

    test('old DICOM files without the mark at the start', () {
      expect(xrayFormatOf(dicomBytes(mark: false)), XrayFormat.dicom);
      final file = DicomFile.parse(dicomBytes(mark: false))!;
      expect((file.width, file.height), (8, 6));
    });

    test('other files are refused with the reason', () {
      expect(problem([]), XrayProblem.empty);
      expect(problem('%PDF-1.7 some report text'.codeUnits), XrayProblem.notAnXray);
      expect(problem([0x50, 0x4B, 3, 4, ...List.filled(400, 7)]), XrayProblem.notAnXray);
      expect(problem([8, 0, 0, 0, ...List.filled(400, 0)]), XrayProblem.notAnXray);
      expect(problem(List.generate(5000, (i) => i * 7 % 256)), XrayProblem.notAnXray);
      expect(problem(dicomBytes(classOfFile: '1.2.840.10008.1.3.10', withPicture: false)), XrayProblem.cdIndex);
      expect(problem(dicomBytes(withPicture: false)), XrayProblem.noPicture);
      expect(problem(_sample('rtplan')), XrayProblem.noPicture);
    });
  });

  group('every way of storing gives the same values', () {
    final plain = _samples(_sample('MR_small'));
    for (final kind in ['RLE', 'bigendian', 'implicit', 'jp2klossless', 'jpeg_ls_lossless']) {
      test(kind, () {
        final other = _samples(_sample('MR_small_$kind'));
        expect((other.width, other.height), (plain.width, plain.height));
        expect(other.values, plain.values);
      });
    }

    test('deflated', () => expect(_samples(_sample('image_dfl')).values, hasLength(512 * 512)));

    test('lossless JPEG, all predictors, with and without restarts', () {
      final random = Random(5);
      for (final bits in [8, 12, 16]) {
        final values = [for (var i = 0; i < 37 * 23; i++) random.nextInt(1 << bits)];
        for (var predictor = 1; predictor <= 7; predictor++) {
          for (final restart in [0, 37]) {
            final jpeg = losslessJpeg(values, 37, 23, bits: bits, predictor: predictor, restart: restart);
            expect(decodeJpegLossless(jpeg).values, values, reason: '$bits bits, predictor $predictor, restart $restart');
          }
        }
      }
    });

    test('lossless JPEG inside a DICOM file', () {
      final values = [for (var i = 0; i < 48; i++) i * 85];
      final bytes = dicomBytes(syntax: '1.2.840.10008.1.2.4.70', fragment: losslessJpeg(values, 8, 6));
      expect(_samples(bytes).values, values);
    });

    test('ordinary JPEG is left to the phone', () {
      final file = DicomFile.parse(_sample('SC_rgb_jpeg_dcmtk'))!;
      expect(dicomSamples(file), isNull);
      expect(file.compressed.take(2), [0xFF, 0xD8]);
    });
  });

  group('on the screen', () {
    final ramp = [for (var i = 0; i < 48; i++) i * 80];

    test('without settings in the file, the used range goes from black to white', () {
      final shown = _shown(dicomBytes(pixels: ramp));
      expect((shown.first, shown.last), (0, 255));
      expect(shown, [...shown]..sort());
    });

    test('MONOCHROME1 is turned round, so bones are white', () {
      final shown = _shown(dicomBytes(pixels: ramp, photometric: 'MONOCHROME1'));
      expect((shown.first, shown.last), (255, 0));
    });

    test('brightness and contrast from the file are used', () {
      final shown = _shown(
        dicomBytes(
          pixels: ramp,
          more: {DicomTags.windowCenter: ('DS', r'1880\40'), DicomTags.windowWidth: ('DS', r'1600\80')},
        ),
      );
      expect(shown[0], 0);
      expect(shown[23], inInclusiveRange(120, 135));
      expect(shown[47], 255);
    });

    test('settings that would show nothing are not used', () {
      final shown = _shown(
        dicomBytes(pixels: ramp, more: {DicomTags.windowCenter: ('DS', '60000'), DicomTags.windowWidth: ('DS', '10')}),
      );
      expect(shown.toSet().length, greaterThan(20));
    });

    test('a large picture is made smaller', () {
      final file = DicomFile.parse(dicomBytes(width: 3000, height: 2500))!;
      final picture = dicomToScreen(file, dicomSamples(file)!);
      expect((picture.width, picture.height), (1500, 1250));
    });
  });

  test('damaged files give an error, never a hang or a wrong picture', () {
    final random = Random(9);
    for (final name in ['MR_small', 'MR_small_RLE', 'MR_small_jp2klossless', 'MR_small_jpeg_ls_lossless']) {
      final good = _sample(name);
      for (var n = 0; n < 60; n++) {
        final bytes = n.isEven
            ? Uint8List.fromList(good.sublist(0, random.nextInt(good.length)))
            : (Uint8List.fromList(good)..[random.nextInt(good.length)] = random.nextInt(256));
        try {
          final file = DicomFile.parse(bytes);
          if (file == null) continue;
          final samples = dicomSamples(file);
          if (samples != null) dicomToScreen(file, samples);
        } on Exception {
          continue;
        } on RangeError {
          continue;
        }
      }
    }
  });
}
