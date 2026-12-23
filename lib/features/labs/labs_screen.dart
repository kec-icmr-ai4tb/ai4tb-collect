import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/db_providers.dart';
import '../../core/db/lab_repository.dart';
import '../../core/identity/hospital_id.dart';
import '../../core/labs/lab_cards.dart';
import '../../core/ui/app_icons.dart';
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

enum _Filter { waiting, noFinal, all }

bool _matches(FollowUpSummary f, LabOverview overview, _Filter filter, String search) {
  final open = !f.participant.excluded;
  if (filter == _Filter.waiting && !(open && overview.waiting.isNotEmpty)) return false;
  if (filter == _Filter.noFinal && !(open && !f.classified)) return false;
  final query = search.trim().toUpperCase();
  if (query.isEmpty) return true;
  if (f.participant.studyId.toUpperCase().contains(query)) return true;
  return int.tryParse(query) == f.participant.serial;
}

/// "Add lab results": everyone with a finished visit; those with reports waiting first by default.
/// The search also finds a whole hospital patient ID (never parts of one), then asks to confirm.
class LabsScreen extends ConsumerStatefulWidget {
  const LabsScreen({super.key});

  @override
  ConsumerState<LabsScreen> createState() => _LabsScreenState();
}

class _LabsScreenState extends ConsumerState<LabsScreen> {
  final _search = TextEditingController();
  _Filter _filter = _Filter.waiting;

  /// Study IDs whose hospital ID is exactly the text typed (spaces and capitals ignored).
  List<String> _hospitalMatches = const [];
  int _lookup = 0;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _searchChanged(String text) async {
    setState(() {});
    final lookup = ++_lookup;
    final key = (await ref.read(visitFormProvider.future)).questionWithRole(QuestionRoles.hospitalId)?.key;
    final matches = key == null || text.trim().isEmpty
        ? const <String>[]
        : await ref.read(visitRepositoryProvider).findByIdentifier(key, text);
    if (mounted && lookup == _lookup) setState(() => _hospitalMatches = matches);
  }

  /// "Hospital ID X = Study ID Y. Is this the right patient?"
  Future<void> _confirmHospitalMatch(String hospitalId, String studyId) async {
    final l10n = AppLocalizations.of(context);
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: Icon(AppIcons.named('hospital_site'), size: 40, color: AppColors.primary),
        title: Text(l10n.hospitalMatchTitle),
        content: Text(
          l10n.hospitalMatchBody(normalizeHospitalId(hospitalId), studyId),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.answerNo)),
          FilledButton(
            key: const ValueKey('hospital_match_yes'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.hospitalMatchOpen),
          ),
        ],
      ),
    );
    if (yes == true && mounted) await context.push('/labs/$studyId');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final list = ref.watch(followUpsProvider).value;
    final visitForm = ref.watch(visitFormProvider).value;
    final labForm = ref.watch(labFormProvider).value;
    final cards = ref.watch(labCardsProvider).value;

    final Widget body;
    if (list == null || visitForm == null || labForm == null || cards == null) {
      body = const Center(child: CircularProgressIndicator());
    } else if (list.isEmpty) {
      body = ListView(
        padding: const EdgeInsets.all(AppSizes.gutter),
        children: [EmptyState(picture: Illustrations.noRecords, message: l10n.labsEmpty)],
      );
    } else {
      final overviews = {for (final f in list) f.participant.studyId: cards.of(f)};
      final shown = [
        for (final f in list)
          if (_matches(f, overviews[f.participant.studyId]!, _filter, _search.text)) f,
      ];
      final hospital = [
        for (final id in _hospitalMatches)
          if (list.any((f) => f.participant.studyId == id)) id,
      ];
      body = ListView.separated(
        padding: const EdgeInsets.fromLTRB(AppSizes.gutter, 4, AppSizes.gutter, AppSizes.gutter),
        itemCount: shown.length + hospital.length + 1,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, i) {
          if (i < hospital.length) {
            return _HospitalMatch(
              key: ValueKey('hospital_match_${hospital[i]}'),
              onTap: () => _confirmHospitalMatch(_search.text, hospital[i]),
            );
          }
          i -= hospital.length;
          if (i == 0) {
            if (shown.isEmpty && hospital.isEmpty && _filter != _Filter.all && _search.text.trim().isEmpty) {
              return EmptyState(picture: Illustrations.noLabsPending, message: l10n.labsNonePending);
            }
            return Text(
              shown.isEmpty && hospital.isEmpty ? l10n.recordsNoMatch : l10n.labsCount(shown.length),
              style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
            );
          }
          final f = shown[i - 1];
          return Rise(
            index: i,
            child: _FollowUpCard(
              key: ValueKey(f.participant.studyId),
              item: f,
              overview: overviews[f.participant.studyId]!,
              visitForm: visitForm,
              labForm: labForm,
            ),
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
              key: const ValueKey('labs_search'),
              controller: _search,
              onChanged: _searchChanged,
              textCapitalization: TextCapitalization.characters,
              autocorrect: false,
              enableSuggestions: false,
              style: const TextStyle(fontSize: 20),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: l10n.labsSearchHint,
                border: const OutlineInputBorder(),
                suffixIcon: _search.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: l10n.cancel,
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _search.clear();
                          unawaited(_searchChanged(''));
                        },
                      ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.gutter),
            child: Wrap(
              spacing: 8,
              children: [
                for (final (filter, label) in [
                  (_Filter.waiting, l10n.reportsWaiting),
                  (_Filter.noFinal, l10n.labsFilterNoFinal),
                  (_Filter.all, l10n.recordsFilterAll),
                ])
                  ChoiceChip(
                    key: ValueKey('labs_filter_${filter.name}'),
                    label: Text(label, style: const TextStyle(fontSize: 17)),
                    selected: _filter == filter,
                    onSelected: (_) => setState(() => _filter = filter),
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

/// A hospital-ID match: the ID is not shown in the list; tapping asks to confirm the patient.
class _HospitalMatch extends StatelessWidget {
  const _HospitalMatch({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Card(
      margin: EdgeInsets.zero,
      color: AppColors.primaryWash,
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: AppColors.primary, width: 2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        onTap: onTap,
        minTileHeight: 64,
        leading: Icon(AppIcons.named('hospital_site'), color: AppColors.primary, size: 32),
        title: Text(l10n.hospitalMatchFound, style: Theme.of(context).textTheme.titleMedium),
        trailing: const Icon(Icons.chevron_right, size: 32),
      ),
    );
  }
}

class _FollowUpCard extends StatelessWidget {
  const _FollowUpCard({
    super.key,
    required this.item,
    required this.overview,
    required this.visitForm,
    required this.labForm,
  });

  final FollowUpSummary item;
  final LabOverview overview;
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
                        if (overview.waiting.isNotEmpty) RecordBadge.reportsWaiting(l10n, overview.waiting.length),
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
