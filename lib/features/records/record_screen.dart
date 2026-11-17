import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/context/app_context.dart';
import '../../core/db/app_database.dart';
import '../../core/db/audit_repository.dart';
import '../../core/db/db_providers.dart';
import '../../core/forms/form_definition.dart';
import '../../core/i18n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui/app_scaffold.dart';
import '../../core/ui/message_banner.dart';
import '../visit/visit_controller.dart';
import '../visit/widgets/review_view.dart';
import '../visit/widgets/visit_parts.dart';
import 'amend_session.dart';
import 'record_parts.dart';
import 'records_providers.dart';

/// One participant's visit: status, every answer (read-only, with Amend once finished),
/// the change history, and exclude / include again.
class RecordScreen extends ConsumerWidget {
  const RecordScreen({super.key, required this.visitId});

  final String visitId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return switch (ref.watch(visitControllerProvider(visitId))) {
      AsyncData(:final value) => _RecordView(state: value),
      AsyncError(:final error) => AppScaffold(
        title: Text(l10n.recordsTitle),
        body: Padding(
          padding: const EdgeInsets.all(AppSizes.gutter),
          child: MessageBanner(
            icon: Icons.error_outline,
            text: error is VisitNotFound ? l10n.visitNotFound : l10n.openFailed('$error'),
          ),
        ),
      ),
      _ => AppScaffold(title: Text(l10n.recordsTitle), body: const Center(child: CircularProgressIndicator())),
    };
  }
}

class _RecordView extends ConsumerWidget {
  const _RecordView({required this.state});

  final VisitState state;

  List<(String, String)> _reasons(AppLocalizations l10n, List<String> codes) => [
    for (final c in codes) (c, changeReasonText(l10n, c)),
  ];

