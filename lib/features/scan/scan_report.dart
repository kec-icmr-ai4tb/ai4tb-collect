import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/auth/auto_lock.dart';
import '../../core/forms/form_providers.dart';
import '../../core/i18n/app_localizations.dart';
import '../../core/scan/patient_id_check.dart';
import '../../core/scan/report_parser.dart';
import '../../core/scan/report_terms.dart';
import '../../core/theme/app_theme.dart';
import 'paddle_report_reader.dart';
import 'report_camera_screen.dart';
import 'report_check_screen.dart';
import 'report_crop_screen.dart';
import 'report_photo.dart';

/// Where the photo of a report comes from. Returns its path, or null when cancelled. Tests replace these.
class ReportSources {
  const ReportSources({required this.camera, required this.file});

  final Future<String?> Function(BuildContext context) camera;
  final Future<String?> Function() file;
}

final reportSourcesProvider = Provider<ReportSources>(
  (ref) => ReportSources(camera: ReportCameraScreen.show, file: () async => (await FilePicker.pickFile())?.path),
);

enum ReportSource { camera, file }

/// A scan the user compared with the paper.
class ScannedReport {
  const ScannedReport({required this.reading, required this.answers, required this.terms, required this.readerId});

  final ReportReading reading;

  /// The answers as confirmed: question → answer. What stayed empty is left out.
  final Map<String, String> answers;
  final ReportTerms terms;
  final String readerId;

  /// Every question the scan is about, with what was read for it.
  Map<String, FieldReading> get readings => {
    for (final MapEntry(:key, :value) in reading.fields.entries) terms.fields[key]!.question: value,
  };
}

/// Photographs (or picks) a report, reads it and shows "Does this match?". Returns null when the user
/// cancels. Nothing is saved, and the photo is deleted afterwards.
///
/// The calling screen must watch [reportTextReaderProvider], so the reader stays open meanwhile.
Future<ScannedReport?> scanReport(
  BuildContext context,
  WidgetRef ref, {
  required String testCode,
  required ReportSource source,
  required ValueChanged<bool> onReading,
  String? hospitalId,
  bool showReadText = false,
}) async {
  final sources = ref.read(reportSourcesProvider);
  final reader = ref.read(reportTextReaderProvider);
  final photos = await ref.read(reportPhotosProvider.future);
  try {
    if (!context.mounted) return null;
    await photos.clear();
    if (!context.mounted) return null;
    final path = await switch (source) {
      ReportSource.camera => sources.camera(context),
      ReportSource.file => withoutAutoLock(ref, 'scan_picker', sources.file),
    };
    if (path == null) return null;
    final photo = await decodePhoto(await photos.take(path));
    if (!context.mounted) {
      photo.dispose();
      return null;
    }
    final corners = await ReportCropScreen.show(context, photo);
    if (corners == null || !context.mounted) {
      photo.dispose();
      return null;
    }

    onReading(true);
    final page = await flattenPage(photo, corners);
    photo.dispose();
    final file = await photos.save(page);
    page.dispose();
    final pieces = await reader.read(file.path);
    if (!context.mounted) return null;
    final parser = await ref.read(reportParserProvider.future);
    if (!context.mounted) return null;
    final form = await ref.read(labFormProvider.future);
    if (!context.mounted) return null;
    final reading = parser.parse(
      pieces,
      testCode: testCode,
      today: DateTime.now(),
      minDate: form.questions[parser.terms.fields[ReportField.date]!.question]?.minDate,
    );
    onReading(false);
    final answers = await ReportCheckScreen.show(
      context,
      ReportCheckScreen(
        photo: file,
        reading: reading,
        testCode: testCode,
        form: form,
        terms: parser.terms,
        hospitalId: hospitalId,
        idMatch: hospitalId == null ? null : checkPatientId(pieces, hospitalId, parser.terms),
        readText: showReadText ? pieces : null,
      ),
    );
    if (answers == null) return null;
    return ScannedReport(reading: reading, answers: answers, terms: parser.terms, readerId: reader.id);
  } finally {
    // A photo that cannot be deleted now is deleted before the next scan and when the app starts;
    // the answers the user just checked must not be lost over it.
    await photos.clear().onError<FileSystemException>((_, _) {});
    if (context.mounted) onReading(false);
  }
}

/// "Take photo" and "Choose file", or "Reading the report…" while busy.
class ReportScanButtons extends StatelessWidget {
  const ReportScanButtons({super.key, required this.reading, required this.onScan});

  final bool reading;

  /// Null: not ready to scan yet.
  final ValueChanged<ReportSource>? onScan;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (reading) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const CircularProgressIndicator(),
            const SizedBox(width: 16),
            Expanded(child: Text(l10n.scanReading, style: Theme.of(context).textTheme.titleMedium)),
          ],
        ),
      );
    }
    final onScan = this.onScan;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton.icon(
          key: const ValueKey('scan_camera'),
          onPressed: onScan == null ? null : () => onScan(ReportSource.camera),
          icon: const Icon(Icons.photo_camera_rounded),
          label: Text(l10n.scanTakePhoto),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          key: const ValueKey('scan_file'),
          onPressed: onScan == null ? null : () => onScan(ReportSource.file),
          icon: const Icon(Icons.folder_open_rounded),
          label: Text(l10n.xrayChooseFile),
        ),
      ],
    );
  }
}

/// The scan offered at the top of a lab entry.
class ReportScanBox extends StatelessWidget {
  const ReportScanBox({super.key, required this.reading, required this.onScan});

  final bool reading;
  final ValueChanged<ReportSource>? onScan;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(AppRadii.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.document_scanner_rounded, color: AppColors.primary),
              const SizedBox(width: 8),
              Expanded(child: Text(l10n.labScanReport, style: theme.textTheme.titleMedium)),
            ],
          ),
          const SizedBox(height: 4),
          Text(l10n.labScanHint, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 12),
          ReportScanButtons(reading: reading, onScan: onScan),
        ],
      ),
    );
  }
}
