import 'dart:io';
import 'dart:ui' as ui;

import 'package:ai4tb_collect/core/ui/illustrations.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import '../../../tool/illustrations/make_illustrations.dart' as maker;
import '../../../tool/illustrations/scenes.dart';
import '../../helpers/motion_off.dart';

const _root = 'assets/illustrations';

List<File> _svgFiles() => Directory(_root).listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.svg')).toList();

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
      home: SingleChildScrollView(child: Column(children: [for (final picture in Illustrations.all) IllustrationView(picture)])),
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

  testWidgets('the box of every layer holds its whole drawing', (t) async {
    const area = Rect.fromLTRB(-120, -120, 480, 380);
    await t.runAsync(() async {
      for (final picture in Illustrations.all) {
        for (final layer in picture.layers) {
          final info = await vg.loadPicture(SvgAssetLoader(layer.asset), null, clipViewbox: false);
          final recorder = ui.PictureRecorder();
          Canvas(recorder)
            ..translate(-area.left, -area.top)
            ..drawPicture(info.picture);
          final image = await recorder.endRecording().toImage(area.width.toInt(), area.height.toInt());
          final pixels = (await image.toByteData())!;
          final box = layer.box.intersect(IllustrationLayer.canvasBox);
          final outside = <Offset>[];
          for (var y = 0; y < image.height; y++) {
            for (var x = 0; x < image.width; x++) {
              if (pixels.getUint8((y * image.width + x) * 4 + 3) < 40) continue;
              final at = Offset(x + 0.5, y + 0.5) + area.topLeft;
              if (IllustrationLayer.canvasBox.contains(at) && !box.contains(at)) outside.add(at);
            }
          }
          expect(outside, isEmpty, reason: '${picture.id}: ${layer.file} is cut off by its box');
          image.dispose();
          info.picture.dispose();
        }
      }
    });
  });

  test('movements keep their times in order, and repeat without a jump', () {
    for (final picture in Illustrations.all) {
      for (final layer in picture.layers) {
        for (final act in layer.acts) {
          final times = [for (final (t, _) in act.keys) t];
          expect(times, [...times]..sort(), reason: '${picture.id}: ${layer.file} ${act.kind}');
          if (!act.period.isFinite) continue;
          expect(times.last, lessThanOrEqualTo(act.period), reason: '${picture.id}: ${layer.file} ${act.kind}');
          if (act.kind == ActKind.moveX || act.kind == ActKind.moveY && layer.file == 'cough/cough_arcs.svg') continue;
          expect(act.at(act.period - 0.0001), closeTo(act.at(0), 0.05), reason: '${picture.id}: ${layer.file} ${act.kind}');
        }
      }
    }
  });

  test('the recording pictures show a woman for a female participant, a man otherwise, with the same guide', () {
    expect(Illustrations.forSex('female'), same(Illustrations.woman));
    for (final sex in ['male', 'other', null]) {
      expect(Illustrations.forSex(sex), same(Illustrations.man), reason: '$sex');
    }
    for (final (i, picture) in Illustrations.woman.all.indexed) {
      expect(picture.id, '${Illustrations.man.all[i].id}_woman');
      expect(picture.layers.map((l) => l.file), isNot(contains(startsWith('people/man_'))));
      expect(Illustrations.man.all[i].layers.map((l) => l.file), isNot(contains(contains('woman'))));
    }
  });

  test('people blink, and the coughing man coughs five times: mouth wide, eyes shut, head down', () {
    for (final picture in Illustrations.all) {
      if (!picture.layers.any((l) => l.file.startsWith('people/'))) continue;
      final lids = picture.layers.where((l) => l.file.endsWith('_lid.svg'));
      expect(lids, isNotEmpty, reason: picture.id);
      for (final lid in lids) {
        expect(lid.acts.last.at(0), 0, reason: '${picture.id}: ${lid.file} starts open');
        expect(
          [for (var t = 0.0; t < 12; t += 0.02) lid.acts.last.at(t)],
          contains(closeTo(1, 0.01)),
          reason: '${picture.id}: ${lid.file}',
        );
      }
    }
    for (final (name, pictures) in [('man', Illustrations.man), ('woman', Illustrations.woman)]) {
      IllustrationLayer part(String part) => pictures.strong.layers.singleWhere((l) => l.file == 'people/${name}_$part.svg');
      final jaw = part('jaw').acts.last;
      var coughs = 0;
      for (var t = 0.02; t < 6; t += 0.01) {
        if (!(jaw.at(t) > 14 && jaw.at(t - 0.01) <= 14)) continue;
        coughs++;
        expect(part('lid').acts.last.at(t), greaterThan(0.5), reason: 'eyes shut at $t');
        expect(part('head').acts.last.at(t + 0.04), greaterThan(7), reason: 'head down at $t');
      }
      expect(coughs, 5);
    }
  });

  testWidgets('the PIN screen picture waits until its files are loaded, then plays from the start', (t) async {
    double seconds() =>
        t.widgetList<CustomPaint>(find.byType(CustomPaint)).map((c) => c.painter).whereType<IllustrationPainter>().single.seconds.value;
    svg.cache.clear();
    await t.pumpWidget(const MaterialApp(home: Center(child: IllustrationView(Illustrations.collect))));
    await t.pump(const Duration(seconds: 5));
    expect(seconds(), 0, reason: 'nothing plays before the files are loaded');
    for (var i = 0; i < 10; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
      await t.pump(const Duration(milliseconds: 1));
    }
    expect(seconds(), lessThan(0.1), reason: 'it starts at the beginning');
    await t.pump(const Duration(milliseconds: 3300));
    expect(seconds(), greaterThan(3.2));
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('a picture stays on screen until the next one is loaded', (t) async {
    IllustrationPainter painter() =>
        t.widgetList<CustomPaint>(find.byType(CustomPaint)).map((c) => c.painter).whereType<IllustrationPainter>().single;
    Future<void> load() async {
      for (var i = 0; i < 6; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
        await t.pump(const Duration(milliseconds: 16));
      }
    }

    svg.cache.clear();
    await t.pumpWidget(MaterialApp(home: IllustrationView(Illustrations.man.sit)));
    await load();
    await t.pumpWidget(MaterialApp(home: IllustrationView(Illustrations.coughQuiet)));
    expect(painter().illustration.id, 'cough_sit');
    expect(painter().images, isNotEmpty);
    await load();
    expect(painter().illustration.id, 'cough_quiet');
    expect(painter().images, hasLength({for (final l in Illustrations.coughQuiet.layers) l.file}.length));
    await t.pumpWidget(const SizedBox());
  });
}
