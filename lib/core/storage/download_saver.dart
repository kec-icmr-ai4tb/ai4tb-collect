import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Puts a copy of a file in the phone's public Downloads/AI4TB folder (for copying by USB).
abstract interface class DownloadSaver {
  Future<bool> available();

  /// Returns where the copy is, e.g. `Download/AI4TB/export_HUB_2026-11-17_101500.zip`.
  Future<String> save(File file, {String mimeType = 'application/zip'});
}

class AndroidDownloadSaver implements DownloadSaver {
  const AndroidDownloadSaver();

  static const _channel = MethodChannel('ai4tb/files');

  @override
  Future<bool> available() async {
    if (!Platform.isAndroid) return false;
    return await _channel.invokeMethod<bool>('canSaveToDownloads') ?? false;
  }

  @override
  Future<String> save(File file, {String mimeType = 'application/zip'}) async =>
      (await _channel.invokeMethod<String>('saveToDownloads', {'path': file.path, 'mimeType': mimeType}))!;
}

final downloadSaverProvider = Provider<DownloadSaver>((ref) => const AndroidDownloadSaver());
