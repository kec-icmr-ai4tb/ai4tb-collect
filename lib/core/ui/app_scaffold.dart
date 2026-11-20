import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../auth/auth_controller.dart';
import '../context/app_context.dart';
import '../i18n/app_localizations.dart';
import '../i18n/language_switch.dart';
import '../theme/app_theme.dart';
import 'motion.dart';

/// The frame every screen uses: top bar with the language switch, and the red
/// banner while entries are test data. While the login screen covers the app,
/// Android's back button does nothing here.
class AppScaffold extends ConsumerWidget {
  const AppScaffold({super.key, required this.body, this.title, this.showBack = true, this.actions = const []});

  final Widget body;
  final Widget? title;
  final bool showBack;

  /// Shown in the top bar before the language switch.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appContext = ref.watch(appContextProvider).value;
    final signedIn = ref.watch(signedInWorkerProvider) != null;
    return PopScope(
      canPop: signedIn,
      child: Scaffold(
        appBar: AppBar(
          title: title,
          automaticallyImplyLeading: showBack,
          titleSpacing: showBack ? null : 4,
          actions: [...actions, const LanguageSwitch()],
        ),
        body: SafeArea(
          child: Column(
            children: [
              if (appContext?.isTest ?? false) TestBanner(registered: appContext!.registered),
              Expanded(child: body),
            ],
          ),
        ),
      ),
    );
  }
}

/// The red banner while entries are test data, with slowly moving diagonal stripes
/// (still when animations are off). The words stay readable either way.
class TestBanner extends StatefulWidget {
  const TestBanner({super.key, required this.registered});

  final bool registered;

  @override
  State<TestBanner> createState() => _TestBannerState();
}

class _TestBannerState extends State<TestBanner> with SingleTickerProviderStateMixin {
  late final AnimationController _move = AnimationController(vsync: this, duration: const Duration(seconds: 3));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (Motion.off(context)) {
      _move.stop();
    } else if (!_move.isAnimating) {
      _move.repeat();
    }
  }

  @override
  void dispose() {
    _move.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return CustomPaint(
      painter: _Stripes(_move),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: AppSizes.gutter, vertical: 6),
        child: Text(
          widget.registered ? l10n.testModeBanner : l10n.testDataBanner,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16),
        ),
      ),
    );
  }
}

class _Stripes extends CustomPainter {
  _Stripes(this.move) : super(repaint: move);

  final Animation<double> move;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = AppColors.testBanner);
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    const gap = 28.0;
    final shift = move.value * gap;
    final paint = Paint()..color = const Color(0xFFB71C1C);
    for (var x = -size.height - gap + shift; x < size.width + gap; x += gap) {
      canvas.drawPath(
        Path()
          ..moveTo(x, size.height)
          ..lineTo(x + 12, size.height)
          ..lineTo(x + 12 + size.height, 0)
          ..lineTo(x + size.height, 0)
          ..close(),
        paint,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Stripes old) => false;
}
