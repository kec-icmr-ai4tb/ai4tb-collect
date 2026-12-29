import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'dicom_file.dart';

/// The kinds of X-ray file the app takes. Told apart by what is in the file, never by its name.
enum XrayFormat {
  dicom('dcm'),
  jpeg('jpg'),
  png('png');

  const XrayFormat(this.extension);

  final String extension;
}

/// Why a picked file is not taken.
enum XrayProblem {
  /// Not DICOM, JPEG or PNG.
  notAnXray,

  /// The index file of an X-ray CD ("DICOMDIR").
  cdIndex,

  /// A DICOM file without a picture, such as a report.
  noPicture,

  empty,
}

class XrayRefused implements Exception {
  const XrayRefused(this.problem);

  final XrayProblem problem;

  @override
  String toString() => 'XrayRefused: ${problem.name}';
}

/// What kind of X-ray [bytes] holds. Throws [XrayRefused] when it is none.
XrayFormat xrayFormatOf(Uint8List bytes) {
  if (bytes.isEmpty) throw const XrayRefused(XrayProblem.empty);
  bool starts(List<int> mark) {
    if (bytes.length < mark.length) return false;
    for (var i = 0; i < mark.length; i++) {
      if (bytes[i] != mark[i]) return false;
    }
    return true;
  }

  if (starts(const [0xFF, 0xD8, 0xFF])) return XrayFormat.jpeg;
  if (starts(const [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A])) return XrayFormat.png;
  final dicom = DicomFile.parse(bytes);
  if (dicom == null) throw const XrayRefused(XrayProblem.notAnXray);
  if (dicom.isIndex) throw const XrayRefused(XrayProblem.cdIndex);
  if (!dicom.hasPicture) throw const XrayRefused(XrayProblem.noPicture);
  return XrayFormat.dicom;
}

Future<XrayFormat> xrayFormatOfFile(File file) {
  final path = file.path;
  return Isolate.run(() => xrayFormatOf(File(path).readAsBytesSync()));
}
