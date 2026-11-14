import 'dart:typed_data';

import 'package:ai4tb_collect/core/audio/wav_header.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/wav_builder.dart';

void main() {
  group('parseWavHeader', () {
    test('accepts 44100 Hz / 16-bit / mono PCM', () {
      final info = parseWavHeader(buildWav(samples: List.filled(44100, 0)));
      expect(info.formatCode, WavInfo.pcmFormat);
      expect(info.sampleRate, 44100);
      expect(info.bitsPerSample, 16);
      expect(info.channels, 1);
      expect(info.dataOffset, 44);
      expect(info.frames, 44100);
      expect(info.durationSeconds, 1.0);
      expect(info.sizeMatchesHeader, isTrue);
      expect(info.matchesStudyFormat, isTrue);
    });

    test('rejects 48000 Hz', () {
      expect(parseWavHeader(buildWav(sampleRate: 48000)).matchesStudyFormat, isFalse);
    });

    test('rejects stereo', () {
      expect(parseWavHeader(buildWav(channels: 2)).matchesStudyFormat, isFalse);
    });

    test('rejects 8-bit', () {
      expect(parseWavHeader(buildWav(bitsPerSample: 8)).matchesStudyFormat, isFalse);
    });

    test('rejects float format', () {
      final info = parseWavHeader(buildWav(formatCode: WavInfo.floatFormat, bitsPerSample: 32, samples: []));
      expect(info.isPcm, isFalse);
      expect(info.formatName, 'IEEE float');
      expect(info.matchesStudyFormat, isFalse);
    });

    test('skips an extra chunk before data, including odd-size padding', () {
      final info = parseWavHeader(buildWav(samples: [1, 2, 3], extraChunkBeforeData: [1, 2, 3, 4, 5]));
      expect(info.matchesStudyFormat, isTrue);
      expect(info.frames, 3);
      expect(info.dataOffset, 44 + 8 + 6);
    });

    test('reports a header that claims more data than the file holds', () {
      final info = parseWavHeader(buildWav(samples: [1, 2], declaredDataBytes: 1000));
      expect(info.dataBytes, 4);
      expect(info.declaredDataBytes, 1000);
      expect(info.sizeMatchesHeader, isFalse);
    });

    test('rejects a non-RIFF file', () {
      final bytes = Uint8List.fromList('ID3 this is an mp3 file'.codeUnits);
      expect(() => parseWavHeader(bytes), throwsA(isA<WavFormatException>()));
    });

    test('rejects a file that is too short', () {
      expect(() => parseWavHeader(Uint8List(8)), throwsA(isA<WavFormatException>()));
    });

    test('rejects a file cut off before the data chunk', () {
      final bytes = buildWav();
      expect(() => parseWavHeader(Uint8List.sublistView(bytes, 0, 30)), throwsA(isA<WavFormatException>()));
    });
  });
}
