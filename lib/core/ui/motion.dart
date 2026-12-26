import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// The app's standard movements (STAGE5_PLAN §4.3). Every one of them jumps to
/// its end state when Android's "Remove animations" setting is on, and looping
/// ones never start then (widget tests run that way too).
abstract final class Motion {
  static const rise = Duration(milliseconds: 240);
  static const stagger = Duration(milliseconds: 20);
  static const pop = Duration(milliseconds: 200);
  static const open = Duration(milliseconds: 220);
  static const shake = Duration(milliseconds: 350);
  static const glow = Duration(milliseconds: 1400);
  static const tick = Duration(milliseconds: 350);
  static const celebrate = Duration(milliseconds: 700);
  static const countUp = Duration(milliseconds: 400);
  static const page = Duration(milliseconds: 200);
  static const breathe = Duration(milliseconds: 2400);

  static bool off(BuildContext context) => MediaQuery.maybeDisableAnimationsOf(context) ?? false;
}

/// Base for the one-shot movements: owns a controller and skips straight to the
/// end when animations are off.
abstract class _OneShotState<T extends StatefulWidget> extends State<T> with SingleTickerProviderStateMixin {
  late final AnimationController controller = AnimationController(vsync: this, duration: duration);
  bool _off = false;

  Duration get duration;

  bool get startAtEnd => false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final off = Motion.off(context);
    if (off == _off && controller.status != AnimationStatus.dismissed) return;
    _off = off;
    if (off || startAtEnd) {
      controller.value = 1;
    } else if (controller.status == AnimationStatus.dismissed) {
      onFirstShown();
    }
  }

  void onFirstShown() {}

  void play() {
    if (_off) {
      controller.value = 1;
    } else {
      controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }
}

/// Cards and list items appearing: fade in and move up 16 px. [index] staggers
/// items by 20 ms (capped, so long lists don't keep the worker waiting).
class Rise extends StatefulWidget {
  const Rise({super.key, this.index = 0, required this.child});

  final int index;
  final Widget child;

  @override
  State<Rise> createState() => _RiseState();
}

class _RiseState extends _OneShotState<Rise> {
  Duration get _delay => Motion.stagger * math.min(widget.index, 5);

  @override
  Duration get duration => Motion.rise + _delay;

  @override
  void onFirstShown() => controller.forward();

  @override
  Widget build(BuildContext context) {
    final start = _delay.inMilliseconds / duration.inMilliseconds;
    final t = CurvedAnimation(parent: controller, curve: Interval(start, 1, curve: Curves.easeOutCubic));
    return AnimatedBuilder(
      animation: t,
      child: RepaintBoundary(child: widget.child),
      builder: (context, child) => Opacity(
        opacity: t.value,
        child: Transform.translate(offset: Offset(0, 16 * (1 - t.value)), child: child),
      ),
    );
  }
}

/// A chosen answer or ticked box: scale 1 → 1.06 → 1 whenever [trigger] changes.
class Pop extends StatefulWidget {
  const Pop({super.key, required this.trigger, required this.child});

  final Object? trigger;
  final Widget child;

  @override
  State<Pop> createState() => _PopState();
}

class _PopState extends _OneShotState<Pop> {
  static final _scale = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 1, end: 1.06), weight: 40),
    TweenSequenceItem(tween: Tween(begin: 1.06, end: 1), weight: 60),
  ]);

  @override
  Duration get duration => Motion.pop;

  @override
  bool get startAtEnd => true;

  @override
  void didUpdateWidget(Pop old) {
    super.didUpdateWidget(old);
    if (old.trigger != widget.trigger) play();
  }

  @override
  Widget build(BuildContext context) =>
      ScaleTransition(scale: _scale.animate(CurvedAnimation(parent: controller, curve: Curves.easeOut)), child: widget.child);
}

/// A follow-up question opening or closing under its parent: size + fade.
class Reveal extends StatefulWidget {
  const Reveal({super.key, required this.visible, required this.child});

