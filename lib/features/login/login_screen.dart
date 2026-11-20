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

final workersProvider = StreamProvider<List<WorkerRow>>((ref) => ref.watch(workerRepositoryProvider).watchAll());

/// "AI4TB Collect, signed out": the device's own stamp for logging sign-in attempts.
Future<AuditStamp> deviceStamp(WidgetRef ref, String workerId) async {
  final context = await ref.read(appContextProvider.future);
  return AuditStamp(operatorId: workerId, deviceId: context.deviceId, appVersion: context.appVersion, reason: null);
}

/// Who is collecting today: pick your name, type your PIN. Also the lock screen
/// (the last person is preselected; anyone else can sign in to switch).
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  String? _selected;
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

  String? get _lastWorkerId => switch (ref.read(authProvider).value) {
    SignedOut(:final lastWorkerId) => lastWorkerId,
    _ => null,
  };

  void _select(WorkerRow w) {
    setState(() {
      _selected = w.id;
      _message = null;
      _error = false;
      _reset++;
    });
    _startLock(w.lockedUntil);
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

  Future<void> _check(String pin) async {
    final id = _selected;
    if (id == null) return;
    setState(() => _checking = true);
    final l10n = AppLocalizations.of(context);
    final result = await ref.read(workerRepositoryProvider).checkPin(id, pin, await deviceStamp(ref, id), previous: _lastWorkerId);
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
    final workers = [...?ref.watch(workersProvider).value?.where((w) => w.active)];
    final site = ref.watch(appContextProvider).value?.siteCode;
    if (_selected == null && workers.isNotEmpty) {
      final preferred = workers.where((w) => w.id == _lastWorkerId).firstOrNull ?? (workers.length == 1 ? workers.single : null);
      if (preferred != null) WidgetsBinding.instance.addPostFrameCallback((_) => mounted && _selected == null ? _select(preferred) : null);
    }
    final selected = workers.where((w) => w.id == _selected).firstOrNull;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          children: [
            Row(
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
            if (_welcome case final w?)
              _Welcome(worker: w)
            else ...[
              const SizedBox(height: 28),
              Text(l10n.loginWho, style: text.headlineSmall),
              const SizedBox(height: 14),
              LayoutBuilder(
                builder: (context, box) {
                  final width = (box.maxWidth - 12) / 2;
                  return Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      for (final (i, w) in workers.indexed)
                        Rise(
                          index: i,
                          child: SizedBox(
                            width: width,
                            child: _WorkerCard(worker: w, selected: w.id == _selected, onTap: () => _select(w)),
                          ),
                        ),
                    ],
                  );
                },
              ),
              if (selected != null) ...[
                const SizedBox(height: 26),
                Text(l10n.loginPinFor(selected.displayName), textAlign: TextAlign.center, style: text.titleMedium),
                const SizedBox(height: 14),
                PinPad(
                  key: ValueKey('pin_${selected.id}'),
                  length: WorkerRoles.pinLength(selected.role),
                  enabled: !_checking && _lockedUntil == null,
                  shake: _shake,
                  resetKey: _reset,
                  message: _lockedUntil != null
                      ? l10n.loginLockedFor(_wait(_lockedUntil!))
                      : _checking
                      ? l10n.loginChecking
                      : _message ?? l10n.loginEnterPin('${WorkerRoles.pinLength(selected.role)}'),
                  messageIsError: _lockedUntil != null || (_error && !_checking),
                  onComplete: _check,
                ),
                Text(l10n.loginForgot, textAlign: TextAlign.center, style: text.bodySmall),
                if (selected.role == WorkerRoles.admin)
                  TextButton.icon(
                    onPressed: _checking ? null : () => _useRecoveryCode(selected),
                    icon: const Icon(Icons.key_rounded),
                    label: Text(l10n.loginUseRecovery),
                  ),
              ],
            ],
          ],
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

class _WorkerCard extends StatelessWidget {
  const _WorkerCard({required this.worker, required this.selected, required this.onTap});

  final WorkerRow worker;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    button: true,
    child: Material(
      color: selected ? AppColors.primaryWash : AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.button),
        side: BorderSide(color: selected ? AppColors.primary : AppColors.lineStrong, width: 2),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.button),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              WorkerAvatar(name: worker.displayName, role: worker.role),
              const SizedBox(height: 8),
              Text(worker.displayName, style: Theme.of(context).textTheme.titleMedium),
              RoleBadge(role: worker.role),
            ],
          ),
        ),
      ),
    ),
  );
}

class _Welcome extends StatelessWidget {
  const _Welcome({required this.worker});

  final WorkerRow worker;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(top: 60),
      child: Column(
        children: [
          const DrawTick(size: 112),
          const SizedBox(height: 18),
          Text(l10n.loginWelcome(worker.displayName), textAlign: TextAlign.center, style: text.headlineSmall),
          const SizedBox(height: 8),
          Text(l10n.loginAutoLockNote, textAlign: TextAlign.center, style: text.bodyMedium?.copyWith(color: AppColors.inkSoft)),
        ],
      ),
    );
  }
}
