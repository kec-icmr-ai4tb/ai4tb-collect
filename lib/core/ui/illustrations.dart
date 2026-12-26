import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'motion.dart';

part 'people_motion.dart';

/// Size of the canvas every illustration file is drawn on (see tool/illustrations/).
const illustrationCanvas = Size(360, 260);

const _root = 'assets/illustrations';

/// A one-off movement of a layer during the first [Illustration.length] seconds.
/// Positions are in canvas units. When animations are off the layer is shown
/// as it is at the end.
class Move {
  const Move({
    this.start = 0,
    this.seconds = 0.4,
    this.from = Offset.zero,
    this.fromScale = 1,
    this.fromOpacity = 1,
    this.toOpacity = 1,
    this.turns = 0,
    this.pivot = Offset.zero,
    this.wipeX,
    this.wipeUp,
    this.curve = Curves.easeOutCubic,
  });

  /// Slides in from [from] (relative to its place).
  const Move.slideIn(Offset from, {double start = 0, double seconds = 1}) : this(start: start, seconds: seconds, from: from, fromOpacity: 0);

  /// Grows from small and fades in, around [pivot].
  const Move.popIn(Offset pivot, {double start = 0})
    : this(start: start, seconds: 0.45, fromScale: 0.4, fromOpacity: 0, pivot: pivot, curve: Curves.easeOutBack);

  const Move.fadeIn({double start = 0, double seconds = 0.5}) : this(start: start, seconds: seconds, fromOpacity: 0);

  /// Drawn from left to right between canvas x = [a] and [b].
  const Move.wipe(double a, double b, {double start = 0, double seconds = 0.35, Curve curve = Curves.easeOut})
    : this(start: start, seconds: seconds, wipeX: (a, b), curve: curve);

  final double start;
  final double seconds;
  final Offset from;
  final double fromScale;
  final double fromOpacity;
  final double toOpacity;

  /// Whole turns made while moving (negative = backwards), around [pivot].
  final double turns;
  final Offset pivot;
  final (double, double)? wipeX;

  /// Revealed from the bottom (first value) up to the top (second value).
  final (double, double)? wipeUp;
  final Curve curve;

  double progress(double seconds) => curve.transform(((seconds - start) / this.seconds).clamp(0.0, 1.0));
}

enum LoopKind { spin, pulse, wobble, nudge, press }

/// A movement that repeats for as long as the picture is on screen. It never
/// runs when animations are off.
class Loop {
  const Loop(this.kind, {this.pivot = Offset.zero, this.seconds = 1.5, this.amount = 8});

  final LoopKind kind;
  final Offset pivot;

  final double seconds;

  /// Pixels for nudge, degrees for wobble.
  final double amount;
}

enum ActKind { rotate, moveX, moveY, scale, scaleY, lean, opacity }

/// One movement of a body part: values at set times, eased in between. It repeats every
/// [period] seconds, or plays once if that is infinite. Layers of the same person share
/// the acts of the parts they hang on (an eyelid turns with the head, the head with the body).
class Act {
  const Act(this.kind, this.keys, {this.period = 12, this.pivot = Offset.zero});

  /// Degrees for rotate and lean, canvas units for moveX and moveY.
  final ActKind kind;

  /// (seconds, value), in order of time.
  final List<(double, double)> keys;
  final double period;
  final Offset pivot;

  double at(double seconds) {
    final t = period.isFinite ? seconds % period : seconds;
    if (t <= keys.first.$1) return keys.first.$2;
    for (var i = 1; i < keys.length; i++) {
      final (end, value) = keys[i];
      if (t > end) continue;
      final (start, before) = keys[i - 1];
      final x = (t - start) / (end - start);
      return before + (value - before) * x * x * (3 - 2 * x);
    }
    return keys.last.$2;
  }
}

class IllustrationLayer {
  const IllustrationLayer(this.file, {this.offset = Offset.zero, this.move, this.loop, this.acts = const [], this.box = canvasBox});

  static const canvasBox = Rect.fromLTWH(0, 0, 360, 260);

  final String file;

  /// Shifts the whole file (canvas units), so one file can be used in several places.
  final Offset offset;
  final Move? move;
  final Loop? loop;

  /// From the outermost (the whole person) to the innermost (this part).
  final List<Act> acts;

  /// The part of the canvas the file draws in. Small boxes keep the images small; larger
  /// than the canvas for parts that move in from outside it.
  final Rect box;

  String get asset => '$_root/$file';
}

class Illustration {
  const Illustration(this.id, this.layers, {this.length = 2.6, this.still = 0});

