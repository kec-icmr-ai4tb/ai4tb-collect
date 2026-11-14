import 'dart:io';

import 'package:path/path.dart' as p;

enum RecordingType { ambient, solicited }

class RecordingSlot {
  const RecordingSlot({required this.file, required this.attempt});

  final File file;
  final int attempt;
}

/// Hands out file names of the form `<StudyID>_<type>_a<N>.wav`.
/// N is always one higher than any attempt already on disk, so a name
/// is never reused, even if earlier numbers are missing.
class RecordingFiles {
  RecordingFiles(this.directory);

  final Directory directory;

  Future<RecordingSlot> next({required String studyId, required RecordingType type}) async {
    await directory.create(recursive: true);
    final pattern = RegExp('^${RegExp.escape(studyId)}_${type.name}_a(\\d+)\\.wav\$');
    var highest = 0;
    await for (final entity in directory.list()) {
      final match = pattern.firstMatch(p.basename(entity.path));
      if (match != null) {
        final n = int.parse(match.group(1)!);
        if (n > highest) highest = n;
      }
    }
    final attempt = highest + 1;
    return RecordingSlot(
      file: File(p.join(directory.path, '${studyId}_${type.name}_a$attempt.wav')),
      attempt: attempt,
    );
  }

  Future<List<File>> listWavs() async {
    if (!await directory.exists()) return [];
    final files = await directory
        .list()
        .where((e) => e is File && e.path.endsWith('.wav'))
        .cast<File>()
        .toList();
    files.sort((a, b) => b.statSync().modified.compareTo(a.statSync().modified));
    return files;
  }

  static File sidecarFor(File wav) => File('${p.withoutExtension(wav.path)}.json');
}
