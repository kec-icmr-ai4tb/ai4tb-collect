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
import '../export/export_providers.dart';
import '../labs/labs_providers.dart';
import '../visit/visit_lists.dart';
import '../visit/widgets/visit_parts.dart';

/// Taps on the version line that open the developer tools.
const _devTaps = 7;

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  bool _starting = false;
  bool _deleting = false;
  String? _error;
  String? _notice;
  int _versionTaps = 0;

  Future<void> _start() async {
    setState(() {
      _starting = true;
      _error = null;
      _notice = null;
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

  Future<void> _deleteTestData() async {
    final l10n = AppLocalizations.of(context);
    final ok = await confirmDanger(
      context,
      title: l10n.deleteTestDataTitle,
      body: l10n.deleteTestDataBody,
      action: l10n.delete,
    );
    if (!ok) return;
    setState(() {
      _deleting = true;
      _error = null;
      _notice = null;
    });
    try {
      final result = await (await ref.read(testDataCleanerProvider.future)).deleteAllTestData();
      if (mounted) setState(() => _notice = l10n.deleteTestDataDone('${result.visits}', '${result.files}'));
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  void _tapVersion() {
    _versionTaps++;
    if (_versionTaps >= _devTaps) {
      _versionTaps = 0;
      unawaited(context.push('/dev'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final unfinished = ref.watch(unfinishedVisitsProvider).value?.length;
    final today = ref.watch(participantsTodayProvider).value;
    final appContext = ref.watch(appContextProvider).value;
    final labPending = ref.watch(labPendingCountProvider).value;
    final notExported = appContext == null ? null : ref.watch(notExportedProvider(appContext.isTest)).value;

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
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _CountTile(label: l10n.labPendingBadge, count: labPending)),
              const SizedBox(width: 12),
              Expanded(child: _CountTile(label: l10n.homeNotExported, count: notExported)),
            ],
          ),
          const SizedBox(height: 24),
          if (_error != null) MessageBanner(icon: Icons.error_outline, text: l10n.openFailed(_error!)),
          if (_notice != null)
            MessageBanner(
              icon: Icons.check_circle_outline,
              text: _notice!,
              actionLabel: l10n.dismiss,
              onTap: () => setState(() => _notice = null),
            ),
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
          const SizedBox(height: 16),
          SizedBox(
            height: 64,
            child: OutlinedButton.icon(
              onPressed: () => context.push('/records'),
              icon: const Icon(Icons.folder_open, size: 28),
              label: Text(l10n.homeRecords),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 64,
            child: OutlinedButton.icon(
              onPressed: () => context.push('/labs'),
              icon: const Icon(Icons.biotech, size: 28),
              label: Text(l10n.homeLabs),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 64,
            child: OutlinedButton.icon(
              onPressed: () => context.push('/export'),
              icon: const Icon(Icons.archive_outlined, size: 28),
              label: Text(l10n.homeExport),
            ),
          ),
          if (appContext?.isTest ?? false) ...[
            const SizedBox(height: 48),
            OutlinedButton.icon(
              onPressed: _deleting ? null : _deleteTestData,
              icon: const Icon(Icons.delete_sweep_outlined),
              label: Text(l10n.deleteTestData),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.bad,
                side: const BorderSide(color: AppColors.bad, width: 2),
              ),
            ),
          ],
          const SizedBox(height: 32),
          if (appContext != null)
            GestureDetector(
              onTap: _tapVersion,
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  l10n.appVersion(appContext.appVersion),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(color: Colors.black54),
                ),
              ),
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
