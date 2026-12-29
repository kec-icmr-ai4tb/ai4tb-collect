import 'dart:math' as math;
import 'dart:typed_data';

/// The picture is stored in a way this app cannot read, or it is damaged. The file itself may be fine.
class PixelException implements Exception {
  const PixelException(this.message);

  final String message;

  @override
  String toString() => 'PixelException: $message';
}

/// Samples side by side (gray, or red-green-blue), row by row.
typedef Samples = ({int width, int height, int channels, Uint16List values});

/// DICOM RLE (PS3.5 Annex G): the high and low bytes of each channel are packed apart.
Uint16List decodeRle(Uint8List data, {required int pixels, required int channels, required int bytesPerSample}) {
  final view = ByteData.sublistView(data);
  final count = view.getUint32(0, Endian.little);
  if (count != channels * bytesPerSample) throw const PixelException('RLE segments do not fit the picture');
  final out = Uint16List(pixels * channels);
  for (var s = 0; s < count; s++) {
    var at = view.getUint32(4 + 4 * s, Endian.little);
    final end = s + 1 < count ? view.getUint32(8 + 4 * s, Endian.little) : data.length;
    final channel = s ~/ bytesPerSample;
    final shift = 8 * (bytesPerSample - 1 - s % bytesPerSample);
    var pixel = 0;
    while (pixel < pixels && at < end) {
      final n = data[at++];
      if (n < 128) {
        for (var i = 0; i <= n && pixel < pixels && at < end; i++) {
          out[pixel++ * channels + channel] |= data[at++] << shift;
        }
      } else if (n > 128 && at < end) {
        final value = data[at++] << shift;
        for (var i = 0; i < 257 - n && pixel < pixels; i++) {
          out[pixel++ * channels + channel] |= value;
        }
      }
    }
    if (pixel < pixels) throw const PixelException('RLE data ends early');
  }
  return out;
}

class _Huffman {
  _Huffman(List<int> counts, this._symbols) {
    var code = 0;
    var index = 0;
    for (var length = 1; length <= 16; length++) {
      _firstCode[length] = code;
      _firstIndex[length] = index;
      _count[length] = counts[length - 1];
      code = (code + counts[length - 1]) << 1;
      index += counts[length - 1];
    }
  }

  final List<int> _symbols;
  final _firstCode = Int32List(17);
  final _firstIndex = Int32List(17);
  final _count = Int32List(17);

  int read(_JpegBits bits) {
    var code = 0;
    for (var length = 1; length <= 16; length++) {
      code = code << 1 | bits.bit();
      final offset = code - _firstCode[length];
      if (offset < _count[length]) return _symbols[_firstIndex[length] + offset];
    }
    throw const PixelException('bad JPEG code');
  }
}

/// Bits of a JPEG scan: FF 00 stands for FF, any other FF starts a marker.
class _JpegBits {
  _JpegBits(this._data, this.at);

  final Uint8List _data;
  int at;
  int _byte = 0;
  int _left = 0;
  int _missing = 0;

  int bit() {
    if (_left == 0) {
      if (at >= _data.length || (_data[at] == 0xFF && (at + 1 >= _data.length || _data[at + 1] != 0))) {
        // A few bits may be missing at the very end; more means the file is cut off.
        if (++_missing > 8) throw const PixelException('JPEG data ends early');
        _byte = 0xFF;
      } else {
        _byte = _data[at];
        at += _byte == 0xFF ? 2 : 1;
      }
      _left = 8;
    }
    return _byte >> --_left & 1;
  }

  int bits(int n) {
    var value = 0;
    for (var i = 0; i < n; i++) {
      value = value << 1 | bit();
    }
    return value;
  }

  void restart() {
    _left = 0;
    while (at + 1 < _data.length && !(_data[at] == 0xFF && _data[at + 1] >= 0xD0 && _data[at + 1] <= 0xD7)) {
      at++;
    }
    at += 2;
  }
}

int _u16(Uint8List d, int at) => d[at] << 8 | d[at + 1];

/// Walks the segments of a JPEG or JPEG-LS file up to the picture data of the first scan.
({int marker, int start, int end})? _nextSegment(Uint8List d, int from) {
  var at = from;
  while (at + 3 < d.length) {
    if (d[at] != 0xFF || d[at + 1] < 0xC0 || d[at + 1] == 0xFF) {
      at++;
      continue;
    }
    final marker = d[at + 1];
    if (marker == 0xD8 || (marker >= 0xD0 && marker <= 0xD7)) {
      at += 2;
      continue;
    }
    if (marker == 0xD9) return null;
    final end = at + 2 + _u16(d, at + 2);
    if (end > d.length) return null;
    return (marker: marker, start: at + 4, end: end);
  }
  return null;
}

