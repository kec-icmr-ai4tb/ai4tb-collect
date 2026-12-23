import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/auth/auth_controller.dart';
import '../../core/auth/roles.dart';
import '../../core/db/db_providers.dart';
import '../../core/db/worker_repository.dart';
import '../../core/i18n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui/app_scaffold.dart';
import '../../core/ui/message_banner.dart';
import '../../core/ui/pin_pad.dart';
import '../login/people_widgets.dart';
import 'settings_providers.dart';

/// Enter a new PIN twice. Calls [onDone] with it once both match.
class NewPinEntry extends StatefulWidget {
  const NewPinEntry({super.key, required this.length, required this.onDone, this.enabled = true});

  final int length;
  final ValueChanged<String> onDone;
  final bool enabled;

  @override
  State<NewPinEntry> createState() => _NewPinEntryState();
}

class _NewPinEntryState extends State<NewPinEntry> {
  String? _first;
  String? _error;
  int _shake = 0;
  int _reset = 0;

  @override
  void didUpdateWidget(NewPinEntry old) {
    super.didUpdateWidget(old);
    if (old.length != widget.length) {
      _first = null;
      _error = null;
      _reset++;
    }
  }

  void _entered(String pin) {
    final l10n = AppLocalizations.of(context);
    setState(() => _reset++);
    if (_first == null) {
      setState(() {
        _first = pin;
        _error = null;
      });
    } else if (_first == pin) {
      widget.onDone(pin);
    } else {
      setState(() {
        _first = null;
        _error = l10n.pinMismatch;
        _shake++;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          _first == null ? l10n.pinChooseNew('${widget.length}') : l10n.pinRepeat,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        PinPad(
          length: widget.length,
          enabled: widget.enabled,
          shake: _shake,
          resetKey: _reset,
          message: _error,
          messageIsError: _error != null,
          onComplete: _entered,
        ),
      ],
    );
  }
}

/// Settings → Security → Change PIN: the current PIN first, then the new one twice.
class ChangePinScreen extends ConsumerStatefulWidget {
  const ChangePinScreen({super.key});

  @override
  ConsumerState<ChangePinScreen> createState() => _ChangePinScreenState();
}

class _ChangePinScreenState extends ConsumerState<ChangePinScreen> {
  String? _current;
  bool _saving = false;
  String? _error;
  int _shake = 0;
  int _reset = 0;

  Future<void> _save(String pin) async {
    final l10n = AppLocalizations.of(context);
    setState(() => _saving = true);
    try {
      final result = await ref.read(workerRepositoryProvider).changeOwnPin(_current!, pin, await currentStamp(ref));
      if (!mounted) return;
      if (result is! PinOk) {
        setState(() {
          _saving = false;
          _current = null;
          _shake++;
          _reset++;
          _error = result is PinWrong ? l10n.loginWrongPin('${result.triesLeft}') : l10n.recoveryLocked;
        });
        return;
      }
      showDone(context, l10n.pinSaved);
      Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = l10n.openFailed('$e');
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(signedInWorkerProvider);
    if (user == null) return const SizedBox.shrink();
    final length = WorkerRoles.pinLength(user.role);
    return AppScaffold(
      title: Text(l10n.pinChangeOwn),
      body: ListView(
        padding: const EdgeInsets.all(AppSizes.gutter),
        children: [
          if (_current == null) ...[
            Text(l10n.pinCurrent, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            PinPad(
              length: length,
              shake: _shake,
              resetKey: _reset,
              message: _error,
              messageIsError: _error != null,
              onComplete: (pin) => setState(() {
                _current = pin;
                _error = null;
              }),
            ),
          ] else
            NewPinEntry(length: length, enabled: !_saving, onDone: _save),
        ],
      ),
    );
  }
}

/// Settings → Security → New recovery code: shown once, then gone.
class NewRecoveryCodeScreen extends ConsumerStatefulWidget {
  const NewRecoveryCodeScreen({super.key});

  @override
  ConsumerState<NewRecoveryCodeScreen> createState() => _NewRecoveryCodeScreenState();
}

class _NewRecoveryCodeScreenState extends ConsumerState<NewRecoveryCodeScreen> {
  String? _code;
  String? _error;
  bool _written = false;

  @override
  void initState() {
    super.initState();
    Future(() async {
      try {
        final code = await ref.read(workerRepositoryProvider).renewRecoveryCode(await currentStamp(ref));
        if (mounted) setState(() => _code = code);
      } catch (e) {
        if (mounted) setState(() => _error = '$e');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PopScope(
      canPop: _code == null || _written,
      child: AppScaffold(
        title: Text(l10n.recoveryNewTitle),
        showBack: _code == null || _written,
        body: ListView(
          padding: const EdgeInsets.all(AppSizes.gutter),
          children: [
            if (_error case final e?) MessageBanner(icon: Icons.error_rounded, text: l10n.openFailed(e)),
            if (_code case final code?) ...[
              Text(l10n.recoveryNewCode, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              RecoveryCodeCard(code: code, written: _written, onWritten: (v) => setState(() => _written = v)),
              const SizedBox(height: 12),
              FilledButton(onPressed: _written ? () => Navigator.of(context).pop() : null, child: Text(l10n.done)),
            ] else if (_error == null)
              const Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator())),
          ],
        ),
      ),
    );
  }
}
