import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:share_plus/share_plus.dart';

import '../../core/context/app_context.dart';
import '../../core/db/app_database.dart';
import '../../core/export/dataset_exporter.dart';
import '../../core/i18n/app_localizations.dart';
import '../../core/ui/empty_state.dart';
import '../../core/ui/illustrations.dart';
import '../../core/ui/motion.dart';
import '../../core/storage/download_saver.dart';
import '../../core/storage/media_dirs.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui/app_scaffold.dart';
import '../../core/ui/message_banner.dart';
import '../records/record_parts.dart';
import '../visit/widgets/visit_parts.dart';
import 'export_providers.dart';

final _canSaveProvider = FutureProvider.autoDispose<bool>((ref) => ref.watch(downloadSaverProvider).available());

/// "Export dataset": makes one ZIP of the finished visits for the research team.
class ExportScreen extends ConsumerStatefulWidget {
  const ExportScreen({super.key});

  @override
  ConsumerState<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends ConsumerState<ExportScreen> {
  bool? _test;
  bool _includeXray = true;
  bool _working = false;
  ExportResult? _result;
  String? _error;

  Future<void> _export(bool test) async {
    setState(() {
      _working = true;
      _error = null;
      _result = null;
    });
    try {
      final exporter = await ref.read(datasetExporterProvider.future);
      final appContext = await ref.read(appContextProvider.future);
      final result = await exporter.export(test: test, includeXray: _includeXray, context: appContext);
      ref.invalidate(exportPreviewProvider);
      if (mounted) setState(() => _result = result);
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final studyPreview = ref.watch(exportPreviewProvider(false)).value;
    final testPreview = ref.watch(exportPreviewProvider(true)).value;
    final exports = ref.watch(exportsProvider).value;
    final dirs = ref.watch(mediaDirsProvider).value;

    if (studyPreview == null || testPreview == null || dirs == null) {
      return AppScaffold(title: Text(l10n.exportTitle), body: const Center(child: CircularProgressIndicator()));
    }
    final test = _test ?? (studyPreview.participants == 0 && testPreview.participants > 0);
    final preview = test ? testPreview : studyPreview;

    return AppScaffold(
      title: Text(l10n.exportTitle),
      body: ListView(
        padding: const EdgeInsets.all(AppSizes.gutter),
        children: [
          Text(l10n.exportIntro, style: theme.textTheme.bodyMedium),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              key: const ValueKey('export_to_upload'),
              onPressed: () => context.push('/upload'),
              icon: const Icon(Icons.cloud_upload_rounded),
              label: Text(l10n.homeUpload),
            ),
          ),
          if (studyPreview.participants == 0 && testPreview.participants == 0) ...[
            const SizedBox(height: 8),
            EmptyState(picture: Illustrations.nothingToExport, message: l10n.exportNothing),
          ],
          const SizedBox(height: 16),
          Text(l10n.exportWhich, style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ChoiceChip(
                label: Text(l10n.exportStudyData('${studyPreview.participants}'), style: const TextStyle(fontSize: 17)),
                selected: !test,
                onSelected: _working ? null : (_) => setState(() => _test = false),
                materialTapTargetSize: MaterialTapTargetSize.padded,
              ),
              ChoiceChip(
                label: Text(l10n.exportTestData('${testPreview.participants}'), style: const TextStyle(fontSize: 17)),
                selected: test,
                onSelected: _working ? null : (_) => setState(() => _test = true),
                materialTapTargetSize: MaterialTapTargetSize.padded,
              ),
            ],
          ),
          const SizedBox(height: 12),
          InfoBox(
            color: test ? const Color(0xFFFDECEA) : const Color(0xFFF1F4F8),
            border: test ? AppColors.testBanner : Colors.black26,
            children: [
              if (preview.participants == 0)
                Text(
                  !test && testPreview.participants > 0 ? l10n.exportNoStudyData : l10n.exportNothing,
                  style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                )
              else
                Text(
                  l10n.exportWillInclude(preview.participants),
                  style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
              if (preview.excluded > 0) Text(l10n.exportExcludedNote('${preview.excluded}'), style: theme.textTheme.bodyMedium),
              if (preview.unfinished > 0)
                Text(l10n.exportUnfinishedNote('${preview.unfinished}'), style: theme.textTheme.bodyMedium),
              if (test) Text(l10n.exportTestNote, style: theme.textTheme.bodyMedium),
            ],
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _includeXray,
            onChanged: _working ? null : (v) => setState(() => _includeXray = v),
            title: Text(l10n.exportIncludeXray, style: theme.textTheme.titleMedium),
            subtitle: Text('⚠ ${l10n.exportXrayWarning}', style: theme.textTheme.bodySmall?.copyWith(color: AppColors.warning)),
          ),
          const SizedBox(height: 12),
          if (_error case final error?)
            MessageBanner(
              icon: Icons.error_outline,
              text: l10n.saveError(error),
              actionLabel: l10n.dismiss,
              onTap: () => setState(() => _error = null),
            ),
          SizedBox(
            height: 64,
            child: FilledButton.icon(
              onPressed: _working || preview.participants == 0 ? null : () => _export(test),
              icon: const Icon(Icons.archive_outlined, size: 28),
              label: Text(l10n.exportCreate),
            ),
          ),
          if (_working) ...[
            const SizedBox(height: 16),
            InfoBox(
              children: [
                Row(
                  children: [
                    const SizedBox.square(dimension: 28, child: CircularProgressIndicator(strokeWidth: 3)),
                    const SizedBox(width: 12),
                    Expanded(child: Text(l10n.exportWorking, style: theme.textTheme.titleSmall)),
                  ],
                ),
                const SizedBox(height: 8),
                for (final (icon, step) in [
                  (Icons.fact_check_rounded, l10n.exportStepCheck),
                  (Icons.inventory_2_rounded, l10n.exportStepPack),
                  (Icons.verified_user_rounded, l10n.exportStepVerify),
                ])
                  TipLine(icon: icon, text: step),
              ],
            ),
          ],
          if (_result case final result?) ...[
            const SizedBox(height: 16),
            _ResultCard(result: result),
          ],
          const SizedBox(height: 32),
          Text(l10n.exportHistoryTitle, style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          if (exports == null)
            const Center(child: CircularProgressIndicator())
          else if (exports.isEmpty)
            Text(l10n.exportHistoryEmpty, style: theme.textTheme.bodyMedium)
          else
            for (final e in exports) _ExportTile(key: ValueKey(e.id), row: e, file: File(p.join(dirs.exports.path, e.fileName))),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.result});

  final ExportResult result;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final r = result;
    final ok = r.problems.isEmpty;
    return InfoBox(
      color: ok ? const Color(0xFFE8F5E9) : const Color(0xFFFFF4E0),
      border: ok ? AppColors.good : AppColors.warning,
      children: [
        Row(
          children: [
            const DrawTick(size: 44),
            const SizedBox(width: 10),
            Expanded(
              child: Text(l10n.exportDone, style: theme.textTheme.titleMedium?.copyWith(color: AppColors.good, fontWeight: FontWeight.w800)),
            ),
            if (ok) const Icon(Icons.verified_user_rounded, color: AppColors.good, size: 30),
          ],
        ),
        Text(p.basename(r.file.path), style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
        Text(
          l10n.exportSummaryLine('${r.participants}', '${r.fileCount}', formatBytes(r.sizeBytes)),
          style: theme.textTheme.bodyMedium,
        ),
        if (r.audioWithheld > 0) Text(l10n.exportAudioWithheld('${r.audioWithheld}'), style: theme.textTheme.bodyMedium),
        if (!ok) ...[
          const SizedBox(height: 8),
          Text(
            '⚠ ${l10n.exportProblems('${r.problems.length}')}',
            style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.bad, fontWeight: FontWeight.w700),
          ),
          for (final pr in r.problems)
            Text(
              pr.kind == ExportProblemKinds.missingFile ? l10n.exportProblemMissing(pr.file) : l10n.exportProblemChecksum(pr.file),
              style: theme.textTheme.bodySmall?.copyWith(color: AppColors.bad),
            ),
        ],
        const SizedBox(height: 8),
        _FileActions(file: r.file),
      ],
    );
  }
}

class _ExportTile extends StatelessWidget {
  const _ExportTile({super.key, required this.row, required this.file});

  final ExportRow row;
  final File file;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final exists = file.existsSync();
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(side: const BorderSide(color: Colors.black26), borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 6,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(formatTime(row.createdAt), style: theme.textTheme.titleMedium),
                if (row.isTest) RecordBadge.test(l10n),
              ],
            ),
            Text(row.fileName, style: theme.textTheme.bodySmall),
            Text(
              l10n.exportHistoryLine('${row.participantCount}', formatBytes(row.sizeBytes), row.createdBy),
              style: theme.textTheme.bodySmall,
            ),
            if (row.problems != null)
              Text('⚠ ${l10n.exportHadProblems}', style: theme.textTheme.bodySmall?.copyWith(color: AppColors.bad)),
            if (exists) _FileActions(file: file, compact: true) else Text(l10n.exportFileGone, style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

/// "Save to Downloads" (for copying by USB) and "Share" for one export file.
class _FileActions extends ConsumerStatefulWidget {
  const _FileActions({required this.file, this.compact = false});

  final File file;
  final bool compact;

  @override
  ConsumerState<_FileActions> createState() => _FileActionsState();
}

class _FileActionsState extends ConsumerState<_FileActions> {
  bool _saving = false;
  String? _savedTo;
  String? _error;

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final where = await ref.read(downloadSaverProvider).save(widget.file);
      if (mounted) setState(() => _savedTo = where);
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final canSave = ref.watch(_canSaveProvider).value ?? false;
    final share = OutlinedButton.icon(
      onPressed: () => SharePlus.instance.share(ShareParams(files: [XFile(widget.file.path, mimeType: 'application/zip')])),
      icon: const Icon(Icons.share),
      label: Text(l10n.share),
    );
    final save = FilledButton.tonalIcon(
      onPressed: _saving ? null : _save,
      icon: const Icon(Icons.download),
      label: FittedBox(fit: BoxFit.scaleDown, child: Text(l10n.exportSaveDownloads)),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (canSave) ...[save, const SizedBox(height: 8)],
        share,
        if (_savedTo case final where?)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              '✓ ${l10n.exportSavedTo(where)}',
              style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.good, fontWeight: FontWeight.w700),
            ),
          ),
        if (_error case final error?)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(l10n.saveError(error), style: theme.textTheme.bodySmall?.copyWith(color: AppColors.bad)),
          ),
        if (!widget.compact)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(canSave ? l10n.exportUsbHint : l10n.exportShareHint, style: theme.textTheme.bodySmall),
          ),
      ],
    );
  }
}