/// Lossless JPEG (ITU-T T.81 process 14), the usual compression of digital X-rays.
Samples decodeJpegLossless(Uint8List d) {
  final tables = <int, _Huffman>{};
  var precision = 0, height = 0, width = 0, interval = 0;
  var ids = const <int>[];
  var at = 0;
  while (true) {
    final segment = _nextSegment(d, at);
    if (segment == null) throw const PixelException('no picture in the JPEG data');
    final (:marker, :start, :end) = segment;
    at = end;
    switch (marker) {
      case 0xC3:
        precision = d[start];
        height = _u16(d, start + 1);
        width = _u16(d, start + 3);
        ids = [for (var i = 0; i < d[start + 5]; i++) d[start + 6 + 3 * i]];
        for (var i = 0; i < ids.length; i++) {
          if (d[start + 7 + 3 * i] != 0x11) throw const PixelException('JPEG channels of different sizes');
        }
      case >= 0xC0 && <= 0xCF when marker != 0xC4 && marker != 0xC8 && marker != 0xCC:
        throw const PixelException('not a lossless JPEG');
      case 0xC4:
        for (var p = start; p < end;) {
          final id = d[p] & 15;
          final counts = d.sublist(p + 1, p + 17);
          final total = counts.fold(0, (a, b) => a + b);
          tables[id] = _Huffman(counts, d.sublist(p + 17, p + 17 + total));
          p += 17 + total;
        }
      case 0xDD:
        interval = _u16(d, start);
      case 0xDA:
        if (width == 0 || height == 0) throw const PixelException('JPEG without a size');
        final n = d[start];
        if (n != ids.length) throw const PixelException('JPEG channels stored apart');
        final scan = [for (var i = 0; i < n; i++) tables[d[start + 2 + 2 * i] >> 4] ?? (throw const PixelException('JPEG table missing'))];
        final predictor = d[start + 1 + 2 * n];
        final shift = d[start + 3 + 2 * n] & 15;
        return (
          width: width,
          height: height,
          channels: n,
          values: _losslessScan(_JpegBits(d, end), scan, width, height, predictor, shift, 1 << (precision - shift - 1), interval),
        );
    }
  }
}

Uint16List _losslessScan(
  _JpegBits bits,
  List<_Huffman> tables,
  int width,
  int height,
  int predictor,
  int shift,
  int middle,
  int interval,
) {
  final n = tables.length;
  final row = width * n;
  final out = Uint16List(row * height);
  var untilRestart = interval;
  var firstRow = true;
  var fresh = true;
  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      if (interval > 0 && untilRestart == 0) {
        bits.restart();
        untilRestart = interval;
        firstRow = fresh = true;
      }
      for (var c = 0; c < n; c++) {
        final at = y * row + x * n + c;
        final int guess;
        if (fresh) {
          guess = middle;
        } else if (firstRow) {
          guess = out[at - n];
        } else if (x == 0) {
          guess = out[at - row];
        } else {
          final a = out[at - n], b = out[at - row], ab = out[at - row - n];
          guess = switch (predictor) {
            1 => a,
            2 => b,
            3 => ab,
            4 => a + b - ab,
            5 => a + ((b - ab) >> 1),
            6 => b + ((a - ab) >> 1),
            7 => (a + b) >> 1,
            _ => 0,
          };
        }
        final size = tables[c].read(bits);
        var difference = 0;
        if (size == 16) {
          difference = 32768;
        } else if (size > 0) {
          difference = bits.bits(size);
          if (difference < 1 << (size - 1)) difference -= (1 << size) - 1;
        }
        out[at] = guess + difference;
      }
      fresh = false;
      untilRestart--;
    }
    // After a restart in the middle of a row, "above" only counts from the next row on.
    firstRow = false;
  }
  if (shift > 0) {
    for (var i = 0; i < out.length; i++) {
      out[i] = out[i] << shift;
    }
  }
  return out;
}

/// Bits of a JPEG-LS scan: after FF only seven bits of the next byte count.
class _LsBits {
  _LsBits(this._data, this._at);

  final Uint8List _data;
  int _at;
  int _byte = 0;
  int _left = 0;
  int _missing = 0;

