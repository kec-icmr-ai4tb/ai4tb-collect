import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/forms/form_providers.dart';
import '../../core/i18n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui/app_scaffold.dart';
import 'visit_lists.dart';

class UnfinishedScreen extends ConsumerWidget {
  const UnfinishedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final visits = ref.watch(unfinishedVisitsProvider).value;
    final form = ref.watch(visitFormProvider).value;

    final Widget body;
    if (visits == null || form == null) {
      body = const Center(child: CircularProgressIndicator());
    } else if (visits.isEmpty) {
      body = Padding(
        padding: const EdgeInsets.all(AppSizes.gutter),
        child: Text(l10n.unfinishedEmpty, style: theme.textTheme.bodyLarge),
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
          final stepLine = v.currentStep >= total
              ? l10n.stepsDoneTitle(total)
              : l10n.unfinishedStep(v.currentStep + 1, total, form.steps[v.currentStep].title.of(lang));
          return Card(
            margin: EdgeInsets.zero,
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => context.push('/visit/${v.id}'),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(v.studyId ?? l10n.noStudyIdYet, style: theme.textTheme.titleMedium),
                          const SizedBox(height: 4),
                          Text(stepLine, style: theme.textTheme.bodyMedium),
                          Text(l10n.lastSaved(time.format(v.updatedAt.toLocal())), style: theme.textTheme.bodySmall),
                        ],
                      ),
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
