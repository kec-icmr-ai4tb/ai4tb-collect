import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/auth/auth_controller.dart';
import '../../core/context/app_context.dart';
import '../../core/db/app_database.dart';
import '../../core/db/db_providers.dart';
import '../../core/db/phone_settings_repository.dart';
import '../../core/forms/form_definition.dart';
import '../../core/forms/form_providers.dart';
import '../../core/i18n/app_localizations.dart';
import '../../core/i18n/locale_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui/app_icons.dart';
import '../../core/ui/app_scaffold.dart';
import '../../core/ui/motion.dart';
import '../login/login_screen.dart';
import '../login/people_widgets.dart';
import '../setup/setup_wizard.dart';
import '../visit/widgets/visit_parts.dart';
import 'settings_providers.dart';
import 'site_tests_editor.dart';

/// Taps on the version line that open the developer tools.
const _devTaps = 7;

/// Admin only: people, this phone, test mode, language, security, about.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  int _versionTaps = 0;
  bool _busy = false;

  Future<void> _run(Future<void> Function() change, String Function() done) async {
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      await change();
      refreshAfterSettingChange(ref);
      if (mounted) showDone(context, done());
    } catch (e) {
      if (mounted) showDone(context, l10n.openFailed('$e'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _personActions(WorkerRow w, WorkerRow me) async {
    final l10n = AppLocalizations.of(context);
    final own = w.id == me.id;
    final choice = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: WorkerAvatar(name: w.displayName, role: w.role, size: 40),
              title: Text(w.displayName),
              subtitle: Text('${w.id} · ${roleLabel(l10n, w.role)}'),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.password_rounded),
              title: Text(own ? l10n.pinChangeOwn : l10n.pinResetFor(w.displayName)),
              onTap: () => Navigator.pop(context, 'pin'),
            ),
            if (!own && w.active)
              ListTile(
                leading: const Icon(Icons.person_off_rounded, color: AppColors.bad),
                title: Text(l10n.personDeactivate, style: const TextStyle(color: AppColors.bad)),
                onTap: () => Navigator.pop(context, 'deactivate'),
              ),
          ],
        ),
      ),
    );
    if (!mounted || choice == null) return;
    if (choice == 'pin') {
      unawaited(context.push('/settings/pin', extra: (worker: w, own: own)));
      return;
    }
    final ok = await confirmDanger(
      context,
      title: l10n.personDeactivateTitle(w.displayName),
      body: l10n.personDeactivateBody,
      action: l10n.personDeactivate,
    );
    if (!ok) return;
    final stamp = await currentStamp(ref);
    await _run(() => ref.read(workerRepositoryProvider).deactivate(w.id, stamp), () => l10n.personDeactivated(w.displayName));
  }

  Future<void> _changeSite(PhoneSettings s) async {
    final l10n = AppLocalizations.of(context);
    final site = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(l10n.settingSite),
        children: [
          for (final code in siteCodes)
            ListTile(
              leading: Icon(code == s.siteCode ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded, color: AppColors.primary),
              title: Text(siteName(l10n, code)),
              subtitle: Text(code),
              onTap: () => Navigator.pop(context, code),
            ),
        ],
      ),
    );
    if (site == null || site == s.siteCode || !mounted) return;
    final ok = await confirmDanger(context, title: l10n.settingSiteConfirmTitle(site), body: l10n.settingSiteConfirmBody, action: l10n.change);
    if (!ok) return;
    final stamp = await currentStamp(ref);
    await _run(() => ref.read(phoneSettingsRepositoryProvider).changeSite(site, stamp), () => l10n.settingSaved);
  }

  Future<void> _changeSiteTests(FormDefinition form, String site, Set<String> current) async {
    final l10n = AppLocalizations.of(context);
    final codes = await editSiteTests(context, form, '${siteName(l10n, site)} ($site)', current);
    if (codes == null || !mounted) return;
    final stamp = await currentStamp(ref);
    await _run(() => ref.read(phoneSettingsRepositoryProvider).changeSiteTests(site, codes, stamp), () => l10n.settingSaved);
    ref.invalidate(siteTestsProvider(site));
  }

  Future<void> _changeDeviceId(PhoneSettings s) async {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController(text: s.deviceId);
    final id = await showDialog<String>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(l10n.deviceIdLabel),
          content: TextField(
            key: const ValueKey('device_id_input'),
            controller: controller,
            autofocus: true,
            textCapitalization: TextCapitalization.characters,
            decoration: InputDecoration(helperText: l10n.deviceIdHelp),
            onChanged: (_) => setState(() {}),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
            FilledButton(
              onPressed: validDeviceId(controller.text) ? () => Navigator.pop(context, controller.text.trim()) : null,
              child: Text(l10n.save),
            ),
          ],
        ),
      ),
    );
    controller.dispose();
    if (id == null || id == s.deviceId) return;
    final stamp = await currentStamp(ref);
    await _run(() => ref.read(phoneSettingsRepositoryProvider).changeDeviceId(id, stamp), () => l10n.settingSaved);
  }

  Future<void> _changeRange(PhoneSettings s) async {
    final l10n = AppLocalizations.of(context);
    final first = TextEditingController(text: '${s.range.first}');
    final last = TextEditingController(text: '${s.range.last}');
    final range = await showDialog<(int, int)>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          final a = int.tryParse(first.text);
          final b = int.tryParse(last.text);
          final ok = a != null && b != null && validRange(a, b);
          return AlertDialog(
            title: Text(l10n.studyIdRangeLabel),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                RangeFields(first: first, last: last, onChanged: () => setState(() {})),
                const SizedBox(height: 8),
                Text(l10n.studyIdRangeHelp, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
              FilledButton(onPressed: ok ? () => Navigator.pop(context, (a, b)) : null, child: Text(l10n.save)),
            ],
          );
        },
      ),
    );
    first.dispose();
    last.dispose();
    if (range == null) return;
    final stamp = await currentStamp(ref);
    await _run(() => ref.read(phoneSettingsRepositoryProvider).changeRange(range.$1, range.$2, stamp), () => l10n.settingSaved);
  }

  Future<void> _setTestMode(bool on) async {
    final l10n = AppLocalizations.of(context);
    final ok = await confirmDanger(
      context,
      title: on ? l10n.testModeOnTitle : l10n.testModeOffTitle,
      body: on ? l10n.testModeOnBody : l10n.testModeOffBody,
      action: on ? l10n.testModeTurnOn : l10n.testModeTurnOff,
    );
    if (!ok) return;
    final stamp = await currentStamp(ref);
    await _run(() => ref.read(phoneSettingsRepositoryProvider).setTestMode(on, stamp), () => on ? l10n.testModeIsOn : l10n.testModeIsOff);
  }

  Future<void> _deleteTestData() async {
    final l10n = AppLocalizations.of(context);
    final ok = await confirmDanger(context, title: l10n.deleteTestDataTitle, body: l10n.deleteTestDataBody, action: l10n.delete);
    if (!ok) return;
    final stamp = await currentStamp(ref);
    var done = '';
    await _run(() async {
      final result = await (await ref.read(testDataCleanerProvider.future)).deleteAllTestData(stamp);
      done = l10n.deleteTestDataDone('${result.visits}', '${result.files}');
    }, () => done);
  }

  void _tapVersion() {
    _versionTaps++;
    if (_versionTaps >= _devTaps) {
      _versionTaps = 0;
      unawaited(context.push('/dev'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final me = ref.watch(signedInWorkerProvider);
    final workers = ref.watch(workersProvider).value ?? const [];
    final phone = ref.watch(phoneSettingsProvider).value;
    final appContext = ref.watch(appContextProvider).value;
    final language = ref.watch(localeProvider).languageCode;
    final visitForm = ref.watch(visitFormProvider).value;
    if (me == null) return const SizedBox.shrink();

    return AppScaffold(
      title: Text(l10n.settingsTitle),
      body: AbsorbPointer(
        absorbing: _busy,
        child: ListView(
          padding: const EdgeInsets.all(AppSizes.gutter),
          children: [
            _Section(
              index: 0,
              icon: AppIcons.named('people'),
              title: l10n.settingsPeople,
              children: [
                for (final w in workers)
                  ListTile(
                    key: ValueKey('person_${w.id}'),
                    contentPadding: EdgeInsets.zero,
                    leading: Opacity(opacity: w.active ? 1 : 0.4, child: WorkerAvatar(name: w.displayName, role: w.role, size: 42)),
                    title: Text(w.displayName),
                    subtitle: Text(
                      [w.id, roleLabel(l10n, w.role), if (!w.active) l10n.personInactive, if (w.id == me.id) l10n.personYou].join(' · '),
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => _personActions(w, me),
                  ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () => context.push('/settings/add-person'),
                  icon: const Icon(Icons.person_add_rounded),
                  label: Text(l10n.personAdd),
                ),
              ],
            ),
            if (phone != null)
              _Section(
                index: 1,
                icon: Icons.phone_android_rounded,
                title: l10n.settingsPhone,
                children: [
                  _Row(label: l10n.settingSite, value: '${siteName(l10n, phone.siteCode)} (${phone.siteCode})', onChange: () => _changeSite(phone)),
                  _Row(label: l10n.deviceIdLabel, value: phone.deviceId, onChange: () => _changeDeviceId(phone)),
                  _Row(label: l10n.studyIdRangeLabel, value: '${phone.range.first}–${phone.range.last}', onChange: () => _changeRange(phone)),
                  _Row(label: l10n.settingNextStudyId, value: phone.nextStudyId ?? l10n.settingRangeFull),
                ],
              ),
            if (visitForm != null && siteTestChoices(visitForm).isNotEmpty)
              _Section(
                index: 2,
                icon: AppIcons.named('labs'),
                title: l10n.siteTestsSection,
                children: [
                  for (final site in siteCodes)
                    if (ref.watch(siteTestsProvider(site)).value case final tests?)
                      _Row(
                        key: ValueKey('site_tests_$site'),
                        label: '${siteName(l10n, site)} ($site)',
                        value: siteTestsText(l10n, language, visitForm, tests),
                        onChange: () => _changeSiteTests(visitForm, site, tests),
                      ),
                ],
              ),
            if (phone != null)
              _Section(
                index: 2,
                icon: Icons.science_rounded,
                title: l10n.settingsTestMode,
                children: [
                  SwitchListTile(
                    key: const ValueKey('test_mode_switch'),
                    contentPadding: EdgeInsets.zero,
                    value: phone.testMode,
                    onChanged: _setTestMode,
                    title: Text(phone.testMode ? l10n.testModeIsOn : l10n.testModeIsOff),
                    subtitle: Text(l10n.testModeExplain),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: _deleteTestData,
                    icon: const Icon(Icons.delete_sweep_rounded),
                    label: Text(l10n.deleteTestData),
                    style: OutlinedButton.styleFrom(foregroundColor: AppColors.bad, side: const BorderSide(color: AppColors.bad, width: 2)),
                  ),
                ],
              ),
            _Section(
              index: 3,
              icon: AppIcons.named('language'),
              title: l10n.settingsLanguage,
              children: [
                Wrap(
                  spacing: 10,
                  children: [
                    for (final (code, label) in [('en', 'English'), ('ta', 'தமிழ்')])
                      ChoiceChip(
                        label: Text(label),
                        selected: language == code,
                        onSelected: (_) => ref.read(localeProvider.notifier).set(Locale(code)),
                      ),
                  ],
                ),
              ],
            ),
            _Section(
              index: 4,
              icon: AppIcons.named('lock'),
              title: l10n.settingsSecurity,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.timer_rounded, color: AppColors.inkSoft),
                    const SizedBox(width: 8),
                    Expanded(child: Text(l10n.autoLockNote, style: text.bodyMedium)),
                  ],
                ),
                const Divider(height: 28),
                Text(l10n.recoveryRenewExplain, style: text.bodyMedium),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () async {
                    final ok = await confirmDanger(
                      context,
                      title: l10n.recoveryNewTitle,
                      body: l10n.recoveryRenewConfirm,
                      action: l10n.recoveryRenewAction,
                    );
                    if (ok && context.mounted) unawaited(context.push('/settings/recovery'));
                  },
                  icon: const Icon(Icons.key_rounded),
                  label: Text(l10n.recoveryNewTitle),
                ),
              ],
            ),
            _Section(
              index: 5,
              icon: AppIcons.named('info'),
              title: l10n.settingsAbout,
              children: [
                if (appContext != null)
                  GestureDetector(
                    onTap: _tapVersion,
                    behavior: HitTestBehavior.opaque,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(l10n.appVersion(appContext.appVersion), style: text.bodyMedium),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.index, required this.icon, required this.title, required this.children});

  final int index;
  final IconData icon;
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Rise(
    index: index,
    child: Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(color: AppColors.primarySoft, borderRadius: BorderRadius.circular(12)),
                  child: Icon(icon, color: AppColors.primary),
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(title, style: Theme.of(context).textTheme.titleMedium)),
              ],
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    ),
  );
}

class _Row extends StatelessWidget {
  const _Row({super.key, required this.label, required this.value, this.onChange});

  final String label;
  final String value;
  final VoidCallback? onChange;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: text.bodySmall),
                Text(value, style: text.titleSmall),
              ],
            ),
          ),
          if (onChange != null) TextButton(onPressed: onChange, child: Text(AppLocalizations.of(context).change)),
        ],
      ),
    );
  }
}
