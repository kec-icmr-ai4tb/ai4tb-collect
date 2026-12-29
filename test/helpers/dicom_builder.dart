import 'dart:convert';
import 'dart:typed_data';

import 'package:ai4tb_collect/core/xray/dicom_file.dart';

/// A small DICOM file (explicit, little-endian) for tests.
Uint8List dicomBytes({
  int width = 8,
  int height = 6,
  List<int>? pixels,
  int bitsStored = 12,
  String photometric = 'MONOCHROME2',
  String? classOfFile,
  Map<int, (String, Object)> more = const {},
  bool withPicture = true,
  bool mark = true,
  String syntax = TransferSyntax.explicitLittle,
  Uint8List? fragment,
}) {
  final out = BytesBuilder();
  void u16(int v) => out.add([v & 255, v >> 8 & 255]);
  void u32(int v) => out.add([v & 255, v >> 8 & 255, v >> 16 & 255, v >> 24 & 255]);
  void element(int tag, String type, Object value) {
    var data = switch (value) {
      String s => latin1.encode(s),
      int n => [n & 255, n >> 8],
      List<int> l => l,
      _ => throw ArgumentError.value(value),
    };
    if (data.length.isOdd) data = [...data, type == 'UI' ? 0 : 32];
    u16(tag >> 16);
    u16(tag & 0xFFFF);
    out.add(latin1.encode(type));
    if (const {'OW', 'OB', 'SQ', 'UN'}.contains(type)) {
      u16(0);
      u32(data.length);
    } else {
      u16(data.length);
    }
    out.add(data);
  }

  if (mark) {
    out.add(List.filled(128, 0));
    out.add(latin1.encode('DICM'));
    element(DicomTags.classOfFile, 'UI', classOfFile ?? '1.2.840.10008.5.1.4.1.1.1.1');
    element(DicomTags.transferSyntax, 'UI', syntax);
  }
  final elements = <int, (String, Object)>{
    0x00080060: ('CS', 'DX'),
    0x00100010: ('PN', 'Sample^Patient'),
    if (withPicture) ...{
      DicomTags.samplesPerPixel: ('US', 1),
      DicomTags.photometric: ('CS', photometric),
      DicomTags.rows: ('US', height),
      DicomTags.columns: ('US', width),
      DicomTags.bitsAllocated: ('US', 16),
      DicomTags.bitsStored: ('US', bitsStored),
      DicomTags.highBit: ('US', bitsStored - 1),
      DicomTags.signed: ('US', 0),
    },
    ...more,
  };
  for (final tag in elements.keys.toList()..sort()) {
    element(tag, elements[tag]!.$1, elements[tag]!.$2);
  }
  if (fragment != null) {
    u16(0x7FE0);
    u16(0x0010);
    out.add(latin1.encode('OB'));
    u16(0);
    u32(0xFFFFFFFF);
    for (final part in [Uint8List(0), fragment]) {
      u16(0xFFFE);
      u16(0xE000);
      u32(part.length + part.length % 2);
      out.add(part);
      if (part.length.isOdd) out.addByte(0);
    }
    u16(0xFFFE);
    u16(0xE0DD);
    u32(0);
  } else if (withPicture) {
    final values = pixels ?? List.generate(width * height, (i) => i * 80 % 4096);
    element(DicomTags.pixels, 'OW', [for (final v in values) ...[v & 255, v >> 8]]);
  }
  return out.toBytes();
}

/// Lossless JPEG with one channel, to check the decoder against.
Uint8List losslessJpeg(List<int> values, int width, int height, {int bits = 12, int predictor = 1, int restart = 0}) {
  final out = BytesBuilder()..add([0xFF, 0xD8]);
  void segment(int marker, List<int> data) => out
    ..add([0xFF, marker, (data.length + 2) >> 8, (data.length + 2) & 255])
    ..add(data);
  segment(0xC3, [bits, height >> 8, height & 255, width >> 8, width & 255, 1, 1, 0x11, 0]);
  // Every length category gets a code of five bits.
  segment(0xC4, [0, for (var i = 1; i <= 16; i++) i == 5 ? 17 : 0, for (var i = 0; i <= 16; i++) i]);
  if (restart > 0) segment(0xDD, [restart >> 8, restart & 255]);
  segment(0xDA, [1, 1, 0, predictor, 0, 0]);

  var hold = 0, held = 0;
  void put(int value, int count) {
    for (var i = count - 1; i >= 0; i--) {
      hold = hold << 1 | (value >> i & 1);
      if (++held == 8) {
        out.addByte(hold);
        if (hold == 0xFF) out.addByte(0);
        hold = held = 0;
      }
    }
  }

  void fill() {
    while (held > 0) {
      put(1, 1);
    }
  }

  var restarts = 0;
  var fresh = true, firstRow = true;
  for (var i = 0; i < values.length; i++) {
    if (restart > 0 && i > 0 && i % restart == 0) {
      fill();
      out.add([0xFF, 0xD0 + restarts++ % 8]);
      fresh = firstRow = true;
    }
    final x = i % width;
    if (x == 0 && !fresh) firstRow = false;
    int at(int back) => values[i - back];
    final guess = fresh
        ? 1 << (bits - 1)
        : firstRow
        ? at(1)
        : x == 0
        ? at(width)
        : switch (predictor) {
            1 => at(1),
            2 => at(width),
            3 => at(width + 1),
            4 => at(1) + at(width) - at(width + 1),
            5 => at(1) + ((at(width) - at(width + 1)) >> 1),
            6 => at(width) + ((at(1) - at(width + 1)) >> 1),
            _ => (at(1) + at(width)) >> 1,
          };
    fresh = false;
    final difference = (values[i] - guess).toSigned(16);
    final size = difference == -32768 ? 16 : difference.abs().bitLength;
    put(size, 5);
    if (size < 16) put(difference < 0 ? difference + (1 << size) - 1 : difference, size);
  }
  fill();
  out.add([0xFF, 0xD9]);
  return out.toBytes();
}
