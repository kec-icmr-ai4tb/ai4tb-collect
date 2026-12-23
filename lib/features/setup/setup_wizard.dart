import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/auth/auth_controller.dart';
import '../../core/auth/recovery_code.dart';
import '../../core/auth/roles.dart';
import '../../core/context/app_context.dart';
import '../../core/db/db_providers.dart';
import '../../core/db/phone_settings_repository.dart';
import '../../core/db/worker_repository.dart';
import '../../core/i18n/app_localizations.dart';
import '../../core/i18n/language_switch.dart';
import '../../core/i18n/locale_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui/illustrations.dart';
import '../../core/ui/message_banner.dart';
import '../../core/ui/motion.dart';
import '../../core/ui/pin_pad.dart';
import '../../core/forms/form_providers.dart';
import '../login/people_widgets.dart';
import '../settings/site_tests_editor.dart';

enum _Step { welcome, language, site, tests, admin, device, recovery, testMode }

/// Runs once on a fresh install: language, site, the admin, this phone's device ID and
/// study-ID range, the recovery code. Test mode starts on.
class SetupWizard extends ConsumerStatefulWidget {
  const SetupWizard({super.key});

  @override
  ConsumerState<SetupWizard> createState() => _SetupWizardState();
}

class _SetupWizardState extends ConsumerState<SetupWizard> {
  _Step _step = _Step.welcome;
  String _site = siteCodes.first;