  final String id;
  final List<IllustrationLayer> layers;

  /// Seconds until every one-off movement has finished.
  final double length;

  /// The moment (seconds) shown when animations are off.
  final double still;

  bool get moves => layers.any((l) => l.loop != null || l.acts.any((a) => a.period.isFinite));
}

/// Every picture in the app. The files come from tool/illustrations/make_illustrations.dart.
abstract final class Illustrations {
  /// The recording pictures, with a man and with a woman.
  static final man = CoughPictures._(_Person.man);
  static final woman = CoughPictures._(_Person.woman);

  /// The pictures for a participant: the woman if [sex] is "female", otherwise the man.
  static CoughPictures forSex(String? sex) => sex == 'female' ? woman : man;

  static final coughQuiet = _coughQuiet();
  static final noise = _noise();

  static const xrayFile = Illustration('xray_pick_file', [
    IllustrationLayer('xray/file_list.svg'),
    IllustrationLayer(
      'xray/pointing_hand.svg',
      move: Move.slideIn(Offset(30, 70), start: 0.2, seconds: 0.8),
      loop: Loop(LoopKind.press, pivot: Offset(192, 141), seconds: 1.5),
      box: Rect.fromLTRB(168, 137, 236, 285),
    ),
  ]);

  static final writeId = _writeId();
  static final homeStart = _homeStart();
  static final welcome = _welcome();

  static const collect = Illustration('login_collect', length: 3.2, [
    IllustrationLayer('scenes/collect_back.svg'),
    IllustrationLayer('scenes/collect_film.svg', move: Move(start: 0.4, seconds: 0.9, from: Offset(-104, -4))),
    IllustrationLayer('scenes/collect_phone.svg', move: Move(start: 0.4, seconds: 0.9, from: Offset(100, -26))),
    IllustrationLayer('scenes/collect_clipboard.svg'),
    IllustrationLayer(_box, move: Move.popIn(_boxAt, start: 1.5)),
    IllustrationLayer(_box, offset: Offset(0, 22), move: Move.popIn(_boxAt, start: 1.9)),
    IllustrationLayer(_box, offset: Offset(0, 44), move: Move.popIn(_boxAt, start: 2.3)),
    IllustrationLayer('scenes/collect_ring.svg', move: Move.fadeIn(start: 2.7), loop: Loop(LoopKind.pulse, pivot: Offset(83.7, 195.2), seconds: 2)),
  ]);
  static const _box = 'scenes/collect_tick.svg';
  static const _boxAt = Offset(145, 145);

  static const allDone = Illustration('empty_unfinished', [
    IllustrationLayer('empty/all_done.svg'),
    IllustrationLayer(_tick, offset: Offset(-50, 20), move: Move.popIn(_tickAt, start: 0.4)),
  ]);

  static const noRecords = Illustration('empty_records', [IllustrationLayer('empty/no_records.svg', move: Move.fadeIn())]);

  static const noLabsPending = Illustration('empty_labs', [
    IllustrationLayer('empty/no_labs.svg'),
    IllustrationLayer(_tick, offset: Offset(-40, 26), move: Move.popIn(_tickAt, start: 0.4)),
  ]);

  static const nothingToExport = Illustration('empty_export', [IllustrationLayer('empty/nothing_to_export.svg', move: Move.fadeIn())]);

  static const micOff = Illustration('permission_mic', [IllustrationLayer('permission/mic_off.svg')]);

  static final all = [
    ...man.all,
    ...woman.all,
    coughQuiet,
    noise,
    xrayFile,
    writeId,
    homeStart,
    welcome,
    collect,
    allDone,
    noRecords,
    noLabsPending,
    nothingToExport,
    micOff,
  ];
}

/// Shows an [Illustration] at the full available width, playing its movements
/// once (and its loops for as long as it is visible). Change [playKey] to play
/// it again.
///
/// Each layer is drawn once into an image. A frame then only paints those images in
/// their new places: nothing is rebuilt or laid out, so moving pictures stay cheap.
class IllustrationView extends StatefulWidget {
  const IllustrationView(this.illustration, {super.key, this.playKey, this.semanticLabel});

  final Illustration illustration;
  final Object? playKey;
  final String? semanticLabel;

  @override
  State<IllustrationView> createState() => _IllustrationViewState();
}

