import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../context/app_context.dart';
import '../db/audit_repository.dart';
import '../db/db_providers.dart';
import 'auth_controller.dart';

/// Locks after this long without a touch.
const idleLockAfter = Duration(minutes: 5);

/// Locks on return if the app was in the background at least this long.
const backgroundLockAfter = Duration(minutes: 1);

/// Reasons the app must not lock right now (a recording is running, or the phone's
/// file picker or camera is open for an X-ray).
class AutoLockHolds extends Notifier<Set<String>> {
  @override
  Set<String> build() => const {};

  void hold(String reason) {
    if (ref.mounted) state = {...state, reason};
  }

  void release(String reason) {
    if (ref.mounted) state = {...state}..remove(reason);
  }
}

final autoLockHoldsProvider = NotifierProvider<AutoLockHolds, Set<String>>(AutoLockHolds.new);

/// Tests replace the clock.
final autoLockClockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Runs [action] (e.g. the X-ray file picker) without the app locking meanwhile.
Future<T> withoutAutoLock<T>(WidgetRef ref, String reason, Future<T> Function() action) async {
  ref.read(autoLockHoldsProvider.notifier).hold(reason);
  try {
    return await action();
  } finally {
    ref.read(autoLockHoldsProvider.notifier).release(reason);
  }
}

/// Locks the app after [idleLockAfter] without a touch, and on return after at least
/// [backgroundLockAfter] in the background, but never while something holds it off.
/// The screen underneath is kept; signing in again returns to it.
class AutoLock extends ConsumerStatefulWidget {
  const AutoLock({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<AutoLock> createState() => _AutoLockState();
}

class _AutoLockState extends ConsumerState<AutoLock> {
  Timer? _idle;
  DateTime? _backgroundSince;
  late final AppLifecycleListener _lifecycle;

  DateTime _now() => ref.read(autoLockClockProvider)();

  bool get _signedIn => ref.read(authProvider).value is SignedIn;

  bool get _held => ref.read(autoLockHoldsProvider).isNotEmpty;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onHide: _wentAway, onShow: _cameBack);
    _restart();
  }

  @override
  void dispose() {
    _idle?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  void _restart() {
    _idle?.cancel();
    _idle = Timer(idleLockAfter, _idleReached);
  }

  void _idleReached() {
    if (_held) {
      _restart();
    } else {
      unawaited(_lock());
    }
  }

  void _wentAway() => _backgroundSince ??= _now();

  void _cameBack() {
    final since = _backgroundSince;
    _backgroundSince = null;
    if (since != null && _now().difference(since) >= backgroundLockAfter && !_held) {
      unawaited(_lock());
    } else {
      _restart();
    }
  }

  Future<void> _lock() async {
    if (!_signedIn) return;
    final context = await ref.read(appContextProvider.future);
    if (!mounted || !_signedIn) return;
    ref.read(authProvider.notifier).lock();
    await ref.read(workerRepositoryProvider).logEvent(AuditStamp.of(context, null), AuditActions.autoLocked);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(authProvider, (_, next) {
      if (next.value is SignedIn) _restart();
    });
    return Listener(behavior: HitTestBehavior.translucent, onPointerDown: (_) => _restart(), child: widget.child);
  }
}
