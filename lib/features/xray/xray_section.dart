import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import '../../core/auth/auto_lock.dart';
import '../../core/context/app_context.dart';
import '../../core/db/app_database.dart';
import '../../core/db/db_providers.dart';
import '../../core/db/test_data_cleaner.dart';
import '../../core/db/xray_repository.dart';
import '../../core/forms/form_definition.dart';
import '../../core/i18n/app_localizations.dart';
import '../../core/ui/illustrations.dart';
import '../../core/storage/media_dirs.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui/message_banner.dart';
import '../../core/xray/xray_format.dart';
import '../records/amend_session.dart';
import '../visit/visit_controller.dart';
import '../visit/widgets/question_tile.dart';
import '../visit/widgets/visit_parts.dart';
import 'xray_import.dart';
import 'xray_preview.dart';

/// What new files are stored as. Earlier entries may also hold `film_photo` or `screen_photo`.
const xrayDigitalFile = 'digital_file';

/// A picked file, before it is copied.
typedef PickedFile = ({String path, String name});

/// Opens the phone's file picker. Behind a class so tests can replace it.
class XrayPicker {
  const XrayPicker();

  Future<PickedFile?> chooseFile() async {
    final file = await FilePicker.pickFile();
    final path = file?.path;
    return file == null || path == null ? null : (path: path, name: file.name);
  }

  /// Deletes the picker's own temporary copies (their names may hold a patient's name). The file
  /// chosen on the phone and the copy kept by the app are not touched.
  Future<void> clearCopies() => FilePicker.clearTemporaryFiles();
}

final xrayPickerProvider = Provider<XrayPicker>((ref) => const XrayPicker());

/// The X-ray file part of the X-ray step: the attach button and the files attached so far.
class XraySection extends ConsumerStatefulWidget {
  const XraySection({super.key, required this.state});

  final VisitState state;

  @override
  ConsumerState<XraySection> createState() => _XraySectionState();
}

class _XraySectionState extends ConsumerState<XraySection> {
  bool _copying = false;
  String? _error;

  Question? get _sourceQuestion => widget.state.form.questionWithRole(QuestionRoles.xraySource);

  Future<void> _attach() async {
    setState(() => _error = null);
    final l10n = AppLocalizations.of(context);
    final picker = ref.read(xrayPickerProvider);
    try {
      final picked = await withoutAutoLock(ref, 'xray_picker', picker.chooseFile);
      if (picked == null || !mounted) return;
      setState(() => _copying = true);
      final importer = XrayImporter(ref.read(xrayRepositoryProvider), await ref.read(mediaDirsProvider.future));
      final appContext = await ref.read(appContextProvider.future);
      final visit = widget.state.visit;
      await importer.import(
        source: File(picked.path),
        visit: visit,
        sourceType: xrayDigitalFile,
        formVersion: widget.state.form.version,
        operatorId: appContext.operatorId,
        audit: auditStampFor(visit, appContext, ref.read(amendReasonProvider(visit.id))),
      );
    } on XrayRefused catch (e) {
      if (mounted) setState(() => _error = _refusedText(l10n, e.problem));
    } on PlatformException catch (e) {
      if (mounted) setState(() => _error = l10n.xrayCopyFailed(e.message ?? e.code));
    } catch (e) {
      if (mounted) setState(() => _error = l10n.xrayCopyFailed(e is XrayCopyException ? e.message : '$e'));
    } finally {
      if (mounted) setState(() => _copying = false);
      unawaited(picker.clearCopies().catchError((_) {}));
    }
  }

