import 'dart:math' as math;
import 'dart:typed_data';

import 'package:j2k/j2k.dart';

import 'dicom_file.dart';
import 'pixel_codecs.dart';

/// A picture ready for the screen: red, green, blue and alpha for each point.
typedef ScreenPicture = ({int width, int height, Uint8List rgba});

/// Larger pictures are made smaller for the screen. The saved file keeps its full size.
const previewLongestSide = 2400;

/// Files above this many points are not shown (a chest X-ray has about 10 million).
const _mostPixels = 64 * 1000 * 1000;

/// The samples of the first picture in [file], or null when it is an ordinary JPEG for the phone's decoder.
Samples? dicomSamples(DicomFile file) {
  if (file.width * file.height > _mostPixels) throw const PixelException('the picture is too large');
  final syntax = file.syntax;
  if (syntax == TransferSyntax.jpegBaseline || syntax == TransferSyntax.jpegExtended) return null;
  if (syntax == TransferSyntax.rle) {
    final pixels = file.width * file.height;
    return (
      width: file.width,
      height: file.height,
      channels: file.channels,
      values: decodeRle(
        file.compressed,
        pixels: pixels,
        channels: file.channels,
        bytesPerSample: file.bitsAllocated ~/ 8,
      ),
    );
  }
  if (TransferSyntax.jpegLossless.contains(syntax)) return decodeJpegLossless(file.compressed);
  if (TransferSyntax.jpegLs.contains(syntax)) return decodeJpegLs(file.compressed);
  if (TransferSyntax.jpeg2000.contains(syntax)) return _jpeg2000(file.compressed);
  return file.plain;
}

Samples _jpeg2000(Uint8List data) {
  try {
    final info = probeJpeg2000(data);
    final image = decodeJpeg2000(data, options: const Jpeg2000DecodeOptions(outputBitDepth: 16, maxPixels: _mostPixels));
    // The package stretches every depth to 16 bits. Values below 0, which X-rays do not have, become 0.
    final top = (1 << info.maxBitsPerComponent) - 1;
    final values = Uint16List.fromList(image.pixels16);
    for (var i = 0; i < values.length; i++) {
      values[i] = (values[i] * top + 32767) ~/ 65535;
    }
    return (width: image.width, height: image.height, channels: image.components, values: values);
  } on Jpeg2000Exception catch (e) {
    throw PixelException('$e');
  }
}

/// Turns samples into a picture the way a hospital viewer first shows it: the brightness and contrast
/// stored in the file, or, without them, the range the picture uses.
ScreenPicture dicomToScreen(DicomFile file, Samples samples) {
  final (:width, :height, :channels, :values) = samples;
  if (width <= 0 || height <= 0 || values.length < width * height * channels) {
    throw const PixelException('the picture is cut off');
  }
  if (channels >= 3) {
    // The JPEG and JPEG 2000 decoders already give red, green and blue.
    final ycc =
        file.photometric.startsWith('YBR_FULL') &&
        !TransferSyntax.jpeg2000.contains(file.syntax) &&
        !const {TransferSyntax.jpegBaseline, TransferSyntax.jpegExtended}.contains(file.syntax);
    return _shrink(width, height, 3, (i, c) {
      final r = values[i * channels], g = values[i * channels + 1], b = values[i * channels + 2];
      if (!ycc) return c == 0 ? r : (c == 1 ? g : b);
      final value = switch (c) {
        0 => r + 1.402 * (b - 128),
        1 => r - 0.344136 * (g - 128) - 0.714136 * (b - 128),
        _ => r + 1.772 * (g - 128),
      };
      return value.round().clamp(0, 255);
    });
  }
  if (!file.photometric.startsWith('MONOCHROME')) throw PixelException('colour kind ${file.photometric}');
  final gray = _grayTable(file, values);
  return _shrink(width, height, 1, (i, _) => gray[values[i]]);
}

