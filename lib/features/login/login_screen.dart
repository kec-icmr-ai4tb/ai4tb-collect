import 'dart:async';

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
import '../../core/i18n/language_switch.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui/app_icons.dart';
import '../../core/ui/motion.dart';
import '../../core/ui/pin_pad.dart';
import 'people_widgets.dart';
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
          await Future<void>.delayed(const Duration(milliseconds: 900));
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
    if (recovered != null && mounted) ref.read(authProvider.notifier).signIn(recovered);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final user = ref.watch(appUserProvider).value;
    final site = ref.watch(appContextProvider).value?.siteCode;
    if (user != null && _lockChecked != user.id) {
      _lockChecked = user.id;
      WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? _startLock(user.lockedUntil) : null);
    }

    const headerHeight = 52.0;
    final header = SizedBox(
      height: headerHeight,
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(16)),
            child: Icon(AppIcons.named('step_cough'), color: Colors.white, size: 32),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.appTitle, style: text.titleLarge),
                if (site != null) Text(siteName(l10n, site), style: text.bodySmall),
              ],
            ),
          ),
          const LanguageSwitch(onLight: true),
        ],
      ),
    );

    final Widget content;
    if (_welcome != null) {
      content = const _Welcome();
    } else if (user != null) {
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
                : _checking
                ? l10n.loginChecking
                : _message ?? l10n.loginEnterPin('${WorkerRoles.pinLength}'),
            messageIsError: _lockedUntil != null || (_error && !_checking),
            onComplete: (pin) => _check(user, pin),
          ),
          Text(l10n.loginForgot, textAlign: TextAlign.center, style: text.bodySmall),
          TextButton.icon(
            onPressed: _checking ? null : () => _useRecoveryCode(user),
            icon: const Icon(Icons.key_rounded),
            label: Text(l10n.loginUseRecovery),
          ),
        ],
      );
    } else {
      content = const SizedBox.shrink();
    }

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, box) => SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: box.maxHeight - 44),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  header,
                  content,
                  const SizedBox(height: headerHeight),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  static String _wait(DateTime until) {
    final left = until.difference(DateTime.now());
    final s = left.inSeconds < 0 ? 0 : left.inSeconds + 1;
    return '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
  }
}

class _Welcome extends StatelessWidget {
  const _Welcome();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Column(
      children: [
        const DrawTick(size: 112),
        const SizedBox(height: 18),
        Text(l10n.loginWelcomeTitle, textAlign: TextAlign.center, style: text.headlineMedium),
        const SizedBox(height: 8),
        Text(
          l10n.loginAutoLockNote,
          textAlign: TextAlign.center,
          style: text.bodyMedium?.copyWith(color: AppColors.inkSoft),
        ),
      ],
    );
  }
}