  final bool visible;
  final Widget child;

  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: Motion.open, value: widget.visible ? 1 : 0);

  @override
  void didUpdateWidget(Reveal old) {
    super.didUpdateWidget(old);
    if (old.visible == widget.visible) return;
    if (Motion.off(context)) {
      _c.value = widget.visible ? 1 : 0;
    } else {
      widget.visible ? _c.forward() : _c.reverse();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        if (_c.isDismissed) return const SizedBox.shrink();
        final t = Curves.easeInOutCubic.transform(_c.value);
        return ClipRect(
          child: Align(
            alignment: Alignment.topCenter,
            heightFactor: t,
            child: Opacity(opacity: t, child: widget.child),
          ),
        );
      },
    );
  }
}

/// Wrong PIN, or tapping a disabled Next: a small left-right shake each time
/// [trigger] changes.
class Shake extends StatefulWidget {
  const Shake({super.key, required this.trigger, required this.child});

  final Object? trigger;
  final Widget child;

  @override
  State<Shake> createState() => _ShakeState();
}

class _ShakeState extends _OneShotState<Shake> {
  @override
  Duration get duration => Motion.shake;

  @override
  bool get startAtEnd => true;

  @override
  void didUpdateWidget(Shake old) {
    super.didUpdateWidget(old);
    if (old.trigger != widget.trigger) play();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: controller,
    child: widget.child,
    builder: (context, child) {
      final t = controller.value;
      return Transform.translate(offset: Offset(math.sin(t * math.pi * 6) * 10 * (1 - t), 0), child: child);
    },
  );
}

/// A missing answer after tapping a disabled Next: scrolls into view and shows
/// an amber ring that fades out, each time [trigger] changes.
class Glow extends StatefulWidget {
  const Glow({super.key, required this.trigger, required this.child, this.radius = AppRadii.card});

  final Object? trigger;
  final Widget child;
  final double radius;

  @override
  State<Glow> createState() => _GlowState();
}

class _GlowState extends _OneShotState<Glow> {
  @override
  Duration get duration => Motion.glow;

  @override
  bool get startAtEnd => true;

  @override
  void didUpdateWidget(Glow old) {
    super.didUpdateWidget(old);
    if (old.trigger == widget.trigger) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Scrollable.ensureVisible(context, alignment: 0.2, duration: Motion.off(context) ? Duration.zero : Motion.open);
    });
    if (!Motion.off(context)) controller.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: controller,
    child: widget.child,
    builder: (context, child) {
      final strength = 1 - Curves.easeIn.transform(controller.value);
      return DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(widget.radius),
          border: strength > 0 ? Border.all(color: AppColors.glow.withValues(alpha: strength), width: 3) : null,
          boxShadow: strength > 0
              ? [BoxShadow(color: AppColors.glow.withValues(alpha: 0.45 * strength), blurRadius: 14, spreadRadius: 2)]
              : null,
        ),
        child: child,
      );
    },
  );
}

/// Success: a green disc with a tick that is drawn in. Plays when first shown,
/// and again when [trigger] changes.
class DrawTick extends StatefulWidget {
  const DrawTick({super.key, this.size = 56, this.trigger, this.color = AppColors.good});

  final double size;
  final Object? trigger;
  final Color color;

  @override
  State<DrawTick> createState() => _DrawTickState();
}

class _DrawTickState extends _OneShotState<DrawTick> {
  @override
  Duration get duration => Motion.tick;

  @override
  void onFirstShown() => controller.forward();

  @override
  void didUpdateWidget(DrawTick old) {
    super.didUpdateWidget(old);
    if (old.trigger != widget.trigger) play();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: controller,
    builder: (context, _) => CustomPaint(
      size: Size.square(widget.size),
      painter: _TickPainter(Curves.easeOutCubic.transform(controller.value), widget.color),
    ),
  );
}

class _TickPainter extends CustomPainter {
  _TickPainter(this.t, this.color);

