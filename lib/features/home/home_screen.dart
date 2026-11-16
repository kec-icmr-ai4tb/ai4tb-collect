import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/context/app_context.dart';
import '../../core/db/db_providers.dart';
import '../../core/forms/form_providers.dart';
import '../../core/i18n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui/app_scaffold.dart';
import '../../core/ui/message_banner.dart';
import '../visit/visit_lists.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  bool _starting = false;
  String? _error;

  Future<void> _start() async {
    setState(() {
      _starting = true;
      _error = null;
    });
    try {
      final appContext = await ref.read(appContextProvider.future);
      final form = await ref.read(visitFormProvider.future);
      final visit = await ref
          .read(visitRepositoryProvider)
          .createVisit(context: appContext, formId: form.formId, formVersion: form.version);
      if (mounted) unawaited(context.push('/visit/${visit.id}'));
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _starting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final unfinished = ref.watch(unfinishedVisitsProvider).value?.length;
    final today = ref.watch(participantsTodayProvider).value;

    return AppScaffold(
      title: Text(l10n.appTitle),
      body: ListView(
        padding: const EdgeInsets.all(AppSizes.gutter),
        children: [
          Row(
            children: [
              Expanded(child: _CountTile(label: l10n.homeParticipantsToday, count: today)),
              const SizedBox(width: 12),
              Expanded(child: _CountTile(label: l10n.homeUnfinished, count: unfinished)),
            ],
          ),
          const SizedBox(height: 24),
          if (_error != null) MessageBanner(icon: Icons.error_outline, text: l10n.openFailed(_error!)),
          SizedBox(
            height: 72,
            child: FilledButton.icon(
              onPressed: _starting ? null : _start,
              icon: const Icon(Icons.person_add, size: 28),
              label: Text(l10n.homeStart),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 64,
            child: OutlinedButton.icon(
              onPressed: () => context.push('/unfinished'),
              icon: const Icon(Icons.edit_note, size: 28),
              label: Text(l10n.homeContinue),
            ),
          ),
          const SizedBox(height: 40),
          TextButton.icon(
            onPressed: () => context.push('/cough-test'),
            icon: const Icon(Icons.mic),
            label: Text(l10n.homeCoughTest),
          ),
        ],
      ),
    );
  }
}

class _CountTile extends StatelessWidget {
  const _CountTile({required this.label, required this.count});

  final String label;
  final int? count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F4F8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.black26),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            count?.toString() ?? '–',
            style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w800, color: AppColors.primary),
          ),
          Text(label, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}