/// The brightness on the screen (0–255) of every value a sample can have.
Uint8List _grayTable(DicomFile file, Uint16List values) {
  final bits = file.bitsStored.clamp(1, 16);
  final mask = (1 << bits) - 1;
  final shift = math.max(0, file.highBit + 1 - bits);
  int stored(int raw) {
    final v = raw >> shift & mask;
    return file.isSigned && v >> (bits - 1) == 1 ? v - (1 << bits) : v;
  }

  final slope = file.decimal(DicomTags.slope) ?? 1;
  final intercept = file.decimal(DicomTags.intercept) ?? 0;
  final counts = Uint32List(65536);
  for (final v in values) {
    counts[v]++;
  }

  Uint8List table(double Function(double value) brightness) {
    final out = Uint8List(65536);
    for (var raw = 0; raw < 65536; raw++) {
      final b = (brightness(stored(raw) * slope + intercept) * 255).round().clamp(0, 255);
      out[raw] = file.photometric == 'MONOCHROME1' ? 255 - b : b;
    }
    return out;
  }

  /// Settings that turn nearly everything black or white are of no use.
  bool useful(Uint8List t) {
    var flat = 0;
    for (var raw = 0; raw < 65536; raw++) {
      if (t[raw] == 0 || t[raw] == 255) flat += counts[raw];
    }
    return flat < values.length * .97;
  }

  final center = file.decimal(DicomTags.windowCenter);
  final width = file.decimal(DicomTags.windowWidth);
  if (center != null && width != null && width >= 1) {
    final t = switch (file.text(DicomTags.windowFunction)) {
      'SIGMOID' => table((v) => 1 / (1 + math.exp(-4 * (v - center) / width))),
      _ => table((v) => width == 1 ? (v >= center ? 1 : 0) : (v - (center - .5)) / (width - 1) + .5),
    };
    if (useful(t)) return t;
  }

  final descriptor = file.numbers(DicomTags.lutDescriptor);
  final lut = file.numbers(DicomTags.lutData);
  if (descriptor != null && descriptor.length >= 3 && lut != null) {
    final size = descriptor[0] == 0 ? 65536 : descriptor[0];
    final first = file.isSigned ? descriptor[1].toSigned(16) : descriptor[1];
    if (lut.length >= size) {
      final top = lut.reduce(math.max);
      final t = table((v) => lut[(v.round() - first).clamp(0, size - 1)] / math.max(1, top));
      if (useful(t)) return t;
    }
  }

  final padding = file.number(DicomTags.padding);
  final used = <int, int>{};
  var total = 0;
  for (var raw = 0; raw < 65536; raw++) {
    if (counts[raw] == 0 || raw == padding) continue;
    final v = stored(raw);
    used[v] = (used[v] ?? 0) + counts[raw];
    total += counts[raw];
  }
  final sorted = used.keys.toList()..sort();
  if (sorted.isEmpty) return table((_) => 0);
  int at(double part) {
    var seen = 0;
    for (final v in sorted) {
      if ((seen += used[v]!) > total * part) return v;
    }
    return sorted.last;
  }

  final ends = [at(.005) * slope + intercept, at(.995) * slope + intercept]..sort();
  final range = math.max(ends[1] - ends[0], 1e-6);
  return table((v) => (v - ends[0]) / range);
}

/// Averages neighbouring points until the longest side fits [previewLongestSide].
ScreenPicture _shrink(int width, int height, int channels, int Function(int pixel, int channel) value) {
  final step = (math.max(width, height) / previewLongestSide).ceil();
  final w = width ~/ step, h = height ~/ step;
  if (w == 0 || h == 0) throw const PixelException('the picture is too narrow');
  final out = Uint8List(w * h * 4);
  final area = step * step;
  var at = 0;
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      for (var c = 0; c < channels; c++) {
        var sum = 0;
        for (var dy = 0; dy < step; dy++) {
          final row = (y * step + dy) * width + x * step;
          for (var dx = 0; dx < step; dx++) {
            sum += value(row + dx, c);
          }
        }
        out[at + c] = sum ~/ area;
      }
      if (channels == 1) out[at + 1] = out[at + 2] = out[at];
      out[at + 3] = 255;
      at += 4;
    }
  }
  return (width: w, height: h, rgba: out);
}

/// The brightness values of a JPEG that came out of the phone's decoder.
Samples samplesOfScreen(ScreenPicture picture, int channels) {
  final (:width, :height, :rgba) = picture;
  final n = channels >= 3 ? 3 : 1;
  final values = Uint16List(width * height * n);
  for (var i = 0; i < width * height; i++) {
    for (var c = 0; c < n; c++) {
      values[i * n + c] = rgba[i * 4 + c];
    }
  }
  return (width: width, height: height, channels: n, values: values);
}
