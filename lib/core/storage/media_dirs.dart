import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Where recordings, X-ray files and export files live (app-private storage).
class MediaDirs {
  const MediaDirs({required this.recordings, required this.xray, required this.exports});

  factory MediaDirs.under(String root) => MediaDirs(
    recordings: Directory(p.join(root, 'recordings')),
    xray: Directory(p.join(root, 'xray')),
    exports: Directory(p.join(root, 'exports')),
  );

  final Directory recordings;
  final Directory xray;
  final Directory exports;
}

final mediaDirsProvider = FutureProvider<MediaDirs>(
  (ref) async => MediaDirs.under((await getApplicationDocumentsDirectory()).path),
);

/// The next free number for `<prefix>_<N>.<any extension>` in [directory]. Always one
/// higher than any number already on disk, so a name is never reused.
Future<int> nextFileNumber(Directory directory, String prefix) async {
  await directory.create(recursive: true);
  final pattern = RegExp('^${RegExp.escape(prefix)}_(\\d+)\\.[^.]+\$');
  var highest = 0;
  await for (final entity in directory.list()) {
    final match = pattern.firstMatch(p.basename(entity.path));
    if (match != null) {
      final n = int.parse(match.group(1)!);
      if (n > highest) highest = n;
    }
  }
  return highest + 1;
}
