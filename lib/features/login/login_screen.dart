import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/auth/auth_controller.dart';
import '../../core/auth/roles.dart';
import '../../core/context/app_context.dart';
import '../../core/db/app_database.dart';
import '../../core/db/audit_repository.dart';
import '../../core/db/db_providers.dart';
import '../../core/db/worker_repository.dart';
import '../../core/i18n/app_localizations.dart';
import '../../core/ui/app_mark.dart';
import '../../core/ui/illustrations.dart';
import '../../core/ui/motion.dart';
import '../../core/ui/pin_pad.dart';
import 'recovery_screen.dart';

/// The app's one user: the person created in the setup wizard.
final appUserProvider = FutureProvider<WorkerRow?>((ref) async {
  final repo = ref.watch(workerRepositoryProvider);
  final context = await ref.watch(appContextProvider.future);
  await repo.setDefaultPinOnce(deviceId: context.deviceId, appVersion: context.appVersion);
  return repo.appUser();
});

/// "AI4TB Collect, signed out": the device's own stamp for logging sign-in attempts.
Future<AuditStamp> deviceStamp(WidgetRef ref, String workerId) async {
  final context = await ref.read(appContextProvider.future);
  return AuditStamp(operatorId: workerId, deviceId: context.deviceId, appVersion: context.appVersion, reason: null);
}

/// The PIN screen, on opening the app and after it locks itself.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  static const _welcomeTime = Duration(milliseconds: 800);

  String? _lockChecked;
  bool _checking = false;
  String? _message;
  bool _error = false;
  int _shake = 0;
  int _reset = 0;
  DateTime? _lockedUntil;
  Timer? _timer;
  WorkerRow? _welcome;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startLock(DateTime? until) {
    _timer?.cancel();
    if (until == null || !until.isAfter(DateTime.now())) {
      setState(() => _lockedUntil = null);
      return;
    }
    setState(() => _lockedUntil = until);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      if (!_lockedUntil!.isAfter(DateTime.now())) {
        t.cancel();
        setState(() {
          _lockedUntil = null;
          _message = null;
          _error = false;
        });
      } else {
        setState(() {});
      }
    });
  }

  Future<void> _check(WorkerRow user, String pin) async {
    final id = user.id;
    setState(() => _checking = true);
    final l10n = AppLocalizations.of(context);
    final result = await ref.read(workerRepositoryProvider).checkPin(id, pin, await deviceStamp(ref, id));
    if (!mounted) return;
    setState(() {
      _checking = false;
      _reset++;
    });
    switch (result) {
      case PinOk(:final worker):
        setState(() => _welcome = worker);
        if (Motion.off(context)) {
          ref.read(authProvider.notifier).signIn(worker);
        } else {
          await Future<void>.delayed(_welcomeTime);
          if (mounted) ref.read(authProvider.notifier).signIn(worker);
        }
      case PinWrong(:final triesLeft):
        setState(() {
          _shake++;
          _error = true;
          _message = l10n.loginWrongPin('$triesLeft');
        });
      case PinLocked(:final until):
        setState(() {
          _shake++;
          _error = true;
        });
        _startLock(until);
    }
  }

  Future<void> _useRecoveryCode(WorkerRow admin) async {
    final recovered = await Navigator.of(context).push<WorkerRow>(MaterialPageRoute(builder: (_) => RecoveryScreen(admin: admin)));
    if (recovered == null || !mounted) return;
    // The code also ends a lock after wrong PINs; don't show that lock again at the next sign-in.
    ref.invalidate(appUserProvider);
    ref.read(authProvider.notifier).signIn(recovered);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final user = ref.watch(appUserProvider).value;
    if (user != null && _lockChecked != user.id) {
      _lockChecked = user.id;
      WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? _startLock(user.lockedUntil) : null);
    }

    final header = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 52),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const AppMark(key: ValueKey('app_mark')),
          const SizedBox(width: 12),
          Flexible(child: Text(l10n.appTitle, style: text.titleLarge)),
        ],
      ),
    );

    final Widget content;
    if (user != null) {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.loginWelcomeTitle, textAlign: TextAlign.center, style: text.headlineMedium),
          const SizedBox(height: 18),
          PinPad(
            key: const ValueKey('pin_pad'),
            length: WorkerRoles.pinLength,
            enabled: !_checking && _lockedUntil == null,
            shake: _shake,
            resetKey: _reset,
            message: _lockedUntil != null
                ? l10n.loginLockedFor(_wait(_lockedUntil!))
                : _message ?? l10n.loginEnterPin('${WorkerRoles.pinLength}'),
            messageIsError: _lockedUntil != null || (_error && !_checking),
            onComplete: (pin) => _check(user, pin),
          ),
          TextButton(
            key: const ValueKey('forgot_pin'),
            onPressed: _checking ? null : () => _useRecoveryCode(user),
            child: Text(l10n.loginForgot),
          ),
        ],
      );
    } else {
      content = const SizedBox.shrink();
    }

    final pinScreen = Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, box) => SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: box.maxHeight - 44),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    header,
                    Expanded(child: user == null ? const SizedBox.shrink() : const _Picture()),
                    content,
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return Stack(
      children: [
        ExcludeSemantics(
          excluding: _welcome != null,
          child: TickerMode(enabled: _welcome == null, child: pinScreen),
        ),
        if (_welcome != null) TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: Motion.off(context) ? Duration.zero : Motion.page,
          curve: Curves.easeOut,
          builder: (context, opacity, child) => Opacity(opacity: opacity, child: child),
          child: Scaffold(
            body: SizedBox.expand(
              child: Stack(
                children: [
                  const Positioned.fill(child: Center(child: _Welcome())),
                  SafeArea(child: Padding(padding: const EdgeInsets.all(20), child: header)),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  static String _wait(DateTime until) {
    final left = until.difference(DateTime.now());
    final s = left.inSeconds < 0 ? 0 : left.inSeconds + 1;
    return '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
  }
}

/// The picture in the space left above the PIN pad; left out when there is little space
/// (small phone, large font). Positioned, so it never makes the screen taller.
class _Picture extends StatelessWidget {
  const _Picture();

  static const _margin = 16.0;
  static const _minHeight = 110.0;
  static const _maxHeight = 290.0;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Positioned.fill(
        child: LayoutBuilder(
          builder: (context, box) {
            final height = math.min(box.maxHeight - 2 * _margin, _maxHeight);
            if (height < _minHeight) return const SizedBox.shrink();
            return Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxHeight: height),
                child: const IllustrationView(Illustrations.collect),
              ),
            );
          },
        ),
      ),
    ],
  );
}

/// Shown for a moment after the right PIN, in the middle of the whole screen.
class _Welcome extends StatelessWidget {
  const _Welcome();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Celebrate(
        size: math.min(330, MediaQuery.sizeOf(context).height * 0.36 / MediaQuery.textScalerOf(context).scale(1)),
        child: Text(l10n.loginWelcomeTitle, textAlign: TextAlign.center, style: text.headlineMedium),
      ),
    );
  }
}