  final double t;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.shortestSide / 2;
    final c = size.center(Offset.zero);
    canvas.drawCircle(c, r * (0.6 + 0.4 * math.min(1, t * 2)), Paint()..color = color.withValues(alpha: math.min(1, t * 2)));
    _paintTick(canvas, c, r, ((t - 0.3) / 0.7).clamp(0.0, 1.0));
  }

  @override
  bool shouldRepaint(_TickPainter old) => old.t != t || old.color != color;
}

/// The white tick on a disc of radius [r], drawn up to [progress] (0–1).
void _paintTick(Canvas canvas, Offset c, double r, double progress) {
  if (progress <= 0) return;
  final tick = Path()
    ..moveTo(c.dx - r * 0.42, c.dy + r * 0.02)
    ..lineTo(c.dx - r * 0.12, c.dy + r * 0.32)
    ..lineTo(c.dx + r * 0.45, c.dy - r * 0.3);
  final drawn = Path();
  for (final m in tick.computeMetrics()) {
    drawn.addPath(m.extractPath(0, m.length * progress), Offset.zero);
  }
  canvas.drawPath(
    drawn,
    Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.18
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round,
  );
}

/// A bigger success, once per unlock: the green disc pops in and gets its tick,
/// rings ripple outwards, dots and plus signs burst out and stay, then [child] rises in below.
class Celebrate extends StatefulWidget {
  const Celebrate({super.key, required this.size, required this.child});

  final double size;
  final Widget child;

  @override
  State<Celebrate> createState() => _CelebrateState();
}

class _CelebrateState extends _OneShotState<Celebrate> {
  @override
  Duration get duration => Motion.celebrate;

  @override
  void onFirstShown() => controller.forward();

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: controller,
    child: widget.child,
    builder: (context, child) {
      final text = const Interval(0.35, 0.7, curve: Curves.easeOutCubic).transform(controller.value);
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RepaintBoundary(child: CustomPaint(size: Size.square(widget.size), painter: _CelebratePainter(controller.value))),
          Opacity(
            opacity: text,
            child: Transform.translate(offset: Offset(0, 20 * (1 - text)), child: child),
          ),
        ],
      );
    },
  );
}

class _CelebratePainter extends CustomPainter {
  _CelebratePainter(this.t);

  final double t;

  /// Angle (degrees, 0 = right, clockwise), distance (1 = edge), size, plus sign or dot, colour.
  static const _bits = [
    (-90.0, 0.92, 0.030, false, AppColors.glow),
    (-45.0, 0.92, 0.046, true, AppColors.primary),
    (0.0, 0.92, 0.030, false, AppColors.good),
    (45.0, 0.92, 0.046, true, AppColors.glow),
    (90.0, 0.92, 0.030, false, AppColors.primary),
    (135.0, 0.92, 0.046, true, AppColors.good),
    (180.0, 0.92, 0.030, false, AppColors.glow),
    (225.0, 0.92, 0.046, true, AppColors.primary),
  ];

  static double _part(double t, double from, double to, [Curve curve = Curves.easeOutCubic]) =>
      Interval(from, to, curve: curve).transform(t);

