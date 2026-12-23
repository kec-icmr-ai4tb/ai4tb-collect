// Checks an export ZIP made by the app: folder layout, every SHA-256 checksum, every WAV
// header (44,100 Hz / 16-bit / mono PCM), columns against the data dictionary, no identifier
// columns, every coded answer one of the form's codes, participant counts, and that test data
// is not mixed with study data.
// Usage: dart run tool/verify_export.dart <export.zip>
import 'dart:io';

import 'package:ai4tb_collect/core/export/export_check.dart';
import 'package:ai4tb_collect/core/forms/form_definition.dart';
import 'package:archive/archive_io.dart';

void main(List<String> args) {
  if (args.length != 1) {
    stderr.writeln('Usage: dart run tool/verify_export.dart <export.zip>');
    exit(64);
  }
  final zip = File(args.single);
  if (!zip.existsSync()) {
    stderr.writeln('Not found: ${zip.path}');
    exit(66);
  }
  final visitForm = FormDefinition.parse(File('assets/forms/visit_form_v1.json').readAsStringSync());
  final labForm = FormDefinition.parse(File('assets/forms/lab_form_v1.json').readAsStringSync());
  final input = InputFileStream(zip.path);
  final ExportCheckReport report;
  try {
    report = checkExport(ZipDecoder().decodeStream(input), visitForm: visitForm, labForm: labForm);
  } finally {
    input.closeSync();
  }

  stdout.writeln(zip.path);
  for (final note in report.notes) {
    stdout.writeln('  $note');
  }
  if (report.ok) {
    stdout.writeln('PASS: the export is complete and every checksum matches.');
    exit(0);
  }
  for (final error in report.errors) {
    stdout.writeln('  FAIL  $error');
  }
  stdout.writeln('FAIL: ${report.errors.length} problem(s).');
  exit(1);
}
