import 'dart:typed_data';

class WavFormatException implements Exception {
  WavFormatException(this.message);

  final String message;

  @override
  String toString() => 'WavFormatException: $message';
}

class WavInfo {
  const WavInfo({
    required this.formatCode,
    required this.channels,
    required this.sampleRate,
    required this.bitsPerSample,
    required this.dataOffset,
    required this.dataBytes,
    required this.declaredDataBytes,
  });

  static const pcmFormat = 1;
  static const floatFormat = 3;
  static const studySampleRate = 44100;
  static const studyBitsPerSample = 16;
  static const studyChannels = 1;

  final int formatCode;
  final int channels;
  final int sampleRate;
  final int bitsPerSample;
  final int dataOffset;

  /// Bytes of audio actually present in the file.
  final int dataBytes;

  /// Bytes of audio the header claims. Differs from [dataBytes] if the
  /// file was cut short or the header was never finalised.
  final int declaredDataBytes;

  int get frameBytes => channels * bitsPerSample ~/ 8;

  int get frames => frameBytes == 0 ? 0 : dataBytes ~/ frameBytes;

  double get durationSeconds => sampleRate == 0 ? 0 : frames / sampleRate;

  bool get isPcm => formatCode == pcmFormat;

  bool get sizeMatchesHeader => dataBytes == declaredDataBytes;

  bool get matchesStudyFormat =>
      isPcm &&
      sampleRate == studySampleRate &&
      bitsPerSample == studyBitsPerSample &&
      channels == studyChannels;

  String get formatName => switch (formatCode) {
    pcmFormat => 'PCM',
    floatFormat => 'IEEE float',
    _ => 'code $formatCode',
  };

  Map<String, Object> toJson() => {
    'format': formatName,
    'formatCode': formatCode,
    'sampleRate': sampleRate,
    'bitsPerSample': bitsPerSample,
    'channels': channels,
    'dataBytes': dataBytes,
    'declaredDataBytes': declaredDataBytes,
    'durationSeconds': durationSeconds,
  };
}

const _extensibleFormat = 0xFFFE;

WavInfo parseWavHeader(Uint8List bytes) {
  if (bytes.length < 12) {
    throw WavFormatException('File is too short to be a WAV file');
  }
  if (_ascii(bytes, 0) != 'RIFF' || _ascii(bytes, 8) != 'WAVE') {
    throw WavFormatException('Not a RIFF/WAVE file');
  }
  final view = ByteData.sublistView(bytes);

  int? formatCode;
  int? channels;
  int? sampleRate;
  int? bitsPerSample;

  var offset = 12;
  while (offset + 8 <= bytes.length) {
    final id = _ascii(bytes, offset);
    final size = view.getUint32(offset + 4, Endian.little);
    final body = offset + 8;

    if (id == 'fmt ') {
      if (size < 16 || body + 16 > bytes.length) {
        throw WavFormatException('fmt chunk is too short');
      }
      formatCode = view.getUint16(body, Endian.little);
      channels = view.getUint16(body + 2, Endian.little);
      sampleRate = view.getUint32(body + 4, Endian.little);
      bitsPerSample = view.getUint16(body + 14, Endian.little);
      if (formatCode == _extensibleFormat && size >= 40 && body + 26 <= bytes.length) {
        formatCode = view.getUint16(body + 24, Endian.little);
      }
    } else if (id == 'data') {
      if (formatCode == null) {
        throw WavFormatException('data chunk comes before fmt chunk');
      }
      final available = bytes.length - body;
      return WavInfo(
        formatCode: formatCode,
        channels: channels!,
        sampleRate: sampleRate!,
        bitsPerSample: bitsPerSample!,
        dataOffset: body,
        dataBytes: size < available ? size : available,
        declaredDataBytes: size,
      );
    }
    offset = body + size + (size.isOdd ? 1 : 0);
  }

  throw WavFormatException(
    formatCode == null ? 'No fmt chunk found' : 'No data chunk found',
  );
}

String _ascii(Uint8List bytes, int offset) =>
    String.fromCharCodes(bytes.sublist(offset, offset + 4));
