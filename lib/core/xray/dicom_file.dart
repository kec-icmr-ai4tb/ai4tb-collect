import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'pixel_codecs.dart';

abstract final class DicomTags {
  static const classOfFile = 0x00020002;
  static const transferSyntax = 0x00020010;
  static const samplesPerPixel = 0x00280002;
  static const photometric = 0x00280004;
  static const planar = 0x00280006;
  static const frames = 0x00280008;
  static const rows = 0x00280010;
  static const columns = 0x00280011;
  static const bitsAllocated = 0x00280100;
  static const bitsStored = 0x00280101;
  static const highBit = 0x00280102;
  static const signed = 0x00280103;
  static const padding = 0x00280120;
  static const windowCenter = 0x00281050;
  static const windowWidth = 0x00281051;
  static const intercept = 0x00281052;
  static const slope = 0x00281053;
  static const windowFunction = 0x00281056;
  static const voiLut = 0x00283010;
  static const lutDescriptor = 0x00283002;
  static const lutData = 0x00283006;
  static const pixels = 0x7FE00010;

  /// Only these are kept, so the patient's name and other details never leave the file.
  static const wanted = {
    classOfFile, transferSyntax, samplesPerPixel, photometric, planar, frames, rows, columns, bitsAllocated, //
    bitsStored, highBit, signed, padding, windowCenter, windowWidth, intercept, slope, windowFunction, voiLut,
    lutDescriptor, lutData, pixels,
  };
}

abstract final class TransferSyntax {
  static const implicitLittle = '1.2.840.10008.1.2';
  static const explicitLittle = '1.2.840.10008.1.2.1';
  static const deflated = '1.2.840.10008.1.2.1.99';
  static const explicitBig = '1.2.840.10008.1.2.2';
  static const rle = '1.2.840.10008.1.2.5';
  static const jpegBaseline = '1.2.840.10008.1.2.4.50';
  static const jpegExtended = '1.2.840.10008.1.2.4.51';
  static const jpegLossless = {'1.2.840.10008.1.2.4.57', '1.2.840.10008.1.2.4.70'};
  static const jpegLs = {'1.2.840.10008.1.2.4.80', '1.2.840.10008.1.2.4.81'};
  static const jpeg2000 = {'1.2.840.10008.1.2.4.90', '1.2.840.10008.1.2.4.91'};
}

/// The index file of an X-ray CD ("DICOMDIR").
const _indexClass = '1.2.840.10008.1.3.10';

/// The parts of a DICOM file needed to show its picture (PS3.5 and PS3.10). Reads only; the file is
/// never written.
class DicomFile {
  DicomFile._(this.syntax, this._big, this._values, this._fragments);

  /// Null when [bytes] is not a DICOM file. A damaged one is returned as far as it could be read.
  static DicomFile? parse(Uint8List bytes) {
    final marked = hasDicomMark(bytes);
    if (!marked && !_startsLikeDicom(bytes)) return null;
    final reader = _Reader(bytes, marked ? 132 : 0);
    var syntax = '';
    try {
      reader.readGroup2();
      syntax = reader.text(DicomTags.transferSyntax) ?? '';
      if (syntax == TransferSyntax.deflated) {
        final rest = ZLibDecoder(raw: true).convert(Uint8List.sublistView(bytes, reader.at));
        reader.continueWith(rest is Uint8List ? rest : Uint8List.fromList(rest));
      }
      reader.big = syntax == TransferSyntax.explicitBig;
      reader.explicit = syntax.isEmpty ? reader.looksExplicit : syntax != TransferSyntax.implicitLittle;
      reader.readAll();
    } on Exception {
      // Cut off or damaged: what was read so far decides.
    } on RangeError {
      // The same.
    }
    if (!marked && !reader.values.containsKey(DicomTags.rows)) return null;
    return DicomFile._(syntax, reader.big, reader.values, reader.fragments);
  }

  static bool hasDicomMark(Uint8List bytes) =>
      bytes.length >= 132 && String.fromCharCodes(bytes, 128, 132) == 'DICM';

  /// Old files start with their first element straight away: group 0002 or 0008.
  static bool _startsLikeDicom(Uint8List b) =>
      b.length > 16 && (b[0] == 2 || b[0] == 8) && b[1] == 0 && b[3] == 0;

