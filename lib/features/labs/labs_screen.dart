import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/lab_repository.dart';
import '../../core/forms/form_definition.dart';
import '../../core/forms/form_providers.dart';
import '../../core/i18n/app_localizations.dart';
import '../../core/ui/empty_state.dart';
import '../../core/ui/illustrations.dart';
import '../../core/ui/motion.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui/app_scaffold.dart';
import '../records/record_parts.dart';
import '../visit/widgets/question_tile.dart';
import 'labs_providers.dart';

bool _matches(FollowUpSummary f, bool pendingOnly, String search) {
  if (pendingOnly && (f.classified || f.participant.excluded)) return false;
  final query = search.trim().toUpperCase();
  if (query.isEmpty) return true;
  if (f.participant.studyId.toUpperCase().contains(query)) return true;
  return int.tryParse(query) == f.participant.serial;
}

/// "Add lab results": everyone with a finished visit, pending ones first by default.
class LabsScreen extends ConsumerStatefulWidget {
  const LabsScreen({super.key});

  @override
  ConsumerState<LabsScreen> createState() => _LabsScreenState();
}

class _LabsScreenState extends ConsumerState<LabsScreen> {
  final _search = TextEditingController();
  bool _pendingOnly = true;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final list = ref.watch(followUpsProvider).value;
    final visitForm = ref.watch(visitFormProvider).value;
    final labForm = ref.watch(labFormProvider).value;

    final Widget body;
    if (list == null || visitForm == null || labForm == null) {
      body = const Center(child: CircularProgressIndicator());
    } else if (list.isEmpty) {
      body = ListView(
        padding: const EdgeInsets.all(AppSizes.gutter),
        children: [EmptyState(picture: Illustrations.noRecords, message: l10n.labsEmpty)],
      );
    } else {
      final shown = [for (final f in list) if (_matches(f, _pendingOnly, _search.text)) f];
      body = ListView.separated(
        padding: const EdgeInsets.fromLTRB(AppSizes.gutter, 4, AppSizes.gutter, AppSizes.gutter),
        itemCount: shown.length + 1,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, i) {
          if (i == 0) {
            if (shown.isEmpty && _pendingOnly && _search.text.trim().isEmpty) {
              return EmptyState(picture: Illustrations.noLabsPending, message: l10n.labsNonePending);
            }
            return Text(
              shown.isEmpty ? l10n.recordsNoMatch : l10n.labsCount(shown.length),
              style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
            );
          }
          final f = shown[i - 1];
          return Rise(
            index: i,
            child: _FollowUpCard(key: ValueKey(f.participant.studyId), item: f, visitForm: visitForm, labForm: labForm),
          );
        },
      );
    }

    return AppScaffold(
      title: Text(l10n.labsTitle),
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
                ChoiceChip(
                  label: Text(l10n.labPendingBadge, style: const TextStyle(fontSize: 17)),
                  selected: _pendingOnly,
                  onSelected: (_) => setState(() => _pendingOnly = true),
                  materialTapTargetSize: MaterialTapTargetSize.padded,
                ),
                ChoiceChip(
                  label: Text(l10n.recordsFilterAll, style: const TextStyle(fontSize: 17)),
                  selected: !_pendingOnly,
                  onSelected: (_) => setState(() => _pendingOnly = false),
                  materialTapTargetSize: MaterialTapTargetSize.padded,
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Expanded(child: body),
        ],
      ),
    );
  }
}

class _FollowUpCard extends StatelessWidget {
  const _FollowUpCard({super.key, required this.item, required this.visitForm, required this.labForm});

  final FollowUpSummary item;
  final FormDefinition visitForm;
  final FormDefinition labForm;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final f = item;
    final cohortQuestion = visitForm.questionWithRole(QuestionRoles.cohort);
    final cohort = cohortQuestion?.choices.where((c) => c.value == f.participant.cohort).firstOrNull;
    final finished = f.visit.completedAt;
    final details = [
      if (cohort != null) choiceLabel(l10n, cohort, lang),
      if (finished != null) l10n.finishedAt(formatDate(finished)),
    ];

    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: f.participant.excluded ? AppColors.bad : Colors.black26),
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => context.push('/labs/${f.participant.studyId}'),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(f.participant.studyId, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        if (f.classified)
                          RecordBadge.classified(classificationText(l10n, lang, labForm, f.classification) ?? '–')
                        else
                          RecordBadge.labPending(l10n),
                        if (f.participant.excluded) RecordBadge.excluded(l10n),
                        if (f.participant.isTest) RecordBadge.test(l10n),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(details.join(' · '), style: theme.textTheme.bodySmall),
                    Text(l10n.labTestCount(f.tests.length), style: theme.textTheme.bodySmall),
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
