import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/audio_repository.dart';
import '../../core/db/records_repository.dart';
import '../../core/db/visit_repository.dart';
import '../../core/forms/form_definition.dart';
import '../../core/forms/form_providers.dart';
import '../../core/i18n/app_localizations.dart';
import '../../core/ui/empty_state.dart';
import '../../core/ui/illustrations.dart';
import '../../core/ui/motion.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui/app_scaffold.dart';
import '../labs/labs_providers.dart';
import '../visit/widgets/question_tile.dart';
import 'record_parts.dart';
import 'records_providers.dart';

enum RecordFilter { all, inProgress, finished, labPending, ended, excluded }

bool _matches(RecordSummary r, RecordFilter filter, String search) {
  final state = recordState(r.visit);
  final ok = switch (filter) {
    RecordFilter.all => true,
    RecordFilter.inProgress => state == RecordState.inProgress,
    RecordFilter.finished => state == RecordState.finished && !r.excluded,
    RecordFilter.labPending => r.labPending,
    RecordFilter.ended => state == RecordState.ended,
    RecordFilter.excluded => r.excluded,
  };
  if (!ok) return false;
  final query = search.trim().toUpperCase();
  if (query.isEmpty) return true;
  final id = r.visit.studyId?.toUpperCase();
  if (id == null) return false;
  if (id.contains(query)) return true;
  if (r.participant?.datasetId?.toUpperCase().contains(query) ?? false) return true;
  final number = int.tryParse(query);
  return number != null && r.participant?.serial == number;
}

class RecordsScreen extends ConsumerStatefulWidget {
  const RecordsScreen({super.key});

  @override
  ConsumerState<RecordsScreen> createState() => _RecordsScreenState();
}

class _RecordsScreenState extends ConsumerState<RecordsScreen> {
  final _search = TextEditingController();
  RecordFilter _filter = RecordFilter.all;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  String _filterText(AppLocalizations l10n, RecordFilter f) => switch (f) {
    RecordFilter.all => l10n.recordsFilterAll,
    RecordFilter.inProgress => l10n.recordStatusInProgress,
    RecordFilter.finished => l10n.recordStatusFinished,
    RecordFilter.labPending => l10n.labPendingBadge,
    RecordFilter.ended => l10n.recordStatusEnded,
    RecordFilter.excluded => l10n.recordStatusExcluded,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final records = ref.watch(recordsProvider).value;
    final waiting = ref.watch(reportsWaitingProvider).value ?? const <String, int>{};
    final form = ref.watch(visitFormProvider).value;

    final Widget list;
    if (records == null || form == null) {
      list = const Center(child: CircularProgressIndicator());
    } else if (records.isEmpty) {
      list = ListView(
        padding: const EdgeInsets.all(AppSizes.gutter),
        children: [
          EmptyState(
            picture: Illustrations.noRecords,
            message: l10n.recordsEmpty,
            action: l10n.backToHome,
            actionIcon: Icons.home_rounded,
            onAction: () => context.go('/'),
          ),
        ],
      );
    } else {
      final shown = [for (final r in records) if (_matches(r, _filter, _search.text)) r];
      list = ListView.separated(
        padding: const EdgeInsets.fromLTRB(AppSizes.gutter, 4, AppSizes.gutter, AppSizes.gutter),
        itemCount: shown.length + 1,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, i) {
          if (i == 0) {
            return Text(
              shown.isEmpty ? l10n.recordsNoMatch : l10n.recordsCount('${shown.length}'),
              style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
            );
          }
          final r = shown[i - 1];
          return Rise(
            index: i,
            child: _RecordCard(
              key: ValueKey(r.visit.id),
              record: r,
              form: form,
              reportsWaiting: r.visit.status == VisitStatus.completed ? waiting[r.visit.studyId] ?? 0 : 0,
            ),
          );
        },
      );
    }

    return AppScaffold(
      title: Text(l10n.recordsTitle),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSizes.gutter, 12, AppSizes.gutter, 8),
            child: TextField(
              controller: _search,
              onChanged: (_) => setState(() {}),
              textCapitalization: TextCapitalization.characters,
              style: const TextStyle(fontSize: 20),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: l10n.recordsSearchHint,
                border: const OutlineInputBorder(),
                suffixIcon: _search.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: l10n.cancel,
                        icon: const Icon(Icons.clear),
                        onPressed: () => setState(_search.clear),
                      ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.gutter),
            child: Wrap(
              spacing: 8,
              children: [
                for (final f in RecordFilter.values)
                  ChoiceChip(
                    label: Text(_filterText(l10n, f), style: const TextStyle(fontSize: 17)),
                    selected: _filter == f,
                    onSelected: (_) => setState(() => _filter = f),
                    materialTapTargetSize: MaterialTapTargetSize.padded,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Expanded(child: list),
        ],
      ),
    );
  }
}

class _RecordCard extends StatelessWidget {
  const _RecordCard({super.key, required this.record, required this.form, this.reportsWaiting = 0});

  final RecordSummary record;
  final FormDefinition form;
  final int reportsWaiting;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final r = record;
    final state = recordState(r.visit);
    final cohortQuestion = form.questionWithRole(QuestionRoles.cohort);
    final cohort = cohortQuestion?.choices.where((c) => c.value == r.participant?.cohort).firstOrNull;

    final details = [
      if (cohort != null) choiceLabel(l10n, cohort, lang),
      l10n.recordStarted(formatDate(r.visit.createdAt)),
    ];
    final cough = switch (r.cough?.status) {
      AttemptStatus.accepted => l10n.recordCoughOk,
      AttemptStatus.acceptedFlagged => l10n.recordCoughFlagged,
      _ => l10n.recordCoughNone,
    };
    final media = [
      if (state != RecordState.ended) cough,
      if (r.xrayCount > 0) l10n.recordXrayCount('${r.xrayCount}'),
      if (r.labTests > 0) l10n.labTestCount(r.labTests),
      if (r.amendments > 0) l10n.recordAmendedCount('${r.amendments}'),
    ];

    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: r.excluded ? AppColors.bad : Colors.black26, width: r.excluded ? 2 : 1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => context.push('/records/${r.visit.id}'),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(r.visit.studyId ?? l10n.noStudyIdYet, style: theme.textTheme.titleMedium),
                    if (r.participant?.datasetId case final datasetId?)
                      Text(datasetId, style: theme.textTheme.bodySmall?.copyWith(color: AppColors.inkSoft)),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        RecordBadge.state(l10n, state),
                        if (reportsWaiting > 0) RecordBadge.reportsWaiting(l10n, reportsWaiting),
                        if (r.labPending) RecordBadge.labPending(l10n),
                        if (r.excluded) RecordBadge.excluded(l10n),
                        if (r.visit.isTest) RecordBadge.test(l10n),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(details.join(' · '), style: theme.textTheme.bodySmall),
                    if (media.isNotEmpty) Text(media.join(' · '), style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, size: 32),
            ],
          ),
        ),
      ),
    );
  }
}
