import 'dart:io';

import 'package:ai4tb_collect/core/storage/recording_files.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory dir;
  late RecordingFiles files;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('ai4tb_rec_');
    files = RecordingFiles(dir);
  });

  tearDown(() => dir.delete(recursive: true));

  Future<void> touch(String name) => File(p.join(dir.path, name)).writeAsBytes([1]);

  test('first attempt is a1', () async {
    final slot = await files.next(studyId: 'PROTO', type: RecordingType.solicited);
    expect(p.basename(slot.file.path), 'PROTO_solicited_a1.wav');
    expect(slot.attempt, 1);
  });

  test('next attempt is one past the highest existing, never filling gaps', () async {
    await touch('PROTO_solicited_a1.wav');
    await touch('PROTO_solicited_a3.wav');
    final slot = await files.next(studyId: 'PROTO', type: RecordingType.solicited);
    expect(p.basename(slot.file.path), 'PROTO_solicited_a4.wav');
    expect(await slot.file.exists(), isFalse);
  });

  test('ambient and solicited are numbered separately', () async {
    await touch('PROTO_solicited_a2.wav');
    final slot = await files.next(studyId: 'PROTO', type: RecordingType.ambient);
    expect(p.basename(slot.file.path), 'PROTO_ambient_a1.wav');
  });

  test('other study IDs and sidecar files do not affect numbering', () async {
    await touch('HUB-0001_solicited_a9.wav');
    await touch('PROTO_solicited_a5.json');
    await touch('PROTO_solicited_a2.wav');
    final slot = await files.next(studyId: 'PROTO', type: RecordingType.solicited);
    expect(p.basename(slot.file.path), 'PROTO_solicited_a3.wav');
  });

  test('sidecar sits beside the wav', () {
    final wav = File(p.join(dir.path, 'PROTO_ambient_a1.wav'));
    expect(p.basename(RecordingFiles.sidecarFor(wav).path), 'PROTO_ambient_a1.json');
  });
}
