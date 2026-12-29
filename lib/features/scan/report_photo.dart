import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show Matrix4;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// The longest side a photo is worked on with. Larger adds time, not accuracy.
const _longestSide = 3500;

/// Photos of reports show the patient's name, so they live in one temporary folder inside the app
/// and are deleted as soon as the report has been checked.
class ReportPhotos {
  ReportPhotos(this.folder);

  final Directory folder;
  int _n = 0;

  /// Moves a photo from the camera or file picker into the folder.
  Future<File> take(String path) async {
    await folder.create(recursive: true);
    final source = File(path);
    final copy = await source.copy(p.join(folder.path, 'photo_${_n++}${p.extension(path)}'));
    // The camera and the file picker leave their own copy in the app's temporary storage. Android has
    // two names for that folder (/data/data and /data/user/0), so compare the real locations.
    final storage = await folder.parent.resolveSymbolicLinks();
    if (p.isWithin(storage, await source.resolveSymbolicLinks())) await source.delete();
    return copy;
  }

  Future<File> save(ui.Image page) async {
    await folder.create(recursive: true);
    final png = await page.toByteData(format: ui.ImageByteFormat.png);
    return File(p.join(folder.path, 'page_${_n++}.png')).writeAsBytes(png!.buffer.asUint8List());
  }

  Future<void> clear() async {
    if (await folder.exists()) await folder.delete(recursive: true);
  }
}

Future<ReportPhotos> openReportPhotos() async =>
    ReportPhotos(Directory(p.join((await getTemporaryDirectory()).path, 'report_scan')));

final reportPhotosProvider = FutureProvider<ReportPhotos>((ref) => openReportPhotos());

/// The photo the right way up (phones store the rotation separately).
Future<ui.Image> decodePhoto(File file) async {
  final buffer = await ui.ImmutableBuffer.fromUint8List(await file.readAsBytes());
  final codec = await ui.instantiateImageCodecWithSize(
    buffer,
    getTargetSize: (w, h) {
      final longest = math.max(w, h);
      return ui.TargetImageSize(width: longest > _longestSide ? (w * _longestSide / longest).round() : w);
    },
  );
  try {
    return (await codec.getNextFrame()).image;
  } finally {
    codec.dispose();
  }
}

/// The page inside [corners] (pixels: top left, top right, bottom right, bottom left), laid flat.
Future<ui.Image> flattenPage(ui.Image photo, List<ui.Offset> corners) async {
  final [tl, tr, br, bl] = corners;
  final width = math.max((tr - tl).distance, (br - bl).distance).round().clamp(1, _longestSide);
  final height = math.max((bl - tl).distance, (br - tr).distance).round().clamp(1, _longestSide);
  final recorder = ui.PictureRecorder();
  ui.Canvas(recorder)
    ..clipRect(ui.Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()))
    ..transform(pageTransform(corners, width.toDouble(), height.toDouble()).storage)
    ..drawImage(photo, ui.Offset.zero, ui.Paint()..filterQuality = ui.FilterQuality.high);
  final picture = recorder.endRecording();
  try {
    return await picture.toImage(width, height);
  } finally {
    picture.dispose();
  }
}

/// Maps [corners] onto a [width] × [height] rectangle, undoing the slant of a photo taken at an angle.
@visibleForTesting
Matrix4 pageTransform(List<ui.Offset> corners, double width, double height) {
  final [a, b, c, d] = corners;
  final d1 = b - c;
  final d2 = d - c;
  final sum = a - b + c - d;
  final det = d1.dx * d2.dy - d2.dx * d1.dy;
  final g = (sum.dx * d2.dy - d2.dx * sum.dy) / det;
  final h = (d1.dx * sum.dy - sum.dx * d1.dy) / det;
  final fromUnitSquare = Matrix4(
    b.dx - a.dx + g * b.dx, b.dy - a.dy + g * b.dy, 0, g, //
    d.dx - a.dx + h * d.dx, d.dy - a.dy + h * d.dy, 0, h, //
    0, 0, 1, 0, //
    a.dx, a.dy, 0, 1, //
  );
  return Matrix4.diagonal3Values(width, height, 1)..multiply(Matrix4.inverted(fromUnitSquare));
}