  final String syntax;
  final bool _big;
  final Map<int, Uint8List> _values;
  final List<Uint8List>? _fragments;

  bool get isIndex => text(DicomTags.classOfFile) == _indexClass;

  bool get hasPicture =>
      _values.containsKey(DicomTags.pixels) || _fragments != null || (width > 0 && height > 0);

  int get width => number(DicomTags.columns) ?? 0;
  int get height => number(DicomTags.rows) ?? 0;
  int get channels => number(DicomTags.samplesPerPixel) ?? 1;
  int get bitsAllocated => number(DicomTags.bitsAllocated) ?? 16;
  int get bitsStored => number(DicomTags.bitsStored) ?? bitsAllocated;
  int get highBit => number(DicomTags.highBit) ?? bitsStored - 1;
  bool get isSigned => number(DicomTags.signed) == 1;
  int get frames => int.tryParse(text(DicomTags.frames) ?? '') ?? 1;
  String get photometric => text(DicomTags.photometric) ?? 'MONOCHROME2';

  Uint8List? raw(int tag) => _values[tag];

  int? number(int tag) {
    final v = _values[tag];
    if (v == null || v.length < 2) return null;
    return ByteData.sublistView(v).getUint16(0, _big && tag >> 16 != 2 ? Endian.big : Endian.little);
  }

  String? text(int tag) => _textOf(_values[tag]);

