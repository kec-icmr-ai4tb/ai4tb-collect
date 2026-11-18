import 'dart:io';

import 'package:ai4tb_collect/core/ui/illustrations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import '../../../tool/illustrations/make_illustrations.dart' as maker;
import '../../../tool/illustrations/scenes.dart';
import '../../helpers/motion_off.dart';

const _root = 'assets/illustrations';

List<File> _svgFiles() =>
    Directory(_root).listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.svg')).toList();

String _rel(File f) => p.relative(f.path, from: _root).replaceAll(r'\', '/');

void main() {
  test('every picture layer exists, and every file is used by a picture', () {
    final used = {for (final picture in Illustrations.all) ...picture.layers.map((l) => l.file)};
    final onDisk = _svgFiles().map(_rel).toSet();
    expect(used.difference(onDisk), isEmpty, reason: 'layers without a file');
    expect(onDisk.difference(used), isEmpty, reason: 'files no picture uses');
    expect(Illustrations.all.map((i) => i.id).toSet(), hasLength(Illustrations.all.length));
  });

  test('every folder of pictures is bundled in pubspec.yaml', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    for (final dir in _svgFiles().map((f) => p.dirname(_rel(f))).toSet()) {
      expect(pubspec, contains('- $_root/$dir/'), reason: dir);
    }
  });

  test('pictures hold no words and load nothing from outside the app', () {
    for (final file in _svgFiles()) {
      final svg = file.readAsStringSync();
      expect(svg, contains('viewBox="0 0 ${illustrationCanvas.width.toInt()} ${illustrationCanvas.height.toInt()}"'), reason: file.path);
      expect(svg.replaceFirst('xmlns="http://www.w3.org/2000/svg"', ''), isNot(contains('http')), reason: file.path);
      for (final banned in ['<text', '<tspan', '<image', 'href', '<style', '@import']) {
        expect(svg.contains(banned), isFalse, reason: '${file.path} contains $banned');
      }
    }
  });

  test('the SVG files match their source in tool/illustrations (run make_illustrations.dart after a change)', () {
    for (final scene in allScenes()) {
      for (final layer in scene.layers) {
        final file = File('$_root/${layer.file}');
        expect(
          file.readAsStringSync(),
          '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ${maker.width} ${maker.height}" '
          'width="${maker.width}" height="${maker.height}">${layer.svg}</svg>\n',
          reason: layer.file,
        );
      }
    }
  });

  testWidgets('every picture draws, with animations off and on', (t) async {
    t.view.physicalSize = const Size(400, 400 * 13);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    Widget all() => MaterialApp(
      home: SingleChildScrollView(
        child: Column(children: [for (final picture in Illustrations.all) IllustrationView(picture)]),
      ),
    );

    turnOffAnimations(t);
    await t.pumpWidget(all());
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await t.pumpAndSettle();
    expect(t.hasRunningAnimations, isFalse);
    expect(t.takeException(), isNull);

    t.platformDispatcher.clearAccessibilityFeaturesTestValue();
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(all());
    for (var i = 0; i < 30; i++) {
      await t.pump(const Duration(milliseconds: 200));
    }
    expect(t.hasRunningAnimations, isTrue, reason: 'looping pictures keep moving');
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
  });
}