  @override
  void paint(Canvas canvas, Size size) {
    final half = size.shortestSide / 2;
    final c = size.center(Offset.zero);
    final disc = half * 0.42;

    canvas.drawCircle(c, half * 0.74 * _part(t, 0.16, 0.56), Paint()..color = AppColors.good.withValues(alpha: 0.07));
    canvas.drawCircle(c, half * 0.57 * _part(t, 0.13, 0.49), Paint()..color = AppColors.good.withValues(alpha: 0.11));

    for (final start in [0.22, 0.42]) {
      final p = _part(t, start, start + 0.55);
      if (p <= 0 || p >= 1) continue;
      canvas.drawCircle(
        c,
        disc + (half - disc) * p,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = half * 0.03 * (1 - p) + 0.5
          ..color = AppColors.good.withValues(alpha: 0.45 * (1 - p)),
      );
    }

    canvas.drawCircle(c, disc * _part(t, 0.1, 0.42, Curves.easeOutBack), Paint()..color = AppColors.good);
    _paintTick(canvas, c, disc, _part(t, 0.27, 0.55, Curves.easeInOutCubic));

    for (final (i, (angle, distance, bit, plus, color)) in _bits.indexed) {
      final start = 0.3 + 0.03 * (i % 2);
      final out = _part(t, start, start + 0.45);
      if (out <= 0) continue;
      final at = c + Offset.fromDirection(angle * math.pi / 180, half * (0.45 + (distance - 0.45) * out));
      final r = half * bit * _part(t, start, start + 0.5, Curves.easeOutBack);
      final paint = Paint()..color = color;
      if (plus) {
        paint
          ..strokeWidth = r * 0.55
          ..strokeCap = StrokeCap.round;
        final turn = (1 - out) * math.pi / 2;
        for (final a in [turn, turn + math.pi / 2]) {
          final arm = Offset.fromDirection(a, r);
          canvas.drawLine(at - arm, at + arm, paint);
        }
      } else {
        canvas.drawCircle(at, r, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_CelebratePainter old) => old.t != t;
}

/// Home numbers: count from 0 (or the previous value) up to [value].
class CountUp extends StatelessWidget {
  const CountUp({super.key, required this.value, this.style});

  final int value;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: value.toDouble()),
    duration: Motion.off(context) ? Duration.zero : Motion.countUp,
    curve: Curves.easeOutCubic,
    builder: (context, v, _) => Text('${v.round()}', style: style),
  );
}

/// Moving between steps: the new page slides in from the side it lies on.
class PageSlide extends StatefulWidget {
  const PageSlide({super.key, required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  State<PageSlide> createState() => _PageSlideState();
}

class _PageSlideState extends State<PageSlide> {
  int _direction = 1;

  @override
  void didUpdateWidget(PageSlide old) {
    super.didUpdateWidget(old);
    if (old.index != widget.index) _direction = widget.index > old.index ? 1 : -1;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: Motion.off(context) ? Duration.zero : Motion.page,
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      layoutBuilder: (current, previous) => Stack(alignment: Alignment.topCenter, children: [...previous, ?current]),
      transitionBuilder: (child, animation) {
        final incoming = child.key == ValueKey(widget.index);
        final from = Offset(incoming ? 0.25 * _direction : -0.25 * _direction, 0);
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(position: Tween(begin: from, end: Offset.zero).animate(animation), child: child),
        );
      },
      child: KeyedSubtree(key: ValueKey(widget.index), child: widget.child),
    );
  }
}

/// The record button while waiting: a soft ring keeps expanding behind [child].
class Breathe extends StatefulWidget {
  const Breathe({super.key, required this.child, this.color = AppColors.bad, this.active = true});

  final Widget child;
  final Color color;
  final bool active;

  @override
  State<Breathe> createState() => _BreatheState();
}

class _BreatheState extends State<Breathe> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: Motion.breathe);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _update();
  }

  @override
  void didUpdateWidget(Breathe old) {
    super.didUpdateWidget(old);
    _update();
  }

  void _update() {
    final run = widget.active && !Motion.off(context);
    if (run && !_c.isAnimating) {
      _c.repeat();
    } else if (!run && _c.isAnimating) {
      _c
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    child: widget.child,
    builder: (context, child) {
      final t = _c.value;
      return Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          if (_c.isAnimating)
            Transform.scale(
              scale: 1 + 0.35 * Curves.easeOut.transform(t),
              child: DecoratedBox(
                decoration: BoxDecoration(shape: BoxShape.circle, color: widget.color.withValues(alpha: 0.28 * (1 - t))),
                child: Opacity(opacity: 0, child: child),
              ),
            ),
          child!,
        ],
      );
    },
  );
}