  /// The first of the values, for example of several window settings.
  double? decimal(int tag) => double.tryParse(text(tag)?.split(r'\').first.trim() ?? '');

  /// The numbers of a value that holds many, such as a look-up table.
  Uint16List? numbers(int tag) {
    final v = _values[tag];
    if (v == null) return null;
    final view = ByteData.sublistView(v);
    return Uint16List.fromList([
      for (var i = 0; i + 1 < v.length; i += 2) view.getUint16(i, _big ? Endian.big : Endian.little),
    ]);
  }

  /// The compressed data of the first picture.
  Uint8List get compressed {
    final parts = _fragments;
    if (parts == null || parts.length < 2) throw const PixelException('no compressed picture');
    var last = parts.length;
    if (frames > 1) {
      final offsets = parts.first.length >= 8 ? ByteData.sublistView(parts.first).getUint32(4, Endian.little) : 0;
      var size = 0;
      last = 2;
      while (offsets > 0 && last < parts.length && (size += parts[last - 1].length + 8) < offsets) {
        last++;
      }
    }
    if (last == 2) return parts[1];
    final all = BytesBuilder(copy: false);
    for (var i = 1; i < last; i++) {
      all.add(parts[i]);
    }
    return all.takeBytes();
  }

  /// The samples of the first picture when it is stored without compression.
  Samples get plain {
    final data = _values[DicomTags.pixels];
    if (data == null) throw const PixelException('no picture data');
    final count = width * height * channels;
    if (count == 0) throw const PixelException('no picture size');
    if (bitsAllocated != 8 && bitsAllocated != 16) throw PixelException('$bitsAllocated bits per sample');
    if (data.length < count * bitsAllocated ~/ 8) throw const PixelException('the picture is cut off');
    final values = Uint16List(count);
    final view = ByteData.sublistView(data);
    final endian = _big ? Endian.big : Endian.little;
    final apart = channels > 1 && number(DicomTags.planar) == 1;
    final size = width * height;
    for (var i = 0; i < count; i++) {
      final value = bitsAllocated == 8 ? data[i] : view.getUint16(2 * i, endian);
      values[apart ? (i % size) * channels + i ~/ size : i] = value;
    }
    return (width: width, height: height, channels: channels, values: values);
  }
}

String? _textOf(Uint8List? v) => v == null ? null : latin1.decode(v).replaceAll('\u0000', '').trim();

class _Reader {
  _Reader(this._d, this.at) : _view = ByteData.sublistView(_d);

  static const _open = 0xFFFFFFFF;
  static const _item = 0xFFFEE000;
  static const _itemEnd = 0xFFFEE00D;
  static const _listEnd = 0xFFFEE0DD;
  static const _longTypes = {'OB', 'OW', 'OF', 'OD', 'OL', 'OV', 'SQ', 'UC', 'UR', 'UT', 'UN', 'SV', 'UV'};

  Uint8List _d;
  ByteData _view;
  int at;
  bool big = false;
  bool explicit = true;
  final values = <int, Uint8List>{};
  List<Uint8List>? fragments;

  String? text(int tag) => _textOf(values[tag]);

  Endian get _endian => big ? Endian.big : Endian.little;

  int _u16(int o) => _view.getUint16(o, _endian);

  int _u32(int o) => _view.getUint32(o, _endian);

  int _tag(int o) => _u16(o) << 16 | _u16(o + 2);

  bool get looksExplicit => at + 6 <= _d.length && RegExp(r'^[A-Z]{2}$').hasMatch(String.fromCharCodes(_d, at + 4, at + 6));

  void continueWith(Uint8List rest) {
    _d = rest;
    _view = ByteData.sublistView(rest);
    at = 0;
  }

  /// The file's own header, always written the same way.
  void readGroup2() {
    explicit = at + 8 <= _d.length && _u16(at) == 2 ? looksExplicit : true;
    while (at + 8 <= _d.length && _u16(at) == 2) {
      _element(keep: true);
    }
  }

  void readAll() {
    while (at + 8 <= _d.length && fragments == null && !values.containsKey(DicomTags.pixels)) {
      _element(keep: true);
    }
  }

  ({int tag, String type, int length}) _header() {
    final tag = _tag(at);
    if (tag >> 16 == 0xFFFE) {
      final length = _u32(at + 4);
      at += 8;
      return (tag: tag, type: '', length: length);
    }
    if (!explicit) {
      final length = _u32(at + 4);
      at += 8;
      return (tag: tag, type: '', length: length);
    }
    final type = String.fromCharCodes(_d, at + 4, at + 6);
    if (_longTypes.contains(type)) {
      final length = _u32(at + 8);
      at += 12;
      return (tag: tag, type: type, length: length);
    }
    final length = _u16(at + 6);
    at += 8;
    return (tag: tag, type: type, length: length);
  }

  int _element({required bool keep}) {
    final (:tag, :type, :length) = _header();
    if (tag == DicomTags.pixels && length == _open) {
      keep ? _readFragments() : _skipItems();
      return tag;
    }
    if (tag == DicomTags.voiLut && keep) {
      _firstItem(length);
      return tag;
    }
    if (length == _open) {
      // Unknown elements of open length are always written the implicit way (PS3.5 6.2.2).
      final before = explicit;
      if (type == 'UN') explicit = false;
      _skipItems();
      explicit = before;
      return tag;
    }
    final end = at + length;
    if (keep && DicomTags.wanted.contains(tag)) {
      // A picture that is cut off is kept as far as it goes.
      values[tag] = Uint8List.sublistView(_d, at, end > _d.length ? _d.length : end);
    }
    at = end;
    return tag;
  }

  /// Reads the first look-up table of a list, and skips the others.
  void _firstItem(int length) {
    final end = length == _open ? null : at + length;
    if (length != 0) {
      final item = _header();
      if (item.tag == _item) {
        final itemEnd = item.length == _open ? null : at + item.length;
        while (at + 8 <= _d.length && (itemEnd == null || at < itemEnd)) {
          if (_element(keep: true) == _itemEnd) break;
        }
        if (itemEnd != null) at = itemEnd;
        if (end == null) _skipItems();
      }
    }
    if (end != null) at = end;
  }

  void _skipItems() {
    while (at + 8 <= _d.length) {
      final item = _header();
      if (item.tag == _listEnd) return;
      if (item.length != _open) {
        at += item.length;
        continue;
      }
      while (at + 8 <= _d.length && _element(keep: false) != _itemEnd) {}
    }
  }

  void _readFragments() {
    final parts = <Uint8List>[];
    while (at + 8 <= _d.length) {
      final item = _header();
      if (item.tag != _item) break;
      final end = at + item.length;
      parts.add(Uint8List.sublistView(_d, at, end > _d.length ? _d.length : end));
      at = end;
    }
    fragments = parts;
  }
}
