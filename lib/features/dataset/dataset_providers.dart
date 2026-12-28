import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/db/db_providers.dart';
import '../../core/export/dataset_exporter.dart';
import '../export/export_providers.dart';
import 'dataset_summary.dart';

/// The manifest an export would contain now, for test (true) or study data.
final datasetTableProvider = FutureProvider.autoDispose.family<DatasetTable, bool>(
  (ref, test) async => (await ref.watch(datasetExporterProvider.future)).table(test: test),
);

final storageUseProvider = FutureProvider.autoDispose.family<StorageUse, bool>(
  (ref, test) => StorageUse.of(ref.watch(appDatabaseProvider), test: test),
);