class _IllustrationViewState extends State<IllustrationView> with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);
  final _seconds = ValueNotifier<double>(0);

  /// The picture on screen: it stays until the files of the next one are loaded.
  late Illustration _shown = widget.illustration;

  /// The loaded files, and their images at the size they are shown.
  Map<String, PictureInfo> _pictures = const {};
  Map<String, ui.Image> _images = const {};
  double _scale = 0;
  bool _off = false;
  int _loads = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final off = Motion.off(context);
    final first = _loads == 0;
    if (!first && off == _off) return;
    _off = off;
    if (first) {
      unawaited(_load());
    } else if (_pictures.isNotEmpty) {
      _play();
    }
  }

  @override
  void didUpdateWidget(IllustrationView old) {
    super.didUpdateWidget(old);
    if (old.illustration.id != widget.illustration.id) {
      unawaited(_load());
    } else if (old.playKey != widget.playKey && _pictures.isNotEmpty) {
      _play();
    }
  }

  /// Movements start once the files are loaded; otherwise the first ones would be over
  /// before anything is drawn (e.g. while the app is still opening).
  Future<void> _load() async {
    final load = ++_loads;
    final next = widget.illustration;
    final layers = {for (final layer in next.layers) layer.file: layer};
    final loaded = <String, PictureInfo>{};
    await Future.wait([
      for (final MapEntry(key: file, value: layer) in layers.entries)
        vg
            .loadPicture(SvgAssetLoader(layer.asset), context, clipViewbox: false)
            .then<void>((picture) => loaded[file] = picture)
            .catchError((Object e) => debugPrint('Picture $file: $e')),
    ]);
    if (!mounted || load != _loads) {
      for (final picture in loaded.values) {
        picture.picture.dispose();
      }
      return;
    }
    _ticker.stop();
    setState(() {
      _release();
      _pictures = loaded;
      _shown = next;
      _seconds.value = 0;
    });
    await WidgetsBinding.instance.endOfFrame;
    if (mounted && load == _loads) _play();
  }

  void _play() {
    _ticker.stop();
    _seconds.value = 0;
    if (!_off) unawaited(_ticker.start());
  }

  void _tick(Duration elapsed) {
    _seconds.value = elapsed.inMicroseconds / Duration.microsecondsPerSecond;
    if (!_shown.moves && _seconds.value > _shown.length) _ticker.stop();
  }

  void _release() {
    for (final image in _images.values) {
      image.dispose();
    }
    for (final picture in _pictures.values) {
      picture.picture.dispose();
    }
    _images = const {};
    _pictures = const {};
    _scale = 0;
  }

  /// Draws the files into images for [scale] physical pixels per canvas unit.
  void _draw(double scale) {
    if (_pictures.isEmpty || scale == _scale || scale <= 0) return;
    for (final image in _images.values) {
      image.dispose();
    }
    _scale = scale;
    _images = {
      for (final layer in {for (final l in _shown.layers) l.file: l}.values)
        if (_pictures[layer.file] case final info?) layer.file: _image(info.picture, layer.box, scale),
    };
  }

  static ui.Image _image(ui.Picture picture, Rect box, double scale) {
    final recorder = ui.PictureRecorder();
    Canvas(recorder)
      ..scale(scale)
      ..translate(-box.left, -box.top)
      ..drawPicture(picture);
    final moved = recorder.endRecording();
    final image = moved.toImageSync((box.width * scale).ceil(), (box.height * scale).ceil());
    moved.dispose();
    return image;
  }

  @override
  void dispose() {
    _ticker.dispose();
    _seconds.dispose();
    _release();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ratio = MediaQuery.devicePixelRatioOf(context);
    final label = widget.semanticLabel;
    final picture = AspectRatio(
      aspectRatio: illustrationCanvas.aspectRatio,
      child: LayoutBuilder(
        builder: (context, box) {
          _draw(box.maxWidth / illustrationCanvas.width * ratio);
          return CustomPaint(
            size: Size.infinite,
            painter: IllustrationPainter(_shown, _images, _scale, _seconds, still: _off),
          );
        },
      ),
    );
    return RepaintBoundary(
      child: label == null ? ExcludeSemantics(child: picture) : Semantics(image: true, label: label, child: picture),
    );
  }
}

/// Paints the layers of an [Illustration] as they are at [seconds].
class IllustrationPainter extends CustomPainter {
  IllustrationPainter(this.illustration, this.images, this.imageScale, this.seconds, {required this.still}) : super(repaint: seconds);

  final Illustration illustration;
  final Map<String, ui.Image> images;
  final double imageScale;
  final ValueNotifier<double> seconds;

