import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/app_database.dart';
import '../../core/db/audit_repository.dart';
import '../../core/db/db_providers.dart';
import '../../core/forms/form_providers.dart';
import '../../core/i18n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui/app_scaffold.dart';
import '../../core/ui/motion.dart';
import '../records/history_tile.dart';

enum ActivityFilter { all, people, settings, participants }

final activityProvider = FutureProvider.autoDispose.family<List<AuditRow>, ActivityFilter>((ref, filter) {
  final repo = ref.watch(auditRepositoryProvider);
  final other = {...AuditActions.peopleActions, ...AuditActions.settingsActions};
  return switch (filter) {
    ActivityFilter.all => repo.all(),
    ActivityFilter.people => repo.all(actions: AuditActions.peopleActions),
    ActivityFilter.settings => repo.all(actions: AuditActions.settingsActions),
    ActivityFilter.participants => repo.all(notActions: other),
  };
});

/// Admin only: everything in the audit log on this phone, newest first.
class ActivityScreen extends ConsumerStatefulWidget {
  const ActivityScreen({super.key});

  @override
  ConsumerState<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends ConsumerState<ActivityScreen> {
  ActivityFilter _filter = ActivityFilter.all;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final entries = ref.watch(activityProvider(_filter));
    final visitForm = ref.watch(visitFormProvider).value;
    final labForm = ref.watch(labFormProvider).value;
    final labels = {
      ActivityFilter.all: l10n.recordsFilterAll,
      ActivityFilter.people: l10n.activityPeople,
      ActivityFilter.settings: l10n.activitySettings,
      ActivityFilter.participants: l10n.activityParticipants,
    };
    return AppScaffold(
      title: Text(l10n.activityTitle),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSizes.gutter, 12, AppSizes.gutter, 4),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final f in ActivityFilter.values)
                  ChoiceChip(label: Text(labels[f]!), selected: _filter == f, onSelected: (_) => setState(() => _filter = f)),
              ],
            ),
          ),
          Expanded(
            child: switch (entries) {
              AsyncData(:final value) when value.isEmpty => Center(child: Text(l10n.activityEmpty)),
              AsyncData(:final value) when visitForm != null => ListView.builder(
                padding: const EdgeInsets.all(AppSizes.gutter),
                itemCount: value.length,
                itemBuilder: (context, i) {
                  final e = value[i];
                  return Rise(
                    index: i,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (e.studyId case final id?)
                          Text(
                            [id, if (e.isTest) l10n.badgeTest].join(' · '),
                            style: Theme.of(context).textTheme.labelMedium?.copyWith(color: AppColors.primary),
                          ),
                        HistoryTile(entry: e, visitForm: visitForm, labForm: labForm),
                      ],
                    ),
                  );
                },
              ),
              AsyncError(:final error) => Center(child: Text(l10n.openFailed('$error'))),
              _ => const Center(child: CircularProgressIndicator()),
            },
          ),
        ],
      ),
    );
  }
}
