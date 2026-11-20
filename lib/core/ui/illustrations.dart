import 'dart:math' as math;

import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'motion.dart';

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

enum LoopKind { spin, pulse, burst, wobble, nudge, press }

/// A movement that repeats for as long as the picture is on screen. It never
/// runs when animations are off.
class Loop {
  const Loop(this.kind, {this.pivot = Offset.zero, this.seconds = 1.5, this.amount = 8});

  final LoopKind kind;
  final Offset pivot;

  /// Must divide 12 evenly (the loop clock restarts every 12 s).
  final double seconds;

  /// Pixels for nudge, degrees for wobble.
  final double amount;
}

class IllustrationLayer {
  const IllustrationLayer(this.file, {this.offset = Offset.zero, this.move, this.loop});

  final String file;

  /// Shifts the whole file (canvas units), so one file can be used in several places.
  final Offset offset;
  final Move? move;
  final Loop? loop;

  String get asset => '$_root/$file';
}

class Illustration {
  const Illustration(this.id, this.layers, {this.length = 2.6});

  final String id;
  final List<IllustrationLayer> layers;

  /// Seconds until every one-off movement has finished.
  final double length;
}

/// Every picture in the app. The files come from tool/illustrations/make_illustrations.dart.
abstract final class Illustrations {
  static const _tick = 'common/tick.svg';
  static const _tickAt = Offset(300, 48);

  static const coughSit = Illustration('cough_sit', [
    IllustrationLayer('cough/sit_base.svg'),
    IllustrationLayer('cough/upright_arrow.svg', move: Move(start: 0.2, seconds: 0.8, wipeUp: (218, 58))),
    IllustrationLayer(
      'cough/sit_mask.svg',
      move: Move(start: 0.7, seconds: 1.3, from: Offset.zero, toOpacity: 0, turns: 0.06, pivot: Offset(186, 58), curve: Curves.easeInOut),
    ),
    IllustrationLayer(_tick, move: Move.popIn(_tickAt, start: 2.1)),
  ]);

  static const coughPhone = Illustration('cough_phone', [
    IllustrationLayer('cough/bust_man.svg'),
    IllustrationLayer('cough/hand_phone.svg', move: Move.slideIn(Offset(120, 0), start: 0.2, seconds: 1.1)),
    IllustrationLayer('cough/measure.svg', move: Move.fadeIn(start: 1.3)),
    IllustrationLayer(
      'cough/mic_ring.svg',
      move: Move.fadeIn(start: 1.3),
      loop: Loop(LoopKind.pulse, pivot: Offset(230, 140)),
    ),
  ]);

  static const coughQuiet = Illustration('cough_quiet', [
    IllustrationLayer('cough/quiet_room.svg'),
    IllustrationLayer('cough/fan_blades.svg', move: Move(seconds: 1.6, turns: -3, pivot: Offset(66, 96), curve: Curves.decelerate)),
    IllustrationLayer('cough/talk_bubbles.svg', move: Move(start: 1.2, seconds: 0.4, toOpacity: 0)),
    IllustrationLayer('common/slash.svg', move: Move.wipe(32, 100, start: 0.5)),
    IllustrationLayer('common/slash.svg', offset: Offset(114, 0), move: Move.wipe(32, 100, start: 1.0)),
    IllustrationLayer('common/slash.svg', offset: Offset(228, 0), move: Move.wipe(32, 100, start: 1.5)),
    IllustrationLayer(_tick, offset: Offset(-120, 166), move: Move.popIn(_tickAt, start: 2.0)),
  ]);

  static const coughStrong = Illustration('cough_strong', length: 4.6, [
    IllustrationLayer('cough/bust_man_cough.svg'),
    IllustrationLayer('cough/hand_phone.svg'),
    IllustrationLayer('cough/cough_arcs.svg', loop: Loop(LoopKind.burst, seconds: 1)),
    IllustrationLayer('cough/dots.svg'),
    IllustrationLayer('cough/dot_lit.svg', move: Move.popIn(_dotAt, start: 0.5)),
    IllustrationLayer('cough/dot_lit.svg', offset: Offset(26, 0), move: Move.popIn(_dotAt, start: 1.3)),
    IllustrationLayer('cough/dot_lit.svg', offset: Offset(52, 0), move: Move.popIn(_dotAt, start: 2.1)),
    IllustrationLayer('cough/dot_lit.svg', offset: Offset(78, 0), move: Move.popIn(_dotAt, start: 2.9)),
    IllustrationLayer('cough/dot_lit.svg', offset: Offset(104, 0), move: Move.popIn(_dotAt, start: 3.7)),
  ]);
  static const _dotAt = Offset(236, 206);

