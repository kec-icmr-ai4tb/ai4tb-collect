import 'dart:typed_data';

/// Builds an in-memory WAV file for tests.
Uint8List buildWav({
  int formatCode = 1,
  int channels = 1,
  int sampleRate = 44100,
  int bitsPerSample = 16,
  List<int> samples = const [0, 0, 0, 0],
  List<int>? extraChunkBeforeData,
  int? declaredDataBytes,
}) {
  final bytesPerSample = bitsPerSample ~/ 8;
  final data = ByteData(samples.length * bytesPerSample);
  for (var i = 0; i < samples.length; i++) {
    if (bitsPerSample == 16) {
      data.setInt16(i * 2, samples[i], Endian.little);
    } else if (bitsPerSample == 8) {
      data.setUint8(i, samples[i] & 0xFF);
    }
  }

  final builder = BytesBuilder();
  void ascii(String s) => builder.add(s.codeUnits);
  void u32(int v) => builder.add((ByteData(4)..setUint32(0, v, Endian.little)).buffer.asUint8List());
  void u16(int v) => builder.add((ByteData(2)..setUint16(0, v, Endian.little)).buffer.asUint8List());

  final extra = extraChunkBeforeData;
  final extraBytes = extra == null ? 0 : 8 + extra.length + (extra.length.isOdd ? 1 : 0);
  final dataLength = data.lengthInBytes;

  ascii('RIFF');
  u32(4 + 24 + extraBytes + 8 + dataLength);
  ascii('WAVE');
  ascii('fmt ');
  u32(16);
  u16(formatCode);
  u16(channels);
  u32(sampleRate);
  u32(sampleRate * channels * bytesPerSample);
  u16(channels * bytesPerSample);
  u16(bitsPerSample);
  if (extra != null) {
    ascii('LIST');
    u32(extra.length);
    builder.add(extra);
    if (extra.length.isOdd) builder.addByte(0);
  }
  ascii('data');
  u32(declaredDataBytes ?? dataLength);
  builder.add(data.buffer.asUint8List());
  return builder.toBytes();
}