  Future<void> _amend(BuildContext context, WidgetRef ref, int step) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final visitId = state.visit.id;
    final reason = await pickReason(context, title: l10n.amendReasonTitle, reasons: _reasons(l10n, AmendReasons.all));
    if (reason == null || !context.mounted) return;
    ref.read(amendReasonProvider(visitId).notifier).set(reason);
    messenger.hideCurrentSnackBar();
    final saved = await context.push<bool>('/records/$visitId/amend/$step');
    if (saved == true) messenger.showSnackBar(SnackBar(content: Text(l10n.amendSaved)));
  }

  Future<void> _exclude(BuildContext context, WidgetRef ref, String studyId) async {
    final l10n = AppLocalizations.of(context);
    final reason = await pickReason(context, title: l10n.excludeReasonTitle, reasons: _reasons(l10n, ExcludeReasons.all));
    if (reason == null || !context.mounted) return;
    final ok = await confirmDanger(
      context,
      title: l10n.excludeConfirmTitle(studyId),
      body: l10n.excludeConfirmBody,
      action: l10n.exclude,
    );
    if (!ok) return;
    final stamp = AuditStamp.of(await ref.read(appContextProvider.future), reason);
    await ref.read(amendRepositoryProvider).exclude(studyId, stamp);
  }

  Future<void> _include(BuildContext context, WidgetRef ref, String studyId) async {
    final l10n = AppLocalizations.of(context);
    final reason = await pickReason(context, title: l10n.includeReasonTitle, reasons: _reasons(l10n, IncludeReasons.all));
    if (reason == null) return;
    final stamp = AuditStamp.of(await ref.read(appContextProvider.future), reason);
    await ref.read(amendRepositoryProvider).include(studyId, stamp);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final visit = state.visit;
    final studyId = visit.studyId;
    final participant = studyId == null ? null : ref.watch(participantProvider(studyId)).value;
    final history = ref.watch(historyProvider((visitId: visit.id, studyId: studyId))).value;
    final status = recordState(visit);
    final excluded = participant?.excluded ?? false;
    final total = state.form.steps.length;

    final statusLine = switch (status) {
      RecordState.finished => l10n.finishedAt(formatTime(visit.completedAt ?? visit.updatedAt)),
      RecordState.ended => endReasonText(l10n, visit.endReason),
      RecordState.inProgress => l10n.unfinishedStep(state.step + 1, total, state.currentStep.title.of(lang)),
    };

    return AppScaffold(
      title: Text(studyId ?? l10n.recordsTitle),
      body: ListView(
        padding: const EdgeInsets.all(AppSizes.gutter),
        children: [
          if (studyId != null)
            StudyIdCard(studyId: studyId, showHint: false)
          else
            Text(l10n.noStudyIdYet, style: theme.textTheme.titleLarge),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              RecordBadge.state(l10n, status),
              if (excluded) RecordBadge.excluded(l10n),
              if (visit.isTest) RecordBadge.test(l10n),
            ],
          ),
          const SizedBox(height: 8),
          Text(statusLine, style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700)),
          Text(l10n.recordStarted(formatTime(visit.createdAt)), style: theme.textTheme.bodySmall),
          Text(l10n.recordDetailsLine(visit.operatorId, visit.deviceModel, visit.formVersion), style: theme.textTheme.bodySmall),
          if (excluded && participant != null) ...[
            const SizedBox(height: 12),
            InfoBox(
              color: const Color(0xFFFDECEA),
              border: AppColors.bad,
              children: [
                Text(
                  '⊘ ${l10n.excludedBanner(changeReasonText(l10n, participant.excludedReason))}',
                  style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700, color: AppColors.bad),
                ),
                if (participant.excludedAt case final at?)
                  Text(l10n.excludedOn(formatTime(at), participant.excludedBy ?? '–'), style: theme.textTheme.bodySmall),
              ],
            ),
          ],
          const SizedBox(height: 16),
          if (status == RecordState.inProgress) ...[
            FilledButton.icon(
              onPressed: () => context.push('/visit/${visit.id}'),
              icon: const Icon(Icons.edit_note),
              label: Text(l10n.recordContinue),
            ),
            const SizedBox(height: 16),
          ],
          if (status == RecordState.finished) ...[
            InfoBox(children: [Text(l10n.recordAmendHint, style: theme.textTheme.bodyMedium)]),
            const SizedBox(height: 16),
          ],
          ReviewView(
            state: state,
            header: false,
            editLabel: l10n.amend,
            onEdit: status == RecordState.finished ? (i) => _amend(context, ref, i) : null,
            stepCount: status == RecordState.ended ? visit.currentStep + 1 : null,
          ),
          const SizedBox(height: 16),
          Text(l10n.historyTitle, style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          if (history == null)
            const Center(child: CircularProgressIndicator())
          else if (history.isEmpty)
            Text(l10n.historyEmpty, style: theme.textTheme.bodyMedium)
          else
            for (final a in history) _HistoryTile(key: ValueKey(a.id), entry: a, form: state.form),
          if (participant != null) ...[
            const SizedBox(height: 32),
            if (excluded)
              OutlinedButton.icon(
                onPressed: () => _include(context, ref, participant.studyId),
                icon: const Icon(Icons.undo),
                label: Text(l10n.includeParticipant),
              )
            else
              OutlinedButton.icon(
                onPressed: () => _exclude(context, ref, participant.studyId),
                icon: const Icon(Icons.block),
                label: Text(l10n.excludeParticipant),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.bad,
                  side: const BorderSide(color: AppColors.bad, width: 2),
                ),
              ),
          ],
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

/// What one change-history entry says, in plain words.
String historyText(AppLocalizations l10n, String lang, FormDefinition form, AuditRow a) {
  final q = form.questions[a.target];
  final label = q?.label.of(lang) ?? a.target ?? '';
  String value(String? v) => (q == null ? v : displayAnswer(l10n, lang, q, v)) ?? l10n.historyEmptyValue;
  final file = a.target ?? '';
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
    _ => a.action,
  };
}

class _HistoryTile extends StatelessWidget {
  const _HistoryTile({super.key, required this.entry, required this.form});

  final AuditRow entry;
  final FormDefinition form;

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
          Text(historyText(l10n, lang, form, entry), style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
          Text(
            l10n.historyMeta(formatTime(entry.at), entry.operatorId, changeReasonText(l10n, entry.reason)),
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