  static const tooLoud = Illustration('quality_too_loud', [
    IllustrationLayer('cough/bust_man_cough.svg'),
    IllustrationLayer('cough/hand_phone.svg', move: Move(start: 0.4, seconds: 1.2, from: Offset(-50, 0), curve: Curves.easeInOut)),
    IllustrationLayer('cough/arrow_away.svg', move: Move.fadeIn(start: 0.2), loop: Loop(LoopKind.nudge, amount: 8)),
  ]);

  static const tooQuiet = Illustration('quality_too_quiet', [
    IllustrationLayer('cough/bust_man_cough.svg'),
    IllustrationLayer('cough/hand_phone.svg', move: Move(start: 0.4, seconds: 1.2, from: Offset(70, 0), curve: Curves.easeInOut)),
    IllustrationLayer('cough/arrow_closer.svg', move: Move.fadeIn(start: 0.2), loop: Loop(LoopKind.nudge, amount: -8)),
  ]);

  static const noise = Illustration('quality_noise', [
    IllustrationLayer('cough/quiet_room.svg'),
    IllustrationLayer('cough/fan_blades.svg', loop: Loop(LoopKind.spin, pivot: Offset(66, 96), seconds: 0.75)),
    IllustrationLayer('cough/talk_bubbles.svg', loop: Loop(LoopKind.wobble, pivot: Offset(180, 84), amount: 6, seconds: 0.75)),
  ]);

  static const silence = Illustration('silence', [IllustrationLayer('cough/stay_quiet.svg')]);

  static const xrayFile = Illustration('xray_pick_file', [
    IllustrationLayer('xray/file_list.svg'),
    IllustrationLayer(
      'xray/pointing_hand.svg',
      move: Move.slideIn(Offset(30, 70), start: 0.2, seconds: 0.8),
      loop: Loop(LoopKind.press, pivot: Offset(192, 141), seconds: 1.5),
    ),
  ]);

  static const xrayPhoto = Illustration('xray_photo_film', [
    IllustrationLayer('xray/light_box.svg'),
    IllustrationLayer('xray/phone_hands.svg', move: Move.slideIn(Offset(0, 60), start: 0.2, seconds: 1.0)),
    IllustrationLayer('xray/frame_corners.svg', move: Move.popIn(Offset(180, 188), start: 1.2)),
    IllustrationLayer(_tick, offset: Offset(0, 10), move: Move.popIn(_tickAt, start: 1.8)),
  ]);

  static const writeId = Illustration('finish_write_id', [
    IllustrationLayer('scenes/write_id_base.svg'),
    IllustrationLayer('scenes/write_id_text.svg', move: Move.wipe(154, 220, start: 0.3, seconds: 1.6, curve: Curves.linear)),
    IllustrationLayer('scenes/write_id_hand.svg', move: Move(start: 0.3, seconds: 1.6, from: Offset(-58, 0), curve: Curves.linear)),
  ]);

  static const homeStart = Illustration('home_start', [IllustrationLayer('scenes/start_participant.svg')]);

  static const welcome = Illustration('setup_welcome', [IllustrationLayer('scenes/welcome.svg')]);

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

  static const cameraOff = Illustration('permission_camera', [IllustrationLayer('permission/camera_off.svg')]);

  static const all = [
    coughSit,
    coughPhone,
    coughQuiet,
    coughStrong,
    tooLoud,
    tooQuiet,
    noise,
    silence,
    xrayFile,
    xrayPhoto,
    writeId,
    homeStart,
    welcome,
    allDone,
    noRecords,
    noLabsPending,
    nothingToExport,
    micOff,
    cameraOff,
  ];
}

/// Shows an [Illustration] at the full available width, playing its movements
/// once (and its loops for as long as it is visible). Change [playKey] to play
/// it again.
class IllustrationView extends StatefulWidget {
  const IllustrationView(this.illustration, {super.key, this.playKey, this.semanticLabel});

  final Illustration illustration;
  final Object? playKey;
  final String? semanticLabel;

  @override
  State<IllustrationView> createState() => _IllustrationViewState();
}