  /// The tests done at [_site]; null until the worker changes the form's defaults.
  Set<String>? _tests;
  final _name = TextEditingController();
  final _deviceId = TextEditingController();
  final _first = TextEditingController(text: '1');
  final _last = TextEditingController(text: '999');
  String? _pin;
  bool _pinRepeat = false;
  String? _pinError;
  int _pinShake = 0;
  int _pinReset = 0;
  final String _code = newRecoveryCode();
  bool _written = false;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    for (final c in [_name, _deviceId, _first, _last]) {
      c.dispose();
    }
    super.dispose();
  }

  int? get _firstSerial => int.tryParse(_first.text);
  int? get _lastSerial => int.tryParse(_last.text);

  bool get _canGoOn => switch (_step) {
    _Step.admin => _name.text.trim().isNotEmpty && _pin != null && !_pinRepeat,
    _Step.device =>
      validDeviceId(_deviceId.text) && _firstSerial != null && _lastSerial != null && validRange(_firstSerial!, _lastSerial!),
    _Step.recovery => _written,
    _ => true,
  };

  void _go(int delta) {
    final next = _Step.values[(_step.index + delta).clamp(0, _Step.values.length - 1)];
    if (next == _Step.device && _deviceId.text.isEmpty) _deviceId.text = '$_site-01';
    setState(() {
      _step = next;
      _error = null;
    });
  }

  void _pinEntered(String pin) {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _pinReset++;
      if (!_pinRepeat) {
        _pin = pin;
        _pinRepeat = true;
        _pinError = null;
      } else if (pin == _pin) {
        _pinRepeat = false;
        _pinError = null;
      } else {
        _pin = null;
        _pinRepeat = false;
        _pinError = l10n.pinMismatch;
        _pinShake++;
      }
    });
  }

  Future<void> _finish() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final context0 = await ref.read(appContextProvider.future);
      final admin = await ref.read(workerRepositoryProvider).completeSetup(
        SetupAnswers(
          language: ref.read(localeProvider).languageCode,
          siteCode: _site,
          deviceId: _deviceId.text.trim(),
          firstSerial: _firstSerial!,
          lastSerial: _lastSerial!,
          adminName: _name.text,
          adminPin: _pin!,
          recoveryCode: _code,
          siteTests: switch ((_tests, ref.read(visitFormProvider).value)) {
            (final tests?, final form?) => [
              for (final c in siteTestChoices(form))
                if (tests.contains(c.value)) c.value,
            ],
            _ => null,
          },
        ),
        deviceIdBefore: context0.deviceId,
        appVersion: context0.appVersion,
      );
      ref.invalidate(appContextProvider);
      ref.read(authProvider.notifier).signIn(admin);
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
    final last = _step == _Step.values.last;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 12, 0),
              child: Row(
                children: [
                  Expanded(child: Text(l10n.setupTitle, style: text.titleMedium?.copyWith(color: AppColors.primary))),
                  const LanguageSwitch(onLight: true),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Semantics(
                label: l10n.setupStepOf('${_step.index + 1}', '${_Step.values.length}'),
                child: Row(
                  children: [
                    for (final s in _Step.values)
                      Expanded(
                        child: AnimatedContainer(
                          duration: Motion.off(context) ? Duration.zero : Motion.page,
                          height: 6,
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          decoration: BoxDecoration(
                            color: s.index <= _step.index ? AppColors.primary : AppColors.line,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: PageSlide(
                index: _step.index,
                child: ListView(
                  key: ValueKey(_step),
                  padding: const EdgeInsets.all(20),
                  children: [
                    if (_error case final e?) MessageBanner(icon: Icons.error_rounded, text: l10n.openFailed(e)),
                    ..._body(l10n, text),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: Row(
                children: [
                  if (_step != _Step.welcome) ...[
                    Expanded(child: OutlinedButton(onPressed: _saving ? null : () => _go(-1), child: Text(l10n.back))),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    flex: 2,
                    child: FilledButton(
                      onPressed: _saving || !_canGoOn ? null : (last ? _finish : () => _go(1)),
                      child: Text(last ? l10n.setupFinish : (_step == _Step.welcome ? l10n.setupStart : l10n.next)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _body(AppLocalizations l10n, TextTheme text) {
    Widget title(String s) => Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(s, style: text.headlineSmall));
    Widget body(String s) => Padding(padding: const EdgeInsets.only(bottom: 16), child: Text(s, style: text.bodyLarge));
    switch (_step) {
      case _Step.welcome:
        return [
          IllustrationCard(child: IllustrationView(Illustrations.welcome, semanticLabel: l10n.picWelcome)),
          const SizedBox(height: 20),
          title(l10n.setupWelcomeTitle),
          body(l10n.setupWelcomeBody),
        ];
      case _Step.language:
        final current = ref.watch(localeProvider).languageCode;
        return [
          title(l10n.setupLanguageTitle),
          for (final (code, label) in [('en', 'English'), ('ta', 'தமிழ்')])
            _ChoiceCard(
              selected: current == code,
              onTap: () => ref.read(localeProvider.notifier).set(Locale(code)),
              leading: const Icon(Icons.translate_rounded, color: AppColors.primary, size: 30),
              title: label,
            ),
        ];
      case _Step.site:
        return [
          title(l10n.setupSiteTitle),
          body(l10n.setupSiteBody),
          for (final code in siteCodes)
            _ChoiceCard(
              selected: _site == code,
              onTap: () => setState(() {
                _site = code;
                _tests = null;
                _deviceId.clear();
              }),
              leading: Text(code, style: text.titleMedium?.copyWith(color: AppColors.primary)),
              title: siteName(l10n, code),
            ),
        ];
      case _Step.tests:
        final form = ref.watch(visitFormProvider).value;
        if (form == null) return const [Center(child: CircularProgressIndicator())];
        return [
          title(l10n.setupTestsTitle),
          body(l10n.setupTestsBody(siteName(l10n, _site))),
          SiteTestsPicker(
            form: form,
            chosen: _tests ?? siteTestCodes(form, _site, null) ?? const {},
            onChanged: (v) => setState(() => _tests = v),
          ),
        ];
      case _Step.admin:
        return [
          title(l10n.setupAdminTitle),
          body(l10n.setupAdminBody),
          TextField(
            key: const ValueKey('setup_name'),
            controller: _name,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(labelText: l10n.personName),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 20),
          if (_pin != null && !_pinRepeat)
            Row(
              children: [
                const DrawTick(size: 36),
                const SizedBox(width: 10),
                Expanded(child: Text(l10n.pinSet, style: text.titleSmall)),
                TextButton(onPressed: () => setState(() => _pin = null), child: Text(l10n.pinChangeIt)),
              ],
            )
          else ...[
            Text(
              _pinRepeat ? l10n.pinRepeat : l10n.pinChooseNew('${WorkerRoles.pinLength(WorkerRoles.admin)}'),
              textAlign: TextAlign.center,
              style: text.titleMedium,
            ),
            const SizedBox(height: 12),
            PinPad(
              length: WorkerRoles.pinLength(WorkerRoles.admin),
              shake: _pinShake,
              resetKey: _pinReset,
              message: _pinError,
              messageIsError: _pinError != null,
              onComplete: _pinEntered,
            ),
          ],
        ];
      case _Step.device:
        final first = _firstSerial;
        return [
          title(l10n.setupDeviceTitle),
          body(l10n.setupDeviceBody),
          TextField(
            key: const ValueKey('setup_device_id'),
            controller: _deviceId,
            textCapitalization: TextCapitalization.characters,
            inputFormatters: [LengthLimitingTextInputFormatter(20)],
            decoration: InputDecoration(labelText: l10n.deviceIdLabel, helperText: l10n.deviceIdHelp),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 20),
          Text(l10n.studyIdRangeLabel, style: text.titleSmall),
          const SizedBox(height: 8),
          RangeFields(first: _first, last: _last, onChanged: () => setState(() {})),
          const SizedBox(height: 12),
          if (first != null && _canGoOn)
            Text(l10n.setupFirstId('$_site-${first.toString().padLeft(4, '0')}'), style: text.bodyMedium)
          else
            Text(l10n.studyIdRangeHelp, style: text.bodySmall),
        ];
      case _Step.recovery:
        return [
          title(l10n.setupRecoveryTitle),
          RecoveryCodeCard(code: _code, written: _written, onWritten: (v) => setState(() => _written = v)),
        ];
      case _Step.testMode:
        return [
          title(l10n.setupTestTitle),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: AppColors.badSoft, borderRadius: BorderRadius.circular(AppRadii.card)),
            child: Row(
              children: [
                const Icon(Icons.science_rounded, color: AppColors.testBanner, size: 34),
                const SizedBox(width: 12),
                Expanded(child: Text(l10n.setupTestBody, style: text.bodyLarge)),
              ],
            ),
          ),
          if (_saving) ...[const SizedBox(height: 24), const Center(child: CircularProgressIndicator())],
        ];
    }
  }
}

/// The two boxes for the study-ID range (first and last serial number).
class RangeFields extends StatelessWidget {
  const RangeFields({super.key, required this.first, required this.last, required this.onChanged});

  final TextEditingController first;
  final TextEditingController last;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    InputDecoration deco(String label) => InputDecoration(labelText: label);
    final digits = [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(4)];
    return Row(
      children: [
        Expanded(
          child: TextField(
            key: const ValueKey('range_first'),
            controller: first,
            keyboardType: TextInputType.number,
            inputFormatters: digits,
            decoration: deco(l10n.rangeFrom),
            onChanged: (_) => onChanged(),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: TextField(
            key: const ValueKey('range_last'),
            controller: last,
            keyboardType: TextInputType.number,
            inputFormatters: digits,
            decoration: deco(l10n.rangeTo),
            onChanged: (_) => onChanged(),
          ),
        ),
      ],
    );
  }
}

class _ChoiceCard extends StatelessWidget {
  const _ChoiceCard({required this.selected, required this.onTap, required this.leading, required this.title});

  final bool selected;
  final VoidCallback onTap;
  final Widget leading;
  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Pop(
      trigger: selected,
      child: Semantics(
        selected: selected,
        button: true,
        child: Material(
          color: selected ? AppColors.primaryWash : AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.card),
            side: BorderSide(color: selected ? AppColors.primary : AppColors.lineStrong, width: 2),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadii.card),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
              child: Row(
                children: [
                  SizedBox(width: 52, child: Center(child: leading)),
                  const SizedBox(width: 12),
                  Expanded(child: Text(title, style: Theme.of(context).textTheme.titleMedium)),
                  if (selected) const Icon(Icons.check_circle_rounded, color: AppColors.primary, size: 30),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
