import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/auth/recovery_code.dart';
import '../../core/auth/roles.dart';
import '../../core/db/app_database.dart';
import '../../core/db/db_providers.dart';
import '../../core/db/worker_repository.dart';
import '../../core/i18n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui/pin_pad.dart';
import '../../core/ui/message_banner.dart';
import 'login_screen.dart';
import 'people_widgets.dart';

enum _Step { code, newPin, repeatPin, newCode }

/// Forgotten admin PIN: the recovery code from setup lets the admin choose a new PIN.
/// A new recovery code is then shown (the used one stops working). Pops with the admin.
class RecoveryScreen extends ConsumerStatefulWidget {
  const RecoveryScreen({super.key, required this.admin});

  final WorkerRow admin;

  @override
  ConsumerState<RecoveryScreen> createState() => _RecoveryScreenState();
}

class _RecoveryScreenState extends ConsumerState<RecoveryScreen> {
  final _code = TextEditingController();
  _Step _step = _Step.code;
  bool _busy = false;
  String? _error;
  String _pin = '';
  String? _newCode;
  bool _written = false;
  int _shake = 0;
  int _reset = 0;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _checkCode() async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    final repo = ref.read(workerRepositoryProvider);
    final result = await repo.checkRecoveryCode(widget.admin.id, _code.text, await deviceStamp(ref, widget.admin.id));
    if (!mounted) return;
    setState(() {
      _busy = false;
      switch (result) {
        case PinOk():
          _step = _Step.newPin;
        case PinWrong(:final triesLeft):
          _error = l10n.recoveryWrong('$triesLeft');
        case PinLocked():
          _error = l10n.recoveryLocked;
      }
    });
  }

  Future<void> _pinEntered(String pin) async {
    final l10n = AppLocalizations.of(context);
    if (_step == _Step.newPin) {
      setState(() {
        _pin = pin;
        _step = _Step.repeatPin;
        _reset++;
        _error = null;
      });
      return;
    }
    if (pin != _pin) {
      setState(() {
        _step = _Step.newPin;
        _error = l10n.pinMismatch;
        _shake++;
        _reset++;
      });
      return;
    }
    setState(() => _busy = true);
    final code = await ref.read(workerRepositoryProvider).recover(
      adminId: widget.admin.id,
      typed: _code.text,
      newPin: pin,
      device: await deviceStamp(ref, widget.admin.id),
    );
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (code == null) {
        _step = _Step.code;
        _error = l10n.recoveryLocked;
      } else {
        _newCode = code;
        _step = _Step.newCode;
      }
    });
  }

  Future<void> _finish() async {
    final admin = await ref.read(workerRepositoryProvider).worker(widget.admin.id);
    if (mounted) Navigator.of(context).pop(admin);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.loginUseRecovery), automaticallyImplyLeading: _step != _Step.newCode),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            if (_error case final error? when _step == _Step.code) MessageBanner(icon: Icons.error_rounded, text: error),
            switch (_step) {
              _Step.code => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l10n.recoveryEnter, style: text.titleMedium),
                  const SizedBox(height: 12),
                  TextField(
                    key: const ValueKey('recovery_input'),
                    controller: _code,
                    textCapitalization: TextCapitalization.characters,
                    autocorrect: false,
                    enableSuggestions: false,
                    inputFormatters: [LengthLimitingTextInputFormatter(16)],
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, letterSpacing: 2),
                    decoration: const InputDecoration(hintText: 'XXXX-XXXX-XXXX'),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: _busy || !looksLikeRecoveryCode(_code.text) ? null : _checkCode,
                    child: Text(_busy ? l10n.loginChecking : l10n.recoveryCheck),
                  ),
                ],
              ),
              _Step.newPin || _Step.repeatPin => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    _step == _Step.newPin ? l10n.pinChooseNew('${WorkerRoles.pinLength(WorkerRoles.admin)}') : l10n.pinRepeat,
                    textAlign: TextAlign.center,
                    style: text.titleMedium,
                  ),
                  const SizedBox(height: 14),
                  PinPad(
                    length: WorkerRoles.pinLength(WorkerRoles.admin),
                    enabled: !_busy,
                    shake: _shake,
                    resetKey: _reset,
                    message: _error,
                    messageIsError: _error != null,
                    onComplete: _pinEntered,
                  ),
                ],
              ),
              _Step.newCode => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l10n.recoveryNewCode, style: text.titleMedium),
                  const SizedBox(height: 12),
                  RecoveryCodeCard(code: _newCode!, written: _written, onWritten: (v) => setState(() => _written = v)),
                  const SizedBox(height: 12),
                  FilledButton(onPressed: _written ? _finish : null, child: Text(l10n.continueLabel)),
                ],
              ),
            },
            if (_busy && _step != _Step.code) ...[
              const SizedBox(height: 16),
              const Center(child: CircularProgressIndicator(color: AppColors.primary)),
            ],
          ],
        ),
      ),
    );
  }
}