class _IllustrationViewState extends State<IllustrationView> with TickerProviderStateMixin {
  late final AnimationController _once = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: (widget.illustration.length * 1000).round()),
  );
  late final AnimationController _loop = AnimationController(vsync: this, duration: const Duration(seconds: 1));
  bool _off = false;

  bool get _hasLoops => widget.illustration.layers.any((l) => l.loop != null);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _off = Motion.off(context);
    if (_off) {
      _once.value = 1;
      _loop.stop();
    } else {
      if (_once.isDismissed) _once.forward();
      if (_hasLoops && !_loop.isAnimating) _loop.repeat(period: const Duration(seconds: 12));
    }
  }

  @override
  void didUpdateWidget(IllustrationView old) {
    super.didUpdateWidget(old);
    if (old.playKey != widget.playKey && !_off) _once.forward(from: 0);
  }

  @override
  void dispose() {
    _once.dispose();
    _loop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final picture = AspectRatio(
      aspectRatio: illustrationCanvas.aspectRatio,
      child: LayoutBuilder(
        builder: (context, box) {
          final k = box.maxWidth / illustrationCanvas.width;
          return ClipRect(
            child: AnimatedBuilder(
              animation: Listenable.merge([_once, _loop]),
              builder: (context, _) {
                final seconds = _once.value * widget.illustration.length;
                final loopSeconds = _loop.value * 12;
                return Stack(
                  children: [
                    for (final layer in widget.illustration.layers) _layer(layer, k, seconds, loopSeconds),
                  ],
                );
              },
            ),
          );
        },
      ),
    );
    final label = widget.semanticLabel;
    return label == null ? ExcludeSemantics(child: picture) : Semantics(image: true, label: label, child: picture);
  }

  Widget _layer(IllustrationLayer layer, double k, double seconds, double loopSeconds) {
    Widget child = SvgPicture.asset(
      layer.asset,
      width: illustrationCanvas.width * k,
      height: illustrationCanvas.height * k,
      clipBehavior: Clip.none,
    );
    final move = layer.move;
    var offset = layer.offset;
    if (move != null) {
      final t = move.progress(seconds);
      offset += move.from * (1 - t);
      final scale = move.fromScale + (1 - move.fromScale) * t;
      final opacity = move.fromOpacity + (move.toOpacity - move.fromOpacity) * t;
      if (move.wipeX != null || move.wipeUp != null) child = ClipRect(clipper: _Wipe(move, t, k), child: child);
      if (scale != 1 || move.turns != 0) {
        child = Transform(
          origin: move.pivot * k,
          transform: Matrix4.identity()
            ..rotateZ(move.turns * 2 * math.pi * t)
            ..scaleByDouble(scale, scale, 1, 1),
          child: child,
        );
      }
      if (opacity < 1) child = Opacity(opacity: opacity.clamp(0.0, 1.0), child: child);
    }
    final loop = layer.loop;
    if (loop != null && !_off) child = _looped(loop, child, k, loopSeconds);
    return Positioned(left: offset.dx * k, top: offset.dy * k, child: child);
  }

  Widget _looped(Loop loop, Widget child, double k, double seconds) {
    final phase = (seconds % loop.seconds) / loop.seconds;
    final wave = math.sin(phase * 2 * math.pi);
    switch (loop.kind) {
      case LoopKind.spin:
        return Transform.rotate(angle: phase * 2 * math.pi, origin: _centreOffset(loop.pivot, k), child: child);
      case LoopKind.pulse:
        return Opacity(
          opacity: 1 - phase,
          child: Transform.scale(scale: 0.7 + 1.3 * phase, origin: _centreOffset(loop.pivot, k), child: child),
        );
      case LoopKind.burst:
        return Opacity(
          opacity: math.sin(phase * math.pi),
          child: Transform.translate(offset: Offset((phase * 14 - 6) * k, 0), child: child),
        );
      case LoopKind.wobble:
        return Transform.rotate(angle: wave * loop.amount * math.pi / 180, origin: _centreOffset(loop.pivot, k), child: child);
      case LoopKind.nudge:
        return Transform.translate(offset: Offset((wave + 1) / 2 * loop.amount * k, 0), child: child);
      case LoopKind.press:
        final press = phase < 0.2 ? math.sin(phase / 0.2 * math.pi) : 0.0;
        return Transform.scale(scale: 1 - 0.06 * press, origin: _centreOffset(loop.pivot, k), child: child);
    }
  }

  /// Transform.rotate/scale take their origin relative to the child's centre.
  Offset _centreOffset(Offset pivot, double k) =>
      Offset(pivot.dx * k - illustrationCanvas.width * k / 2, pivot.dy * k - illustrationCanvas.height * k / 2);
}

class _Wipe extends CustomClipper<Rect> {
  _Wipe(this.move, this.t, this.k);

  final Move move;
  final double t;
  final double k;

  @override
  Rect getClip(Size size) {
    final x = move.wipeX;
    if (x != null) return Rect.fromLTRB(-size.width, -size.height, (x.$1 + (x.$2 - x.$1) * t) * k, size.height * 2);
    final y = move.wipeUp!;
    return Rect.fromLTRB(-size.width, (y.$1 + (y.$2 - y.$1) * t) * k, size.width * 2, size.height * 2);
  }

  @override
  bool shouldReclip(_Wipe old) => old.t != t || old.k != k;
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