  /// Animations are off: one-off movements are finished, loops do not run.
  final bool still;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..clipRect(Offset.zero & size)
      ..scale(size.width / illustrationCanvas.width);
    for (final layer in illustration.layers) {
      final image = images[layer.file];
      if (image == null) continue;
      canvas.save();
      final opacity = _place(canvas, layer);
      if (opacity > 0.004) {
        final paint = Paint()
          ..filterQuality = FilterQuality.low
          ..color = Color.fromRGBO(0, 0, 0, opacity.clamp(0.0, 1.0));
        canvas.drawImageRect(
          image,
          Offset.zero & Size(image.width.toDouble(), image.height.toDouble()),
          layer.box.topLeft & Size(image.width / imageScale, image.height / imageScale),
          paint,
        );
      }
      canvas.restore();
    }
  }

  /// Moves the canvas to where [layer] is now; returns its opacity (0 = not visible).
  double _place(Canvas canvas, IllustrationLayer layer) {
    var opacity = 1.0;
    final now = still ? illustration.still : seconds.value;
    for (final act in layer.acts) {
      final v = act.at(now);
      switch (act.kind) {
        case ActKind.rotate:
          if (v != 0) _around(canvas, act.pivot, () => canvas.rotate(v * math.pi / 180));
        case ActKind.moveX:
          canvas.translate(v, 0);
        case ActKind.moveY:
          canvas.translate(0, v);
        case ActKind.scale:
          if (v < 0.02) return 0;
          _around(canvas, act.pivot, () => canvas.scale(v));
        case ActKind.scaleY:
          if (v < 0.02) return 0;
          _around(canvas, act.pivot, () => canvas.scale(1, v));
        case ActKind.lean:
          if (v != 0) _around(canvas, act.pivot, () => canvas.skew(-math.tan(v * math.pi / 180), 0));
        case ActKind.opacity:
          opacity *= v;
      }
    }
    canvas.translate(layer.offset.dx, layer.offset.dy);
    final loop = layer.loop;
    if (loop != null && !still) opacity *= _loop(canvas, loop);
    final move = layer.move;
    if (move != null) {
      final t = still ? 1.0 : move.progress(seconds.value);
      if (t == 0 && (move.wipeX != null || move.wipeUp != null)) return 0;
      opacity *= move.fromOpacity + (move.toOpacity - move.fromOpacity) * t;
      canvas.translate(move.from.dx * (1 - t), move.from.dy * (1 - t));
      final scale = move.fromScale + (1 - move.fromScale) * t;
      if (scale != 1 || move.turns != 0) {
        _around(canvas, move.pivot, () {
          canvas
            ..rotate(move.turns * 2 * math.pi * t)
            ..scale(scale);
        });
      }
      if (move.wipeX case (final a, final b)?) canvas.clipRect(Rect.fromLTRB(-360, -260, a + (b - a) * t, 520));
      if (move.wipeUp case (final a, final b)?) canvas.clipRect(Rect.fromLTRB(-360, a + (b - a) * t, 720, 520));
    }
    return opacity;
  }

  double _loop(Canvas canvas, Loop loop) {
    final phase = (seconds.value % loop.seconds) / loop.seconds;
    final wave = math.sin(phase * 2 * math.pi);
    switch (loop.kind) {
      case LoopKind.spin:
        _around(canvas, loop.pivot, () => canvas.rotate(phase * 2 * math.pi));
      case LoopKind.pulse:
        _around(canvas, loop.pivot, () => canvas.scale(0.7 + 1.3 * phase));
        return 1 - phase;
      case LoopKind.wobble:
        _around(canvas, loop.pivot, () => canvas.rotate(wave * loop.amount * math.pi / 180));
      case LoopKind.nudge:
        canvas.translate((wave + 1) / 2 * loop.amount, 0);
      case LoopKind.press:
        final press = phase < 0.2 ? math.sin(phase / 0.2 * math.pi) : 0.0;
        _around(canvas, loop.pivot, () => canvas.scale(1 - 0.06 * press));
    }
    return 1;
  }

  static void _around(Canvas canvas, Offset pivot, VoidCallback turn) {
    canvas.translate(pivot.dx, pivot.dy);
    turn();
    canvas.translate(-pivot.dx, -pivot.dy);
  }

  @override
  bool shouldRepaint(IllustrationPainter oldDelegate) =>
      oldDelegate.illustration.id != illustration.id || !identical(oldDelegate.images, images) || oldDelegate.still != still;

  @override
  bool shouldRebuildSemantics(IllustrationPainter oldDelegate) => false;
}

/// A rounded card holding an illustration on the light blue wash used across the app.
class IllustrationCard extends StatelessWidget {
  const IllustrationCard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(AppRadii.card + 4),
    child: ColoredBox(color: AppColors.primaryWash, child: child),
  );
}