  int bit() {
    if (_left == 0) {
      final afterFf = _byte == 0xFF;
      if (_at >= _data.length || (afterFf && _data[_at] > 0x7F)) {
        if (++_missing > 8) throw const PixelException('JPEG-LS data ends early');
        _byte = 0;
      } else {
        _byte = _data[_at++];
      }
      _left = afterFf ? 7 : 8;
    }
    return _byte >> --_left & 1;
  }

  int bits(int n) {
    var value = 0;
    for (var i = 0; i < n; i++) {
      value = value << 1 | bit();
    }
    return value;
  }
}

/// JPEG-LS (ITU-T T.87), lossless or nearly so.
Samples decodeJpegLs(Uint8List d) {
  var precision = 0, height = 0, width = 0, channels = 0;
  var preset = const [0, 0, 0, 0, 0];
  Uint16List? out;
  var done = 0;
  var at = 0;
  while (true) {
    final segment = _nextSegment(d, at);
    if (segment == null) throw const PixelException('no picture in the JPEG-LS data');
    final (:marker, :start, :end) = segment;
    at = end;
    switch (marker) {
      case 0xF7:
        precision = d[start];
        height = _u16(d, start + 1);
        width = _u16(d, start + 3);
        channels = d[start + 5];
        out = Uint16List(width * height * channels);
      case 0xF8:
        if (d[start] != 1) throw const PixelException('JPEG-LS with a colour table');
        preset = [for (var i = 0; i < 5; i++) _u16(d, start + 1 + 2 * i)];
      case 0xDA:
        if (out == null) throw const PixelException('JPEG-LS without a size');
        final n = d[start];
        final near = d[start + 1 + 2 * n];
        final interleave = d[start + 2 + 2 * n];
        if (interleave > 1 && channels > 1) throw const PixelException('JPEG-LS with mixed channels');
        _LsScan(_LsBits(d, end), precision, near, preset).read(out, width, height, channels, [for (var i = 0; i < n; i++) done + i]);
        done += n;
        if (done >= channels) return (width: width, height: height, channels: channels, values: out);
    }
  }
}

class _LsScan {
  _LsScan(this._bits, int precision, this._near, List<int> preset)
    : _max = preset[0] > 0 ? preset[0] : (1 << precision) - 1,
      _reset = preset[4] > 0 ? preset[4] : 64 {
    int clamp(int value, int low) => value > _max || value < low ? low : value;
    if (_max >= 128) {
      final f = (math.min(_max, 4095) + 128) >> 8;
      _t1 = clamp(f + 2 + 3 * _near, _near + 1);
      _t2 = clamp(4 * f + 3 + 5 * _near, _t1);
      _t3 = clamp(17 * f + 4 + 7 * _near, _t2);
    } else {
      final f = 256 ~/ (_max + 1);
      _t1 = clamp(math.max(2, 3 ~/ f + 3 * _near), _near + 1);
      _t2 = clamp(math.max(3, 7 ~/ f + 5 * _near), _t1);
      _t3 = clamp(math.max(4, 21 ~/ f + 7 * _near), _t2);
    }
    if (preset[1] > 0) _t1 = preset[1];
    if (preset[2] > 0) _t2 = preset[2];
    if (preset[3] > 0) _t3 = preset[3];
    _step = 2 * _near + 1;
    _range = (_max + 2 * _near) ~/ _step + 1;
    _errorBits = (_range - 1).bitLength;
    final bpp = math.max(2, _max.bitLength);
    _limit = 2 * (bpp + math.max(8, bpp));
    _a.fillRange(0, 367, math.max(2, (_range + 32) ~/ 64));
    _n.fillRange(0, 367, 1);
  }

  static const _runBits = [
    0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3, //
    4, 4, 5, 5, 6, 6, 7, 7, 8, 9, 10, 11, 12, 13, 14, 15,
  ];

  final _LsBits _bits;
  final int _near;
  final int _max;
  final int _reset;
  late int _t1, _t2, _t3;
  late final int _step, _range, _errorBits, _limit;

  /// The running statistics of the 365 surroundings, and of the two ways a run can end.
  final _a = Int32List(367);
  final _b = Int32List(367);
  final _c = Int32List(367);
  final _n = Int32List(367);

  void read(Uint16List out, int width, int height, int channels, List<int> mine) {
    final above = [for (final _ in mine) Int32List(width + 2)];
    final current = [for (final _ in mine) Int32List(width + 2)];
    final run = Int32List(mine.length);
    for (var y = 0; y < height; y++) {
      for (final (i, channel) in mine.indexed) {
        final up = above[i];
        final line = current[i];
        up[width + 1] = up[width];
        line[0] = up[1];
        run[i] = _line(line, up, width, run[i]);
        for (var x = 0; x < width; x++) {
          out[(y * width + x) * channels + channel] = line[x + 1];
        }
        above[i] = line;
        current[i] = up;
      }
    }
  }

