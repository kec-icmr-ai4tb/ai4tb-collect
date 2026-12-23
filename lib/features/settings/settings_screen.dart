import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/auth/auth_controller.dart';
import '../../core/context/app_context.dart';
import '../../core/db/audit_repository.dart';
import '../../core/db/db_providers.dart';
import '../../core/db/participant_deleter.dart';
import '../../core/db/phone_settings_repository.dart';
import '../../core/forms/form_definition.dart';
import '../../core/forms/form_providers.dart';
import '../../core/i18n/app_localizations.dart';
import '../../core/i18n/locale_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui/app_icons.dart';
import '../../core/ui/app_scaffold.dart';
import '../../core/ui/motion.dart';
import '../login/people_widgets.dart';
import '../records/record_parts.dart';
import '../setup/setup_wizard.dart';
import '../visit/widgets/visit_parts.dart';
import 'settings_providers.dart';
import 'site_tests_editor.dart';

/// Taps on the version line that open the developer tools.
const _devTaps = 7;

/// This phone, tests per hospital, test mode, language, security (PIN, recovery code), about.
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

  Future<void> _deleteParticipant() async {
    final l10n = AppLocalizations.of(context);
    final deleter = await ref.read(participantDeleterProvider.future);
    if (!mounted) return;

    final studyId = await _typeStudyId(title: l10n.deleteParticipantSection, label: l10n.deleteParticipantWhich, action: l10n.next);
    if (studyId == null || !mounted) return;
    final participant = await deleter.find(studyId);
    if (participant == null) {
      if (mounted) showDone(context, l10n.deleteParticipantNotFound(studyId));
      return;
    }
    final idFreed = await deleter.idCanBeFreed(participant);
    if (!mounted) return;

    final reason = await pickReason(
      context,
      title: l10n.deleteParticipantWhy(studyId),
      reasons: [for (final c in DeleteReasons.all) (c, changeReasonText(l10n, c))],
    );
    if (reason == null || !mounted) return;

    final confirmed = await _typeStudyId(
      title: l10n.deleteParticipantTitle(studyId),
      body:
          '${l10n.deleteParticipantBody(studyId)}\n\n'
          '${idFreed ? l10n.deleteParticipantIdFreed(studyId) : l10n.deleteParticipantIdKept(studyId)}',
      label: l10n.deleteParticipantTypeAgain(studyId),
      action: l10n.delete,
      mustMatch: studyId,
    );
    if (confirmed != studyId) return;

    final stamp = AuditStamp.of(await ref.read(appContextProvider.future), reason);
    var done = '';
    await _run(() async {
      final result = await deleter.delete(studyId, stamp);
      done = l10n.deleteParticipantDone(studyId, '${result.visits}', '${result.files}');
    }, () => done);
  }

  /// A dialog with one study-ID box. With [mustMatch], the button works only once that ID is typed.
  Future<String?> _typeStudyId({
    required String title,
    String? body,
    required String label,
    required String action,
    String? mustMatch,
  }) => showDialog<String>(
    context: context,
    builder: (context) => _StudyIdDialog(title: title, body: body, label: label, action: action, mustMatch: mustMatch),
  );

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
            if (phone != null)
              _Section(
                index: 0,
                icon: Icons.phone_android_rounded,
                title: l10n.settingsPhone,
                children: [
                  _Row(label: l10n.settingSite, value: '${siteName(l10n, phone.siteCode)} (${phone.siteCode})', onChange: () => _changeSite(phone)),
                  _Row(label: l10n.deviceIdLabel, value: phone.deviceId, onChange: () => _changeDeviceId(phone)),
                  _Row(label: l10n.studyIdRangeLabel, value: '${phone.range.first}–${phone.range.last}', onChange: () => _changeRange(phone)),
                  _Row(label: l10n.settingNextStudyId, value: phone.nextStudyId ?? l10n.settingRangeFull),
                  _Row(label: l10n.settingNextDatasetId, value: phone.nextDatasetId),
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
                OutlinedButton.icon(
                  key: const ValueKey('change_pin'),
                  onPressed: () => context.push('/settings/pin'),
                  icon: const Icon(Icons.password_rounded),
                  label: Text(l10n.pinChangeOwn),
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
            _Section(
              index: 6,
              icon: Icons.person_remove_rounded,
              title: l10n.deleteParticipantSection,
              children: [
                Text(l10n.deleteParticipantExplain, style: text.bodyMedium),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  key: const ValueKey('delete_participant'),
                  onPressed: _deleteParticipant,
                  icon: const Icon(Icons.person_remove_rounded),
                  label: Text(l10n.deleteParticipantAction),
                  style: OutlinedButton.styleFrom(foregroundColor: AppColors.bad, side: const BorderSide(color: AppColors.bad, width: 2)),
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

/// One study-ID box. With [mustMatch], the button works only once that ID is typed.
class _StudyIdDialog extends StatefulWidget {
  const _StudyIdDialog({required this.title, this.body, required this.label, required this.action, this.mustMatch});

  final String title;
  final String? body;
  final String label;
  final String action;
  final String? mustMatch;

  @override
  State<_StudyIdDialog> createState() => _StudyIdDialogState();
}

class _StudyIdDialogState extends State<_StudyIdDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String get _typed => _controller.text.trim().toUpperCase();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final confirming = widget.mustMatch != null;
    final ok = confirming ? _typed == widget.mustMatch : _typed.isNotEmpty;
    return AlertDialog(
      title: Text(widget.title),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.body case final body?) ...[Text(body), const SizedBox(height: 16)],
            TextField(
              key: ValueKey(confirming ? 'delete_confirm_id' : 'delete_study_id'),
              controller: _controller,
              autofocus: true,
              textCapitalization: TextCapitalization.characters,
              decoration: InputDecoration(labelText: widget.label),
              onChanged: (_) => setState(() {}),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
        FilledButton(
          key: ValueKey(confirming ? 'delete_confirm' : 'delete_next'),
          style: confirming ? FilledButton.styleFrom(backgroundColor: AppColors.bad) : null,
          onPressed: ok ? () => Navigator.pop(context, _typed) : null,
          child: Text(widget.action),
        ),
      ],
    );
  }
}
