import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/app_database.dart';
import '../../core/db/audio_repository.dart';
import '../../core/db/audit_repository.dart';
import '../../core/db/lab_repository.dart';
import '../../core/db/participant_deleter.dart';
import '../../core/db/visit_repository.dart';
import '../../core/i18n/app_localizations.dart';
import '../../core/theme/app_theme.dart';

final _time = DateFormat('dd-MM-yyyy HH:mm', 'en');
final _date = DateFormat('dd-MM-yyyy', 'en');

String formatTime(DateTime t) => _time.format(t.toLocal());

String formatDate(DateTime t) => _date.format(t.toLocal());

/// Text for every reason code used when changing, excluding or including a record.
String changeReasonText(AppLocalizations l10n, String? code) => switch (code) {
  AmendReasons.entryMistake => l10n.amendReasonEntryMistake,
  AmendReasons.newInformation => l10n.amendReasonNewInformation,
  AmendReasons.checkedRecords => l10n.amendReasonCheckedRecords,
  AmendReasons.recordingNeeded => l10n.amendReasonRecordingNeeded,
  ExcludeReasons.consentWithdrawn => l10n.excludeReasonConsentWithdrawn,
  ExcludeReasons.notEligible => l10n.excludeReasonNotEligible,
  ExcludeReasons.duplicate => l10n.excludeReasonDuplicate,
  ExcludeReasons.dataProblem => l10n.excludeReasonDataProblem,
  IncludeReasons.excludedByMistake => l10n.includeReasonMistake,
  LabSetAsideReasons.wrongParticipant => l10n.labReasonWrongParticipant,
  LabSetAsideReasons.enteredTwice => l10n.labReasonEnteredTwice,
  EntryReasons.firstEntry => l10n.reasonFirstEntry,
  DeleteReasons.enteredByMistake => l10n.deleteReasonEnteredByMistake,
  _ => l10n.reasonOther,
};

String attemptStatusText(AppLocalizations l10n, String? status) => switch (status) {
  AttemptStatus.pending => l10n.statusPending,
  AttemptStatus.accepted => l10n.statusAccepted,
  AttemptStatus.acceptedFlagged => l10n.statusFlagged,
  null => l10n.historyEmptyValue,
  _ => l10n.statusSetAside,
};

String endReasonText(AppLocalizations l10n, String? reason) =>
    reason == 'consent_written=no' ? l10n.recordEndedNoConsent : l10n.recordEndedOther(reason ?? '–');

enum RecordState { inProgress, finished, ended }

RecordState recordState(VisitRow visit) => switch (visit.status) {
  VisitStatus.completed => RecordState.finished,
  VisitStatus.ended => RecordState.ended,
  _ => RecordState.inProgress,
};

/// A small label with an icon and a word, so colour is never the only signal.
class RecordBadge extends StatelessWidget {
  const RecordBadge({super.key, required this.icon, required this.text, required this.color, this.filled = false});

  factory RecordBadge.state(AppLocalizations l10n, RecordState state) => switch (state) {
    RecordState.finished => RecordBadge(icon: Icons.lock, text: l10n.recordStatusFinished, color: AppColors.good),
    RecordState.ended => RecordBadge(icon: Icons.cancel_outlined, text: l10n.recordStatusEnded, color: Colors.black54),
    RecordState.inProgress => RecordBadge(icon: Icons.edit_note, text: l10n.recordStatusInProgress, color: AppColors.primary),
  };

  factory RecordBadge.excluded(AppLocalizations l10n) =>
      RecordBadge(icon: Icons.block, text: l10n.recordStatusExcluded, color: AppColors.bad, filled: true);

  factory RecordBadge.test(AppLocalizations l10n) =>
      RecordBadge(icon: Icons.science_outlined, text: l10n.badgeTest, color: AppColors.testBanner);

  factory RecordBadge.labPending(AppLocalizations l10n) =>
      RecordBadge(icon: Icons.hourglass_top, text: l10n.labPendingBadge, color: AppColors.warning);

  factory RecordBadge.reportsWaiting(AppLocalizations l10n, int count) =>
      RecordBadge(icon: Icons.hourglass_top_rounded, text: l10n.reportsWaitingCount('$count'), color: AppColors.labs);

  factory RecordBadge.classified(String text) =>
      RecordBadge(icon: Icons.verified_outlined, text: text, color: AppColors.good);

  final IconData icon;
  final String text;
  final Color color;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final fg = filled ? Colors.white : color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: filled ? color : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color, width: 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: fg),
          const SizedBox(width: 4),
          Flexible(
            child: Text(text, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: fg)),
          ),
        ],
      ),
    );
  }
}
