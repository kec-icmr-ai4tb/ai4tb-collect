import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/cloud/cloud_settings.dart';
import '../../core/cloud/cloud_store.dart';
import '../../core/cloud/dataset_uploader.dart';
import '../../core/cloud/drive_store.dart';
import '../../core/cloud/google_account.dart';
import '../../core/context/app_context.dart';
import '../../core/db/db_providers.dart';
import '../export/export_providers.dart';

/// Replaced by a fake in tests.
final cloudAccountProvider = Provider<CloudAccount>((ref) => GoogleCloudAccount());

final cloudSettingsProvider = Provider<CloudSettings>(
  (ref) => CloudSettings(ref.watch(appDatabaseProvider), ref.watch(cloudAccountProvider)),
);

/// A new connection to the cloud for each upload (Google Drive; replaced by a fake in tests).
final cloudStoreFactoryProvider = Provider<CloudStore Function()>((ref) {
  final settings = ref.watch(cloudSettingsProvider);
  return () => DriveStore(token: settings.token);
});

final connectedAccountProvider = FutureProvider.autoDispose<String?>(
  (ref) => ref.watch(cloudSettingsProvider).account(),
);

final uploadXrayProvider = FutureProvider.autoDispose<bool>((ref) => ref.watch(cloudSettingsProvider).includeXray());

Future<DatasetUploader> _uploader(Ref ref) async => DatasetUploader(
  db: ref.read(appDatabaseProvider),
  exporter: await ref.read(datasetExporterProvider.future),
  store: ref.read(cloudStoreFactoryProvider)(),
);

/// What is waiting to be uploaded, for study (false) or test (true) data. Works offline.
final uploadPendingProvider = FutureProvider.autoDispose.family<UploadPending, bool>((ref, test) async {
  final includeXray = await ref.watch(uploadXrayProvider.future);
  final context = await ref.watch(appContextProvider.future);
  return (await _uploader(ref)).pending(test: test, includeXray: includeXray, context: context);
});

class UploadState {
  const UploadState({this.running = false, this.test, this.progress, this.result, this.error});

  final bool running;
  final bool? test;
  final UploadProgress? progress;
  final UploadResult? result;
  final Object? error;
}

/// Runs one upload at a time. It keeps going when the admin leaves the screen.
class UploadController extends Notifier<UploadState> {
  var _stop = false;

  @override
  UploadState build() => const UploadState();

  Future<void> start({required bool test}) async {
    if (state.running) return;
    _stop = false;
    state = UploadState(running: true, test: test);
    try {
      final context = await ref.read(appContextProvider.future);
      final includeXray = await ref.read(cloudSettingsProvider).includeXray();
      final result = await (await _uploader(ref)).upload(
        test: test,
        includeXray: includeXray,
        context: context,
        onProgress: (p) => state = UploadState(running: true, test: test, progress: p),
        cancelled: () => _stop,
      );
      state = UploadState(test: test, result: result);
    } catch (e) {
      state = UploadState(test: test, error: e);
    } finally {
      ref.invalidate(uploadPendingProvider);
    }
  }

  /// Stops after the file being sent now.
  void stop() => _stop = true;

  void clear() {
    if (!state.running) state = const UploadState();
  }
}

final uploadControllerProvider = NotifierProvider<UploadController, UploadState>(UploadController.new);