  static String _refusedText(AppLocalizations l10n, XrayProblem problem) => switch (problem) {
    XrayProblem.notAnXray => l10n.xrayRefusedType,
    XrayProblem.cdIndex => l10n.xrayRefusedIndex,
    XrayProblem.noPicture => l10n.xrayRefusedNoPicture,
    XrayProblem.empty => l10n.xrayRefusedEmpty,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final files = widget.state.xrays;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.xrayFiles, style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        if (_error case final error?)
          MessageBanner(
            icon: Icons.error_outline,
            text: error,
            actionLabel: l10n.dismiss,
            onTap: () => setState(() => _error = null),
          ),
        if (_copying) ...[
          const Center(child: CircularProgressIndicator()),
          const SizedBox(height: 8),
          Text(l10n.xrayCopying, textAlign: TextAlign.center, style: theme.textTheme.bodyMedium),
        ] else ...[
          IllustrationCard(child: IllustrationView(Illustrations.xrayFile, semanticLabel: l10n.picXrayFile)),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _attach,
            icon: const Icon(Icons.upload_file_rounded),
            label: Text(l10n.xrayChooseFile),
          ),
          const SizedBox(height: 8),
          Text(l10n.xrayFileHint, textAlign: TextAlign.center, style: theme.textTheme.bodyMedium),
        ],
        const SizedBox(height: 16),
        for (final f in files)
          _XrayCard(key: ValueKey(f.id), file: f, visit: widget.state.visit, sourceQuestion: _sourceQuestion),
      ],
    );
  }
}

class _XrayCard extends ConsumerWidget {
  const _XrayCard({super.key, required this.file, required this.visit, required this.sourceQuestion});

  final XrayFileRow file;
  final VisitRow visit;
  final Question? sourceQuestion;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final dirs = ref.watch(mediaDirsProvider).value;
    final path = dirs == null ? null : p.join(dirs.xray.path, file.fileName);
    final kept = file.status == XrayStatus.kept;
    final sourceChoice = sourceQuestion?.choices.where((c) => c.value == file.sourceType).firstOrNull;

    Future<void> setAside() async {
      final reason = await pickReason(
        context,
        title: l10n.xraySetAsideTitle,
        reasons: [for (final code in XrayRejectReasons.all) (code, _reasonText(l10n, code))],
      );
      if (reason == null) return;
      final audit = auditStampFor(visit, await ref.read(appContextProvider.future), ref.read(amendReasonProvider(visit.id)));
      await ref.read(xrayRepositoryProvider).reject(file.id, reason, audit: audit);
    }

    Future<void> delete() async {
      final ok = await confirmDanger(context, title: l10n.deleteXrayTitle, body: l10n.deleteRecordingBody, action: l10n.delete);
      if (!ok || !file.isTest || !isTestFileName(file.fileName)) return;
      await ref.read(xrayRepositoryProvider).deleteTestFile(file.id);
      if (path != null && await File(path).exists()) await File(path).delete();
    }

    return Opacity(
      opacity: kept ? 1 : 0.6,
      child: Card(
        margin: const EdgeInsets.only(bottom: 10),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              XrayThumbnail(fileName: file.fileName),
              const SizedBox(height: 8),
              Text(file.fileName, style: theme.textTheme.titleMedium),
              if (sourceChoice != null) Text(choiceLabel(l10n, sourceChoice, lang), style: theme.textTheme.bodySmall),
              Text(
                '${l10n.labelSize}: ${l10n.valueKb((file.sizeBytes / 1024).toStringAsFixed(1))} · '
                '${l10n.labelChecksum}: ${file.sha256.substring(0, 12)}…',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 4),
              if (kept)
                Row(
                  children: [
                    const Icon(Icons.verified_user_rounded, color: AppColors.good, size: 26),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        l10n.xrayCopiedOk,
                        style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.good, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                )
              else
                Text(
                  l10n.xraySetAsideLabel(_reasonText(l10n, file.statusReason)),
                  style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
              Text(l10n.xrayMayContainName, style: theme.textTheme.bodySmall?.copyWith(color: AppColors.warning)),
              const SizedBox(height: 6),
              Row(
                children: [
                  if (kept)
                    Expanded(
                      child: OutlinedButton.icon(onPressed: setAside, icon: const Icon(Icons.block), label: Text(l10n.xraySetAside)),
                    )
                  else
                    const Spacer(),
                  if (file.isTest)
                    IconButton(
                      tooltip: l10n.deleteTestItem,
                      onPressed: delete,
                      icon: const Icon(Icons.delete_outline, color: AppColors.bad, size: 30),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _reasonText(AppLocalizations l10n, String? code) => switch (code) {
    XrayRejectReasons.wrongFile => l10n.xrayReasonWrongFile,
    XrayRejectReasons.duplicate => l10n.xrayReasonDuplicate,
    XrayRejectReasons.unreadable => l10n.xrayReasonUnreadable,
    _ => l10n.xrayReasonOther,
  };
}
