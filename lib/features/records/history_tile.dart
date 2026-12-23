import 'package:material_ui/material_ui.dart';

import '../../core/db/app_database.dart';
import '../../core/db/audit_repository.dart';
import '../../core/db/settings_store.dart';
import '../../core/forms/form_definition.dart';
import '../../core/i18n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../login/people_widgets.dart';
import '../visit/widgets/review_view.dart';
import 'record_parts.dart';

/// What one change-history entry says, in plain words. Visit changes use the visit form's
/// labels, lab and classification changes the lab form's.
String historyText(AppLocalizations l10n, String lang, FormDefinition visitForm, FormDefinition? labForm, AuditRow a) {
  final form = AuditActions.labActions.contains(a.action) ? labForm : visitForm;
  final q = form?.questions[a.target];
  final label = q?.label.of(lang) ?? a.target ?? '';
  String value(String? v) => (q == null ? v : displayAnswer(l10n, lang, q, v)) ?? l10n.historyEmptyValue;
  final file = a.target ?? '';
  final number = a.note ?? '';
  String testName() {
    final choice = visitForm.questionWithRole(QuestionRoles.testsPlanned)?.choice(a.target);
    return choice?.label?.of(lang) ?? file;
  }

  return switch (a.action) {
    AuditActions.answerAmended => l10n.historyAnswer(label, value(a.oldValue), value(a.newValue)),
    AuditActions.identifierAmended => l10n.historyIdentifier(label),
    AuditActions.participantExcluded => l10n.historyExcluded,
    AuditActions.participantIncluded => l10n.historyIncluded,
    AuditActions.recordingAdded => l10n.historyRecordingAdded(file),
    AuditActions.recordingStatus => l10n.historyRecordingStatus(
      file,
      attemptStatusText(l10n, a.oldValue),
      attemptStatusText(l10n, a.newValue),
    ),
    AuditActions.xrayAdded => l10n.historyXrayAdded(file),
    AuditActions.xraySetAside => l10n.historyXraySetAside(file),
    AuditActions.labAdded => l10n.historyLabAdded(number, value(a.newValue)),
    AuditActions.labAmended => l10n.historyLabAnswer(number, label, value(a.oldValue), value(a.newValue)),
    AuditActions.labSetAside => l10n.historyLabSetAside(number),
    AuditActions.classificationAdded when q?.role == QuestionRoles.finalClassification || q == null =>
      l10n.historyClassificationAdded(value(a.newValue)),
    AuditActions.classificationAdded => l10n.historyEntered(label, value(a.newValue)),
    AuditActions.labTestAddedLater => l10n.historyTestAddedLater(testName()),
    AuditActions.labTestAddedSetAside => l10n.historyTestAddedSetAside(testName()),
    AuditActions.classificationAmended => l10n.historyAnswer(label, value(a.oldValue), value(a.newValue)),
    _ => peopleAndSettingsText(l10n, a),
  };
}

class HistoryTile extends StatelessWidget {
  const HistoryTile({super.key, required this.entry, required this.visitForm, required this.labForm});

  final AuditRow entry;
  final FormDefinition visitForm;
  final FormDefinition? labForm;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        border: Border(left: BorderSide(color: AppColors.primary.withValues(alpha: 0.6), width: 4)),
        color: const Color(0xFFF1F4F8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            historyText(l10n, lang, visitForm, labForm, entry),
            style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          Text(
            entry.reason == null
                ? l10n.historyMetaNoReason(formatTime(entry.at), entry.operatorId)
                : l10n.historyMeta(formatTime(entry.at), entry.operatorId, changeReasonText(l10n, entry.reason)),
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

String _settingLabel(AppLocalizations l10n, String? key) => switch (key) {
  SettingKeys.siteCode => l10n.settingSite,
  SettingKeys.deviceId => l10n.deviceIdLabel,
  SettingKeys.studyIdFirst => l10n.settingRangeFirst,
  SettingKeys.studyIdLast => l10n.settingRangeLast,
  SettingKeys.uploadXray => l10n.settingUploadXray,
  _ => key ?? '',
};

String _wait(AppLocalizations l10n, String? note) {
  final s = int.tryParse(note ?? '') ?? 0;
  return s >= 60 ? l10n.durationMinutes('${s ~/ 60}') : l10n.durationSeconds('$s');
}

/// Log entries about people, PINs and the phone's set-up (Activity log).
String peopleAndSettingsText(AppLocalizations l10n, AuditRow a) => switch (a.action) {
  AuditActions.login => l10n.historyLogin,
  AuditActions.loginFailed => a.note == 'recovery_code' ? l10n.historyRecoveryFailed : l10n.historyLoginFailed,
  AuditActions.lockedOut => l10n.historyLockedOut(_wait(l10n, a.note)),
  AuditActions.autoLocked => l10n.historyAutoLocked,
  AuditActions.switchedPerson => l10n.historySwitched(a.oldValue ?? ''),
  AuditActions.workerAdded => l10n.historyWorkerAdded(a.newValue ?? '', a.target ?? '', roleLabel(l10n, a.note ?? '')),
  AuditActions.workerDeactivated => l10n.historyWorkerDeactivated(a.newValue ?? '', a.target ?? ''),
  AuditActions.pinReset => l10n.historyPinReset(a.newValue ?? '', a.target ?? ''),
  AuditActions.pinChanged => l10n.historyPinChanged(a.target ?? a.operatorId),
  AuditActions.recoveryCodeUsed => l10n.historyRecoveryUsed,
  AuditActions.recoveryCodeRenewed => l10n.historyRecoveryRenewed,
  AuditActions.settingChanged => l10n.historyAnswer(_settingLabel(l10n, a.target), a.oldValue ?? l10n.historyEmptyValue, a.newValue ?? ''),
  AuditActions.testModeOn => l10n.historyTestModeOn,
  AuditActions.testModeOff => l10n.historyTestModeOff,
  AuditActions.testDataDeleted => l10n.historyTestDataDeleted(a.newValue ?? '0', a.note ?? '0'),
  AuditActions.participantDeleted => l10n.historyParticipantDeleted(
    [?a.target, ?a.oldValue].join(' · '),
    a.newValue ?? '0',
    a.note ?? '0',
  ),
  AuditActions.deviceRegistered => l10n.historyDeviceRegistered(a.target ?? '', a.newValue ?? ''),
  AuditActions.exportCreated => l10n.historyExportCreated(a.target ?? '', a.newValue ?? ''),
  AuditActions.uploadDone when a.note == null || a.note!.startsWith('problems') => l10n.historyUpload(
    a.newValue ?? '0',
    a.target ?? '',
  ),
  AuditActions.uploadDone => l10n.historyUploadStopped(a.newValue ?? '0', a.target ?? ''),
  AuditActions.cloudConnected => l10n.historyCloudConnected(a.target ?? ''),
  AuditActions.cloudDisconnected => l10n.historyCloudDisconnected(a.target ?? ''),
  _ => a.action,
};
