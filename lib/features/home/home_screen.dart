import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/auth/auth_controller.dart';
import '../../core/context/app_context.dart';
import '../../core/db/db_providers.dart';
import '../../core/forms/form_providers.dart';
import '../../core/i18n/app_localizations.dart';
import '../../core/i18n/language_switch.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui/app_icons.dart';
import '../../core/ui/app_scaffold.dart';
import '../../core/ui/illustrations.dart';
import '../../core/ui/message_banner.dart';
import '../../core/ui/motion.dart';
import '../export/export_providers.dart';
import '../labs/labs_providers.dart';
import '../login/people_widgets.dart';
import '../visit/visit_lists.dart';
import 'site_picker.dart';

/// Home: who is signed in, today's numbers, Start new participant, the other tasks,
/// and (for the admin) Export, Settings and the Activity log.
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
      final current = await ref.read(appContextProvider.future);
      if (!mounted) return;
      if (await confirmVisitSite(context, ref, current.siteCode) == null) return;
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
    final theme = Theme.of(context);
    final unfinished = ref.watch(unfinishedVisitsProvider).value?.length;
    final today = ref.watch(participantsTodayProvider).value;
    final appContext = ref.watch(appContextProvider).value;
    final labPending = ref.watch(reportsWaitingProvider).value?.length;
    final notExported = appContext == null ? null : ref.watch(notExportedProvider(appContext.isTest)).value;
    final admin = appContext?.isAdmin ?? false;
    final signedIn = ref.watch(signedInWorkerProvider) != null;

    return PopScope(
      canPop: signedIn,
      child: Scaffold(
        body: Column(
          children: [
            const _Header(),
            if (appContext?.isTest ?? false) TestBanner(registered: appContext!.registered),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(AppSizes.gutter, 16, AppSizes.gutter, 24),
                children: [
                  Rise(
                    child: Row(
                      children: [
                        Expanded(
                          child: _CountTile(
                            label: l10n.homeParticipantsToday,
                            count: today,
                            icon: AppIcons.named('people'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _CountTile(
                            label: l10n.homeUnfinished,
                            count: unfinished,
                            icon: AppIcons.named('unfinished'),
                            fg: AppColors.warning,
                            bg: AppColors.warningSoft,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Rise(
                    index: 1,
                    child: Row(
                      children: [
                        Expanded(
                          child: _CountTile(
                            key: const ValueKey('reports_waiting_tile'),
                            label: l10n.reportsWaiting,
                            count: labPending,
                            icon: AppIcons.named('report_waiting'),
                            fg: AppColors.labs,
                            bg: AppColors.labsSoft,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _CountTile(
                            label: l10n.homeNotExported,
                            count: notExported,
                            icon: AppIcons.named('export'),
                            fg: AppColors.good,
                            bg: AppColors.goodSoft,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (_error != null) MessageBanner(icon: Icons.error_outline_rounded, text: l10n.openFailed(_error!)),
                  if (appContext != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _WorkingAt(site: appContext.siteCode),
                    ),
                  Rise(index: 2, child: _StartCard(onTap: _starting ? null : _start)),
                  const SizedBox(height: 16),
                  Rise(
                    index: 3,
                    child: _TaskRow(
                      icon: AppIcons.named('unfinished'),
                      label: l10n.homeContinue,
                      count: unfinished,
                      onTap: () => context.push('/unfinished'),
                    ),
                  ),
                  Rise(
                    index: 4,
                    child: _TaskRow(
                      icon: AppIcons.named('labs'),
                      label: l10n.homeLabs,
                      count: labPending,
                      colour: AppColors.labs,
                      onTap: () => context.push('/labs'),
                    ),
                  ),
                  Rise(
                    index: 5,
                    child: _TaskRow(
                      icon: AppIcons.named('records'),
                      label: l10n.homeRecords,
                      onTap: () => context.push('/records'),
                    ),
                  ),
                  Rise(
                    index: 6,
                    child: _TaskRow(
                      key: const ValueKey('home_dataset'),
                      icon: AppIcons.named('dataset'),
                      label: l10n.homeDataset,
                      onTap: () => context.push('/dataset'),
                    ),
                  ),
                  if (admin) ...[
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        const Icon(Icons.shield_rounded, color: AppColors.primary, size: 22),
                        const SizedBox(width: 8),
                        Text(l10n.homeAdminOnly, style: theme.textTheme.titleSmall?.copyWith(color: AppColors.primary)),
                      ],
                    ),
                    const SizedBox(height: 10),
                    for (final (i, (route, icon, label, count)) in [
                      ('/export', AppIcons.named('export'), l10n.homeExport, notExported),
                      ('/upload', AppIcons.named('upload'), l10n.homeUpload, null),
                      ('/settings', AppIcons.named('settings'), l10n.settingsTitle, null),
                      ('/activity', AppIcons.named('activity'), l10n.activityTitle, null),
                    ].indexed)
                      Rise(
                        index: 7 + i,
                        child: _TaskRow(icon: icon, label: label, count: count, onTap: () => context.push(route)),
                      ),
                  ],
                  const SizedBox(height: 16),
                  if (appContext != null)
                    Text(
                      l10n.appVersion(appContext.appVersion),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Blue header: the person's avatar (tap to lock / switch person), greeting and name,
/// site and date chips, language switch.
class _Header extends ConsumerWidget {
  const _Header();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final me = ref.watch(signedInWorkerProvider);
    final site = ref.watch(appContextProvider).value?.siteCode;
    final now = DateTime.now();
    final greeting = now.hour < 12
        ? l10n.greetingMorning
        : (now.hour < 17 ? l10n.greetingAfternoon : l10n.greetingEvening);
    final date = DateFormat('d MMM yyyy', 'en').format(now);
    Widget chip(IconData icon, String label) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(16)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: Colors.white),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: text.labelMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
    return Container(
      color: AppColors.primary,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSizes.gutter, 14, 8, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (me != null)
                    Tooltip(
                      message: l10n.lockSwitch,
                      child: Semantics(
                        button: true,
                        label: l10n.lockSwitch,
                        child: InkResponse(
                          key: const ValueKey('lock_switch'),
                          onTap: () => ref.read(authProvider.notifier).lock(),
                          radius: 30,
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Container(
                                width: 50,
                                height: 50,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.18),
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white.withValues(alpha: 0.7), width: 1.5),
                                ),
                                child: Text(
                                  initials(me.displayName),
                                  textScaler: TextScaler.noScaling,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 18,
                                  ),
                                ),
                              ),
                              const Positioned(
                                right: -4,
                                bottom: -4,
                                child: CircleAvatar(
                                  radius: 11,
                                  backgroundColor: Colors.white,
                                  child: Icon(Icons.lock_rounded, size: 14, color: AppColors.primary),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(greeting, style: text.bodyMedium?.copyWith(color: Colors.white.withValues(alpha: 0.85))),
                        Text(me?.displayName ?? '', style: text.headlineSmall?.copyWith(color: Colors.white)),
                      ],
                    ),
                  ),
                  const LanguageSwitch(),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (site != null) chip(Icons.location_on_rounded, siteName(l10n, site)),
                  chip(Icons.calendar_today_rounded, date),
                  if (me != null) chip(Icons.badge_rounded, '${me.id} · ${roleLabel(l10n, me.role)}'),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CountTile extends StatelessWidget {
  const _CountTile({
    super.key,
    required this.label,
    required this.count,
    required this.icon,
    this.fg = AppColors.primary,
    this.bg = AppColors.primarySoft,
  });

  final String label;
  final int? count;
  final IconData icon;
  final Color fg;
  final Color bg;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.button),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: count == null
                    ? Text('–', style: theme.textTheme.headlineMedium)
                    : CountUp(value: count!, style: theme.textTheme.headlineMedium?.copyWith(fontSize: 30)),
              ),
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
                child: Icon(icon, color: fg, size: 22),
              ),
            ],
          ),
          Text(label, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}

/// "Working at: (hospital)" with Change. The site starts every new study ID.
class _WorkingAt extends ConsumerWidget {
  const _WorkingAt({required this.site});

  final String site;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.button),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: [
          Icon(AppIcons.named('hospital_site'), color: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.workingAt, style: text.bodySmall),
                Text('${siteName(l10n, site)} ($site)', style: text.titleMedium),
              ],
            ),
          ),
          TextButton(
            key: const ValueKey('working_at_change'),
            onPressed: () => changeWorkingSite(context, ref, site),
            child: Text(l10n.change),
          ),
        ],
      ),
    );
  }
}

/// The big "Start new participant" card: the only element with a soft coloured shadow.
class _StartCard extends StatelessWidget {
  const _StartCard({required this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(color: AppColors.primary.withValues(alpha: 0.28), blurRadius: 24, offset: const Offset(0, 10)),
        ],
      ),
      child: Material(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ColoredBox(
                color: AppColors.primaryWash,
                child: IllustrationView(Illustrations.homeStart, semanticLabel: l10n.picHomeStart),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 14, 14, 16),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l10n.homeStart, style: text.titleLarge?.copyWith(color: Colors.white)),
                          Text(
                            l10n.homeStartHint,
                            style: text.bodyMedium?.copyWith(color: Colors.white.withValues(alpha: 0.85)),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.16), shape: BoxShape.circle),
                      child: const Icon(Icons.arrow_forward_rounded, color: Colors.white),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One task row: icon, label, optional count badge, arrow.
class _TaskRow extends StatelessWidget {
  const _TaskRow({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.count,
    this.colour = AppColors.primary,
  });

  final IconData icon;
  final String label;
  final int? count;
  final Color colour;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.button),
          side: const BorderSide(color: AppColors.line),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadii.button),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 64),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: colour.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, color: colour),
                  ),
                  const SizedBox(width: 14),
                  Expanded(child: Text(label, style: text.titleMedium)),
                  if (count != null && count! > 0)
                    Container(
                      constraints: const BoxConstraints(minWidth: 30),
                      height: 30,
                      padding: const EdgeInsets.symmetric(horizontal: 9),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: colour, borderRadius: BorderRadius.circular(15)),
                      child: Text(
                        '$count',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16),
                      ),
                    ),
                  const SizedBox(width: 4),
                  const Icon(Icons.chevron_right_rounded, color: AppColors.inkSoft),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
