import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// The app's logo: the same white lungs on blue as the launcher icon. The shapes match
/// `android/app/src/main/res/drawable/ic_launcher_foreground.xml`; change both together.
class AppMark extends StatelessWidget {
  const AppMark({super.key, this.size = 52});

  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(size: Size.square(size), painter: const _LungsPainter());
}

class _LungsPainter extends CustomPainter {
  const _LungsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(side * 0.22)),
      Paint()..color = AppColors.primary,
    );
    canvas
      ..translate(size.width / 2, size.height / 2)
      ..scale(side / 90)
      ..translate(-54, -54);
    final white = Paint()..color = Colors.white;
    canvas
      ..drawPath(
        Path()
          ..moveTo(48, 40)
          ..cubicTo(42, 36, 33, 40, 29, 50)
          ..cubicTo(25, 60, 24, 72, 27, 79)
          ..cubicTo(30, 85, 40, 84, 48, 80)
          ..close(),
        white,
      )
      ..drawPath(
        Path()
          ..moveTo(60, 40)
          ..cubicTo(66, 36, 75, 40, 79, 50)
          ..cubicTo(83, 60, 84, 72, 81, 79)
          ..cubicTo(78, 85, 68, 84, 60, 80)
          ..close(),
        white,
      )
      ..drawPath(
        Path()
          ..moveTo(54, 24)
          ..lineTo(54, 44)
          ..quadraticBezierTo(54, 47, 48, 48)
          ..moveTo(54, 44)
          ..quadraticBezierTo(54, 47, 60, 48),
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
  }

  @override
  bool shouldRepaint(_LungsPainter old) => false;
}
