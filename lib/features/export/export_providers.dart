import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/db/app_database.dart';
import '../../core/db/db_providers.dart';
import '../../core/export/dataset_exporter.dart';
import '../../core/forms/form_providers.dart';
import '../../core/storage/media_dirs.dart';

final datasetExporterProvider = FutureProvider<DatasetExporter>(
  (ref) async => DatasetExporter(
    db: ref.watch(appDatabaseProvider),
    dirs: await ref.watch(mediaDirsProvider.future),
    visitForm: await ref.watch(visitFormProvider.future),
    labForm: await ref.watch(labFormProvider.future),
  ),
);

final exportRepositoryProvider = Provider<ExportRepository>((ref) => ExportRepository(ref.watch(appDatabaseProvider)));

final exportsProvider = StreamProvider.autoDispose<List<ExportRow>>(
  (ref) => ref.watch(exportRepositoryProvider).watchExports(),
);

/// Participants with a finished visit not in any export yet, for test (true) or study data.
final notExportedProvider = StreamProvider.family<int, bool>(
  (ref, test) => ref.watch(exportRepositoryProvider).watchNotExported(test: test),
);

final exportPreviewProvider = FutureProvider.autoDispose.family<ExportPreview, bool>(
  (ref, test) async => (await ref.watch(datasetExporterProvider.future)).preview(test: test),
);

String formatBytes(int bytes) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(0)} KB';
  return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
}