  int _quantize(int d) {
    if (d <= -_t3) return -4;
    if (d <= -_t2) return -3;
    if (d <= -_t1) return -2;
    if (d < -_near) return -1;
    if (d <= _near) return 0;
    if (d < _t1) return 1;
    if (d < _t2) return 2;
    return d < _t3 ? 3 : 4;
  }

  int _golomb(int k, int limit) {
    var zeros = 0;
    while (_bits.bit() == 0) {
      if (++zeros > limit) throw const PixelException('bad JPEG-LS code');
    }
    return zeros < limit - _errorBits - 1 ? zeros << k | _bits.bits(k) : _bits.bits(_errorBits) + 1;
  }

  int _restore(int guess, int error) {
    var value = guess + error * _step;
    if (value < -_near) {
      value += _range * _step;
    } else if (value > _max + _near) {
      value -= _range * _step;
    }
    return value.clamp(0, _max);
  }

  int _line(Int32List line, Int32List up, int width, int run) {
    var x = 1;
    while (x <= width) {
      final a = line[x - 1], b = up[x], c = up[x - 1], d = up[x + 1];
      final context = 81 * _quantize(d - b) + 9 * _quantize(b - c) + _quantize(c - a);
      if (context != 0) {
        line[x++] = _regular(context, a, b, c);
        continue;
      }
      while (x <= width && _bits.bit() == 1) {
        final length = 1 << _runBits[run];
        final last = math.min(width, x + length - 1);
        if (last == x + length - 1 && run < 31) run++;
        line.fillRange(x, last + 1, a);
        x = last + 1;
      }
      if (x > width) break;
      final rest = _bits.bits(_runBits[run]);
      if (x + rest > width) throw const PixelException('bad JPEG-LS run');
      line.fillRange(x, x + rest, a);
      x += rest;
      line[x] = _runEnd(a, up[x], run);
      x++;
      if (run > 0) run--;
    }
    return run;
  }

  int _regular(int context, int a, int b, int c) {
    final sign = context < 0 ? -1 : 1;
    final q = context.abs();
    var guess = c >= math.max(a, b)
        ? math.min(a, b)
        : c <= math.min(a, b)
        ? math.max(a, b)
        : a + b - c;
    guess = (guess + sign * _c[q]).clamp(0, _max);
    var k = 0;
    while (_n[q] << k < _a[q]) {
      k++;
    }
    final mapped = _golomb(k, _limit);
    final int error;
    if (_near == 0 && k == 0 && 2 * _b[q] <= -_n[q]) {
      error = mapped.isOdd ? mapped >> 1 : -(mapped >> 1) - 1;
    } else {
      error = mapped.isOdd ? -((mapped + 1) >> 1) : mapped >> 1;
    }
    _b[q] += error * _step;
    _a[q] += error.abs();
    if (_n[q] == _reset) {
      _a[q] >>= 1;
      _b[q] >>= 1;
      _n[q] >>= 1;
    }
    final n = ++_n[q];
    if (_b[q] <= -n) {
      _b[q] = math.max(_b[q] + n, 1 - n);
      if (_c[q] > -128) _c[q]--;
    } else if (_b[q] > 0) {
      _b[q] = math.min(_b[q] - n, 0);
      if (_c[q] < 127) _c[q]++;
    }
    return _restore(guess, sign * error);
  }

  int _runEnd(int a, int b, int run) {
    final same = (a - b).abs() <= _near ? 1 : 0;
    final q = 365 + same;
    final total = _a[q] + (same == 1 ? _n[q] >> 1 : 0);
    var k = 0;
    while (_n[q] << k < total) {
      k++;
    }
    final mapped = _golomb(k, _limit - _runBits[run] - 1);
    final folded = mapped + same;
    final size = (folded + 1) >> 1;
    // For these two, _b counts the negative errors.
    final negative = (k != 0 || 2 * _b[q] >= _n[q]) == folded.isOdd;
    final error = negative ? -size : size;
    if (error < 0) _b[q]++;
    _a[q] += (mapped + 1 - same) >> 1;
    if (_n[q] == _reset) {
      _a[q] >>= 1;
      _b[q] >>= 1;
      _n[q] >>= 1;
    }
    _n[q]++;
    return _restore(same == 1 ? a : b, same == 0 && a > b ? -error : error);
  }
}
