import 'package:material_ui/material_ui.dart';

/// Opening a screen: it fades in while sliding a short way from the right. Replaces
/// Android's default page change, which takes about half a second.
class QuickPageTransitionsBuilder extends PageTransitionsBuilder {
  const QuickPageTransitionsBuilder();

  @override
  Duration get transitionDuration => const Duration(milliseconds: 220);

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 160);

  static final _slide = Tween(begin: const Offset(0.08, 0), end: Offset.zero).chain(CurveTween(curve: Curves.easeOutCubic));
  static final _fade = CurveTween(curve: const Interval(0, 0.6, curve: Curves.easeOut));

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => FadeTransition(
    opacity: animation.drive(_fade),
    child: SlideTransition(position: animation.drive(_slide), child: RepaintBoundary(child: child)),
  );
}
