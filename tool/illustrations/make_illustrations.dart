// Writes the app's illustrations to assets/illustrations/ from the parts in parts.dart.
//
//   dart run tool/illustrations/make_illustrations.dart [--sheet <file.html>]
//
// Every file uses the same 360 x 260 canvas, so the layers of one picture can be
// stacked and animated in the app. --sheet also writes an HTML page that shows
// every picture with its layers stacked, for checking them in a browser.
import 'dart:io';

import 'scenes.dart';

const width = 360;
const height = 260;

void main(List<String> args) {
  final root = Directory('assets/illustrations');
  final written = <String>{};
  for (final scene in allScenes()) {
    for (final layer in scene.layers) {
      if (!written.add(layer.file)) continue;
      final file = File('${root.path}/${layer.file}');
      file.parent.createSync(recursive: true);
      file.writeAsStringSync(
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 $width $height" width="$width" height="$height">'
        '${layer.svg}</svg>\n',
      );
    }
  }
  stdout.writeln('Wrote ${written.length} files to ${root.path}');

  final sheetAt = args.indexOf('--sheet');
  if (sheetAt >= 0 && sheetAt + 1 < args.length) {
    final html = StringBuffer('<!doctype html><meta charset="utf-8"><body style="margin:0;background:#F4F7FB;'
        'font-family:sans-serif"><div style="display:flex;flex-wrap:wrap;gap:16px;padding:16px">');
    for (final scene in allScenes()) {
      html.write('<figure style="margin:0;background:${scene.background};border-radius:20px;overflow:hidden">'
          '<div style="position:relative;width:${width * 1.5}px;height:${height * 1.5}px">');
      for (final layer in scene.layers) {
        html.write('<img src="${File('${root.path}/${layer.file}').absolute.uri}" '
            'style="position:absolute;left:${layer.dx * 1.5}px;top:${layer.dy * 1.5}px;width:100%;height:100%">');
      }
      html.write('</div><figcaption style="padding:6px 12px;font-size:14px">${scene.name}</figcaption></figure>');
    }
    html.write('</div></body>');
    File(args[sheetAt + 1]).writeAsStringSync(html.toString());
  }
}
