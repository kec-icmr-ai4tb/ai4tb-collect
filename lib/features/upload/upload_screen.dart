import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/cloud/cloud_store.dart';
import '../../core/cloud/dataset_uploader.dart';
import '../../core/context/app_context.dart';
import '../../core/db/audit_repository.dart';
import '../../core/export/dataset_exporter.dart';
import '../../core/i18n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui/app_scaffold.dart';
import '../../core/ui/message_banner.dart';
import '../../core/ui/motion.dart';
import '../export/export_providers.dart';
import '../records/record_parts.dart';
import '../visit/widgets/visit_parts.dart';
import 'upload_providers.dart';

/// "Upload to Google Drive": connect the project account, see what is waiting, upload it.
class UploadScreen extends ConsumerStatefulWidget {
  const UploadScreen({super.key});

  @override
  ConsumerState<UploadScreen> createState() => _UploadScreenState();
}

class _UploadScreenState extends ConsumerState<UploadScreen> {
  bool? _test;
  bool _busy = false;
  Object? _accountError;

  Future<AuditStamp> _stamp() async => AuditStamp.of(await ref.read(appContextProvider.future), null);

  Future<void> _connect() async {
    setState(() {
      _busy = true;
      _accountError = null;
    });
    try {
      await ref.read(cloudSettingsProvider).connect(await _stamp());
    } catch (e) {
      if (mounted) setState(() => _accountError = e);
    } finally {
      ref.invalidate(connectedAccountProvider);
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _disconnect(String email) async {
    final l10n = AppLocalizations.of(context);
    final ok = await confirmDanger(
      context,
      title: l10n.uploadDisconnectTitle,
      body: l10n.uploadDisconnectBody(email),
      action: l10n.uploadDisconnect,
    );
    if (!ok) return;
    setState(() => _busy = true);
    try {
      await ref.read(cloudSettingsProvider).disconnect(await _stamp());
    } catch (e) {
      if (mounted) setState(() => _accountError = e);
    } finally {
      ref.invalidate(connectedAccountProvider);
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _setXray(bool on) async {
    await ref.read(cloudSettingsProvider).setIncludeXray(on, await _stamp());
    ref.invalidate(uploadXrayProvider);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final account = ref.watch(connectedAccountProvider);
    final studyPreview = ref.watch(exportPreviewProvider(false)).value;
    final testPreview = ref.watch(exportPreviewProvider(true)).value;
    final includeXray = ref.watch(uploadXrayProvider).value ?? true;
    final upload = ref.watch(uploadControllerProvider);

    if (!account.hasValue || studyPreview == null || testPreview == null) {
      return AppScaffold(
        title: Text(l10n.uploadTitle),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    final email = account.value;
    final test = upload.running
        ? upload.test!
        : _test ?? (studyPreview.participants == 0 && testPreview.participants > 0);
    final participants = test ? testPreview.participants : studyPreview.participants;
    final pending = ref.watch(uploadPendingProvider(test));
    final canUpload = email != null && participants > 0 && !upload.running && !_busy;

    return AppScaffold(
      title: Text(l10n.uploadTitle),
      body: ListView(
        padding: const EdgeInsets.all(AppSizes.gutter),
        children: [
          Text(l10n.uploadIntro, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 16),
          _AccountCard(
            email: email,
            busy: _busy,
            locked: upload.running,
            onConnect: _connect,
            onDisconnect: () => _disconnect(email!),
          ),
          if (_accountError case final e?) ...[
            const SizedBox(height: 8),
            MessageBanner(
              icon: Icons.error_outline_rounded,
              text: uploadErrorText(l10n, e, email),
              actionLabel: l10n.dismiss,
              onTap: () => setState(() => _accountError = null),
            ),
          ],
          const SizedBox(height: 20),
          Text(l10n.exportWhich, style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (isTest, label) in [
                (false, l10n.exportStudyData('${studyPreview.participants}')),
                (true, l10n.exportTestData('${testPreview.participants}')),
              ])
                ChoiceChip(
                  key: ValueKey('upload_${isTest ? 'test' : 'study'}'),
                  label: Text(label, style: const TextStyle(fontSize: 17)),
                  selected: test == isTest,
                  onSelected: upload.running ? null : (_) => setState(() => _test = isTest),
                  materialTapTargetSize: MaterialTapTargetSize.padded,
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (participants == 0)
            InfoBox(children: [Text(l10n.uploadNothing, style: theme.textTheme.bodyMedium)])
          else
            switch (pending) {
              AsyncData(:final value) => _PendingCard(pending: value, test: test),
              AsyncError(:final error) => MessageBanner(
                icon: Icons.error_outline_rounded,
                text: l10n.saveError('$error'),
              ),
              _ => const Center(
                child: Padding(padding: EdgeInsets.all(12), child: CircularProgressIndicator()),
              ),
            },
          const SizedBox(height: 8),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: includeXray,
            onChanged: upload.running ? null : _setXray,
            title: Text(l10n.exportIncludeXray, style: theme.textTheme.titleMedium),
            subtitle: Text(
              '⚠ ${l10n.exportXrayWarning}',
              style: theme.textTheme.bodySmall?.copyWith(color: AppColors.warning),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 64,
            child: FilledButton.icon(
              key: const ValueKey('upload_now'),
              onPressed: canUpload ? () => ref.read(uploadControllerProvider.notifier).start(test: test) : null,
              icon: const Icon(Icons.cloud_upload_rounded, size: 28),
              label: Text(l10n.uploadNow),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            email == null ? l10n.uploadNeedsAccount : l10n.uploadMobileData,
            style: theme.textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
          if (upload.running) ...[const SizedBox(height: 16), _ProgressCard(progress: upload.progress)],
          if (upload.result case final result?) ...[const SizedBox(height: 16), _ResultCard(result: result)],
          if (upload.error case final error?) ...[
            const SizedBox(height: 16),
            MessageBanner(
              icon: Icons.error_outline_rounded,
              text: uploadErrorText(l10n, error, email),
              actionLabel: l10n.dismiss,
              onTap: () => ref.read(uploadControllerProvider.notifier).clear(),
            ),
          ],
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

String uploadErrorText(AppLocalizations l10n, Object e, String? expected) => switch (e) {
  CloudUnavailable() => l10n.uploadErrorOffline,
  CloudFull() => l10n.uploadErrorFull,
  NothingToExport() => l10n.uploadNothing,
  CloudSignInNeeded(:final detail) when detail.startsWith('canceled') => l10n.uploadErrorCancelled,
  CloudSignInNeeded(:final detail) when detail.startsWith('wrong_account ') => l10n.uploadErrorWrongAccount(
    detail.substring('wrong_account '.length),
    expected ?? '',
  ),
  CloudSignInNeeded(detail: 'not_connected') => l10n.uploadNeedsAccount,
  CloudSignInNeeded(:final detail) => l10n.uploadErrorSignIn(detail),
  _ => l10n.saveError('$e'),
};

class _AccountCard extends StatelessWidget {
  const _AccountCard({
    required this.email,
    required this.busy,
    required this.locked,
    required this.onConnect,
    required this.onDisconnect,
  });

  final String? email;
  final bool busy;
  final bool locked;
  final VoidCallback onConnect;
  final VoidCallback onDisconnect;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final connected = email != null;
    return InfoBox(
      color: connected ? AppColors.goodSoft : AppColors.surface,
      border: connected ? AppColors.good : AppColors.lineStrong,
      children: [
        Row(
          children: [
            Icon(
              connected ? Icons.cloud_done_rounded : Icons.cloud_off_rounded,
              color: connected ? AppColors.good : AppColors.inkSoft,
              size: 32,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.uploadAccount, style: theme.textTheme.bodySmall),
                  Text(
                    email ?? l10n.uploadNotConnected,
                    style: theme.textTheme.titleMedium?.copyWith(color: connected ? AppColors.good : AppColors.ink),
                  ),
                ],
              ),
            ),
            if (busy) const SizedBox.square(dimension: 26, child: CircularProgressIndicator(strokeWidth: 3)),
          ],
        ),
        const SizedBox(height: 10),
        if (connected)
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              key: const ValueKey('upload_disconnect'),
              onPressed: busy || locked ? null : onDisconnect,
              icon: const Icon(Icons.link_off_rounded),
              label: Text(l10n.uploadDisconnect),
            ),
          )
        else ...[
          Text(l10n.uploadConnectHint, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: FilledButton.tonalIcon(
              key: const ValueKey('upload_connect'),
              onPressed: busy ? null : onConnect,
              icon: const Icon(Icons.login_rounded),
              label: Text(l10n.uploadConnect),
            ),
          ),
        ],
      ],
    );
  }
}

class _PendingCard extends StatelessWidget {
  const _PendingCard({required this.pending, required this.test});

  final UploadPending pending;
  final bool test;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final done = pending.files == 0;
    return InfoBox(
      color: test ? AppColors.badSoft : (done ? AppColors.goodSoft : AppColors.primaryWash),
      border: test ? AppColors.testBanner : (done ? AppColors.good : AppColors.line),
      children: [
        Text(l10n.uploadWaitingTitle, style: theme.textTheme.bodySmall),
        if (done)
          Row(
            children: [
              const Icon(Icons.check_circle_rounded, color: AppColors.good),
              const SizedBox(width: 8),
              Expanded(
                child: Text(l10n.uploadAllDone, style: theme.textTheme.titleMedium?.copyWith(color: AppColors.good)),
              ),
            ],
          )
        else ...[
          Text(l10n.uploadWaiting('${pending.files}', formatBytes(pending.bytes)), style: theme.textTheme.titleLarge),
          Text(l10n.uploadWaitingPeople(pending.participantsChanged), style: theme.textTheme.bodyMedium),
        ],
        const SizedBox(height: 6),
        Text(
          pending.lastUpload == null ? l10n.uploadNever : l10n.uploadLast(formatTime(pending.lastUpload!)),
          style: theme.textTheme.bodySmall,
        ),
        Text(l10n.uploadFolder(pending.root), style: theme.textTheme.bodySmall),
      ],
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.progress});

  final UploadProgress? progress;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final p = progress;
    return InfoBox(
      key: const ValueKey('upload_progress'),
      children: [
        Text(p == null ? l10n.uploadChecking : l10n.uploadWorking, style: theme.textTheme.titleSmall),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            minHeight: 8,
            value: p == null || p.bytesTotal == 0 ? null : p.bytesDone / p.bytesTotal,
          ),
        ),
        if (p != null) ...[
          const SizedBox(height: 8),
          Text(
            l10n.uploadProgress(
              '${p.filesDone}',
              '${p.filesTotal}',
              formatBytes(p.bytesDone),
              formatBytes(p.bytesTotal),
            ),
            style: theme.textTheme.bodyMedium,
          ),
          if (p.current case final current?)
            Text(current, style: theme.textTheme.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
        ],
        const SizedBox(height: 4),
        Consumer(
          builder: (context, ref, _) => Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => ref.read(uploadControllerProvider.notifier).stop(),
              icon: const Icon(Icons.stop_circle_outlined),
              label: Text(l10n.uploadStop),
            ),
          ),
        ),
      ],
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.result});

  final UploadResult result;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final r = result;
    final sent = '${r.sent + r.replaced}';
    final stopped = switch (r.stoppedBecause) {
      UploadStops.offline => l10n.uploadStoppedOffline(sent),
      UploadStops.full => l10n.uploadStoppedFull(sent),
      UploadStops.signIn => l10n.uploadStoppedSignIn,
      UploadStops.cancelled => l10n.uploadStoppedCancelled(sent),
      _ => null,
    };
    final ok = r.complete && r.problems.isEmpty;
    final colour = ok ? AppColors.good : (stopped != null ? AppColors.warning : AppColors.bad);
    return InfoBox(
      key: const ValueKey('upload_result'),
      color: ok ? AppColors.goodSoft : AppColors.warningSoft,
      border: colour,
      children: [
        Row(
          children: [
            if (stopped == null)
              const DrawTick(size: 44)
            else
              const Icon(Icons.wifi_off_rounded, color: AppColors.warning, size: 36),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                stopped ?? l10n.uploadDone,
                style: theme.textTheme.titleMedium?.copyWith(color: colour, fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(l10n.uploadDoneLine('${r.sent}', '${r.replaced}', '${r.alreadyThere}'), style: theme.textTheme.bodyMedium),
        if (r.moved > 0) Text(l10n.uploadMoved(r.moved), style: theme.textTheme.bodyMedium),
        if (r.sent + r.replaced > 0) Text(l10n.uploadVerified, style: theme.textTheme.bodySmall),
        if (r.failed.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            '⚠ ${l10n.uploadFailed('${r.failed.length}')}',
            style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.bad, fontWeight: FontWeight.w700),
          ),
          for (final f in r.failed)
            Text('${f.path} (${f.detail})', style: theme.textTheme.bodySmall?.copyWith(color: AppColors.bad)),
        ],
        if (r.problems.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            '⚠ ${l10n.uploadNotSent}',
            style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.bad, fontWeight: FontWeight.w700),
          ),
          for (final pr in r.problems)
            Text(
              pr.kind == ExportProblemKinds.missingFile
                  ? l10n.exportProblemMissing(pr.file)
                  : l10n.exportProblemChecksum(pr.file),
              style: theme.textTheme.bodySmall?.copyWith(color: AppColors.bad),
            ),
        ],
      ],
    );
  }
}
