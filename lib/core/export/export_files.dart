/// File names inside an export folder (shared by the app and the PC check tool).
abstract final class ExportFiles {
  static const manifest = 'manifest.csv';
  static const labResults = 'lab_results.csv';
  static const dictionary = 'data_dictionary.csv';
  static const checksums = 'checksums.sha256';
  static const info = 'export_info.json';
  static const readme = 'README.txt';

  /// Takes the place of the category folder when a participant has no study group.
  static const noCategory = 'group_not_set';

  static const visitJson = 'visit.json';
  static const labsJson = 'labs.json';
}
