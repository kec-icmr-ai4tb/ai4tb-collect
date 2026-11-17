import 'package:material_ui/material_ui.dart';

import '../../core/db/app_database.dart';
import '../../core/db/audit_repository.dart';
import '../../core/forms/form_definition.dart';
import '../../core/i18n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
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
    AuditActions.classificationAdded => l10n.historyClassificationAdded(value(a.newValue)),
    AuditActions.classificationAmended => l10n.historyAnswer(label, value(a.oldValue), value(a.newValue)),
    _ => a.action,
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
            l10n.historyMeta(formatTime(entry.at), entry.operatorId, changeReasonText(l10n, entry.reason)),
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
