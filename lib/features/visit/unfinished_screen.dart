import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/app_database.dart';
import '../../core/db/db_providers.dart';
import '../../core/forms/form_providers.dart';
import '../../core/i18n/app_localizations.dart';
import '../../core/ui/empty_state.dart';
import '../../core/ui/illustrations.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui/app_scaffold.dart';
import 'visit_lists.dart';
import 'widgets/visit_parts.dart';

class UnfinishedScreen extends ConsumerWidget {
  const UnfinishedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final visits = ref.watch(unfinishedVisitsProvider).value;
    final form = ref.watch(visitFormProvider).value;

    Future<void> delete(VisitRow v) async {
      final ok = await confirmDanger(
        context,
        title: l10n.deleteTestVisitTitle,
        body: l10n.deleteTestVisitBody,
        action: l10n.delete,
      );
      if (!ok) return;
      final cleaner = await ref.read(testDataCleanerProvider.future);
      await cleaner.deleteTestVisit(v.id);
    }

    final Widget body;
    if (visits == null || form == null) {
      body = const Center(child: CircularProgressIndicator());
    } else if (visits.isEmpty) {
      body = ListView(
        padding: const EdgeInsets.all(AppSizes.gutter),
        children: [
          EmptyState(
            picture: Illustrations.allDone,
            message: l10n.unfinishedEmpty,
            action: l10n.backToHome,
            actionIcon: Icons.home_rounded,
            onAction: () => context.go('/'),
          ),
        ],
      );
    } else {
      final total = form.steps.length;
      final time = DateFormat('dd-MM-yyyy HH:mm', 'en');
      body = ListView.separated(
        padding: const EdgeInsets.all(AppSizes.gutter),
        itemCount: visits.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, i) {
          final v = visits[i];
          final step = v.currentStep.clamp(0, total - 1);
          return Card(
            margin: EdgeInsets.zero,
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => context.push('/visit/${v.id}'),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(v.studyId ?? l10n.noStudyIdYet, style: theme.textTheme.titleMedium),
                          const SizedBox(height: 4),
                          Text(
                            l10n.unfinishedStep(step + 1, total, form.steps[step].title.of(lang)),
                            style: theme.textTheme.bodyMedium,
                          ),
                          Text(l10n.lastSaved(time.format(v.updatedAt.toLocal())), style: theme.textTheme.bodySmall),
                        ],
                      ),
                    ),
                    if (v.isTest)
                      IconButton(
                        tooltip: l10n.deleteTestItem,
                        onPressed: () => delete(v),
                        icon: const Icon(Icons.delete_outline, color: AppColors.bad, size: 30),
                      ),
                    const Icon(Icons.chevron_right, size: 32),
                  ],
                ),
              ),
            ),
          );
        },
      );
    }

    return AppScaffold(title: Text(l10n.unfinishedTitle), body: body);
  }
}
