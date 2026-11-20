import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/auth/roles.dart';
import '../../core/db/app_database.dart';
import '../../core/db/db_providers.dart';
import '../../core/db/worker_repository.dart';
import '../../core/i18n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui/app_scaffold.dart';
import '../../core/ui/message_banner.dart';
import '../../core/ui/motion.dart';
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

/// Settings → People → Add a person: name, role, PIN (twice).
class AddPersonScreen extends ConsumerStatefulWidget {
  const AddPersonScreen({super.key});

  @override
  ConsumerState<AddPersonScreen> createState() => _AddPersonScreenState();
}

class _AddPersonScreenState extends ConsumerState<AddPersonScreen> {
  final _name = TextEditingController();
  String _role = WorkerRoles.worker;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save(String pin) async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final w = await ref.read(workerRepositoryProvider).addWorker(name: _name.text, role: _role, pin: pin, by: await currentStamp(ref));
      if (!mounted) return;
      showDone(context, l10n.personAdded(w.displayName, w.id));
      Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = '$e';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final named = _name.text.trim().isNotEmpty;
    return AppScaffold(
      title: Text(l10n.personAdd),
      body: ListView(
        padding: const EdgeInsets.all(AppSizes.gutter),
        children: [
          if (_error case final e?) MessageBanner(icon: Icons.error_rounded, text: l10n.openFailed(e)),
          TextField(
            key: const ValueKey('person_name'),
            controller: _name,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(labelText: l10n.personName, helperText: l10n.personNameHelp),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 20),
          Text(l10n.personRole, style: text.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            children: [
              for (final role in WorkerRoles.all)
                ChoiceChip(
                  label: Text(roleLabel(l10n, role)),
                  selected: _role == role,
                  onSelected: (_) => setState(() => _role = role),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(_role == WorkerRoles.admin ? l10n.personRoleAdminHelp : l10n.personRoleWorkerHelp, style: text.bodySmall),
          const SizedBox(height: 24),
          Reveal(
            visible: named,
            child: NewPinEntry(length: WorkerRoles.pinLength(_role), enabled: named && !_saving, onDone: _save),
          ),
        ],
      ),
    );
  }
}

/// A new PIN: the admin resetting someone's PIN, or a person changing their own
/// (then the current PIN is asked first).
class SetPinScreen extends ConsumerStatefulWidget {
  const SetPinScreen({super.key, required this.worker, required this.own});

  final WorkerRow worker;
  final bool own;

  @override
  ConsumerState<SetPinScreen> createState() => _SetPinScreenState();
}

class _SetPinScreenState extends ConsumerState<SetPinScreen> {
  String? _current;
  bool _saving = false;
  String? _error;
  int _shake = 0;
  int _reset = 0;

  int get _length => WorkerRoles.pinLength(widget.worker.role);

  Future<void> _save(String pin) async {
    final l10n = AppLocalizations.of(context);
    setState(() => _saving = true);
    final repo = ref.read(workerRepositoryProvider);
    final stamp = await currentStamp(ref);
    try {
      if (widget.own) {
        final result = await repo.changeOwnPin(_current!, pin, stamp);
        if (result is! PinOk) {
          if (!mounted) return;
          setState(() {
            _saving = false;
            _current = null;
            _shake++;
            _reset++;
            _error = result is PinWrong ? l10n.loginWrongPin('${result.triesLeft}') : l10n.recoveryLocked;
          });
          return;
        }
      } else {
        await repo.resetPin(widget.worker.id, pin, stamp);
      }
      if (!mounted) return;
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
    final text = Theme.of(context).textTheme;
    return AppScaffold(
      title: Text(widget.own ? l10n.pinChangeOwn : l10n.pinResetFor(widget.worker.displayName)),
      body: ListView(
        padding: const EdgeInsets.all(AppSizes.gutter),
        children: [
          if (widget.own && _current == null) ...[
            Text(l10n.pinCurrent, textAlign: TextAlign.center, style: text.titleMedium),
            const SizedBox(height: 12),
            PinPad(
              length: _length,
              shake: _shake,
              resetKey: _reset,
              message: _error,
              messageIsError: _error != null,
              onComplete: (pin) => setState(() {
                _current = pin;
                _error = null;
              }),
            ),
          ] else ...[
            if (!widget.own) Padding(padding: const EdgeInsets.only(bottom: 16), child: Text(l10n.pinResetBody, style: text.bodyMedium)),
            if (_error case final e? when !widget.own) MessageBanner(icon: Icons.error_rounded, text: e),
            NewPinEntry(length: _length, enabled: !_saving, onDone: _save),
          ],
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
