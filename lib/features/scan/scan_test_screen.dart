import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/auth/auto_lock.dart';
import '../../core/forms/form_definition.dart';
import '../../core/forms/form_providers.dart';
import '../../core/i18n/app_localizations.dart';
import '../../core/scan/report_terms.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui/app_scaffold.dart';
import '../../core/ui/message_banner.dart';
import '../visit/widgets/question_tile.dart';
import 'paddle_report_reader.dart';
import 'report_camera_screen.dart';
import 'report_check_screen.dart';
import 'report_crop_screen.dart';
import 'report_photo.dart';
import 'scan_test_log.dart';

/// Hidden screen (Developer tools): scans a report and counts how often the app read it right.
/// Nothing is saved to a participant.
class ScanTestScreen extends ConsumerStatefulWidget {
  const ScanTestScreen({super.key});

  @override
  ConsumerState<ScanTestScreen> createState() => _ScanTestScreenState();
}

class _ScanTestScreenState extends ConsumerState<ScanTestScreen> {
  String? _test;
  bool? _handwritten;
  bool _reading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    unawaited(ref.read(reportPhotosProvider.future).then((photos) => photos.clear()));
  }

  Future<String?> _pickFile() async =>
      (await withoutAutoLock(ref, 'scan_picker', FilePicker.pickFile))?.path;

  Future<void> _scan(Future<String?> Function() source) async {
    final test = _test!;
    final handwritten = _handwritten!;
    setState(() => _error = null);
    final photos = await ref.read(reportPhotosProvider.future);
    try {
      final path = await source();
      if (path == null || !mounted) return;
      final photo = await decodePhoto(await photos.take(path));
      if (!mounted) return photo.dispose();
      final corners = await ReportCropScreen.show(context, photo);
      if (corners == null || !mounted) return photo.dispose();

      setState(() => _reading = true);
      final page = await flattenPage(photo, corners);
      photo.dispose();
      final file = await photos.save(page);
      page.dispose();
      final reader = ref.read(reportTextReaderProvider);
      final pieces = await reader.read(file.path);
      final parser = await ref.read(reportParserProvider.future);
      final form = await ref.read(labFormProvider.future);
      final reading = parser.parse(
        pieces,
        testCode: test,
        today: DateTime.now(),
        minDate: form.questions[parser.terms.fields[ReportField.date]!.question]?.minDate,
      );
      if (!mounted) return;
      setState(() => _reading = false);
      final confirmed = await ReportCheckScreen.show(
        context,
        ReportCheckScreen(
          photo: file,
          reading: reading,
          testCode: test,
          form: form,
          terms: parser.terms,
          readText: pieces,
        ),
      );
      if (confirmed == null) return;
      final log = await ref.read(scanTestLogProvider.future);
      await log.add(
        testCode: test,
        handwritten: handwritten,
        reader: reader.id,
        terms: parser.terms.version,
        outcomes: compareScan(reading, confirmed, parser.terms),
      );
      if (mounted) ref.invalidate(scanTestEntriesProvider);
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      await photos.clear();
      if (mounted) setState(() => _reading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(reportTextReaderProvider);
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final supported = ref.watch(reportScanSupportProvider).value;
    final form = ref.watch(labFormProvider).value;
    final tests = form?.questionWithRole(QuestionRoles.labTestType)?.activeChoices ?? const <Choice>[];
    final entries = ref.watch(scanTestEntriesProvider).value ?? const [];
    final ready = _test != null && _handwritten != null && !_reading;

    return AppScaffold(
      title: Text(l10n.devScanTest),
      body: ListView(
        padding: const EdgeInsets.all(AppSizes.gutter),
        children: [
          if (supported == false) MessageBanner(icon: Icons.phonelink_erase_rounded, text: l10n.scanUnsupported),
          if (_error case final error?)
            MessageBanner(
              icon: Icons.error_outline_rounded,
              text: l10n.scanFailed(error),
              actionLabel: l10n.dismiss,
              onTap: () => setState(() => _error = null),
            ),
          Text(l10n.scanTestHint, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 16),
          Text(l10n.scanTestWhich, style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          PictureChoices(
            choices: tests,
            isChosen: (c) => c.value == _test,
            onTap: (c) => setState(() => _test = c.value),
          ),
          const SizedBox(height: 16),
          Text(l10n.scanTestWriting, style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final (value, label) in [(false, l10n.scanPrinted), (true, l10n.scanHandwritten)])
                ChoiceChip(
                  key: ValueKey('scan_handwritten_$value'),
                  checkmarkColor: AppColors.primary,
                  label: Padding(padding: const EdgeInsets.symmetric(vertical: 10), child: Text(label)),
                  selected: _handwritten == value,
                  onSelected: (_) => setState(() => _handwritten = value),
                ),
            ],
          ),
          const SizedBox(height: 20),
          if (_reading)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(width: 16),
                  Expanded(child: Text(l10n.scanReading, style: theme.textTheme.titleMedium)),
                ],
              ),
            )
          else ...[
            FilledButton.icon(
              key: const ValueKey('scan_camera'),
              onPressed: ready && supported == true ? () => _scan(() => ReportCameraScreen.show(context)) : null,
              icon: const Icon(Icons.photo_camera_rounded),
              label: Text(l10n.scanTakePhoto),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              key: const ValueKey('scan_file'),
              onPressed: ready && supported == true ? () => _scan(_pickFile) : null,
              icon: const Icon(Icons.folder_open_rounded),
              label: Text(l10n.xrayChooseFile),
            ),
          ],
          const SizedBox(height: 28),
          for (final handwritten in [false, true])
            _Tally(
              title: handwritten ? l10n.scanHandwritten : l10n.scanPrinted,
              tally: tallyOf(entries.where((e) => e['handwritten'] == handwritten)),
            ),
          if (entries.isNotEmpty)
            TextButton.icon(
              onPressed: () async {
                await (await ref.read(scanTestLogProvider.future)).clear();
                ref.invalidate(scanTestEntriesProvider);
              },
              icon: const Icon(Icons.restart_alt_rounded),
              label: Text(l10n.scanTallyClear),
            ),
        ],
      ),
    );
  }
}

class _Tally extends StatelessWidget {
  const _Tally({required this.title, required this.tally});

  final String title;
  final ScanTally tally;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    String name(ReportField f) => switch (f) {
      ReportField.result || ReportField.culture => l10n.scanFieldResult,
      ReportField.rif => l10n.scanFieldRif,
      ReportField.grade => l10n.scanFieldGrade,
      ReportField.sample => l10n.scanFieldSample,
      ReportField.date => l10n.scanFieldDate,
    };
    final fields = <String, Map<ScanOutcome, int>>{};
    for (final f in ReportField.values) {
      final counts = tally.fields[f];
      if (counts == null) continue;
      final sum = fields[name(f)] ??= {for (final o in ScanOutcome.values) o: 0};
      for (final o in ScanOutcome.values) {
        sum[o] = sum[o]! + counts[o]!;
      }
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.scanTallyTitle(title, '${tally.scans}'), style: theme.textTheme.titleMedium),
          for (final MapEntry(key: field, value: n) in fields.entries)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                l10n.scanTallyLine(
                  field,
                  '${n[ScanOutcome.correct]}',
                  '${n[ScanOutcome.empty]}',
                  '${n[ScanOutcome.wrong]}',
                ),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: n[ScanOutcome.wrong]! > 0 ? AppColors.bad : AppColors.ink,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
