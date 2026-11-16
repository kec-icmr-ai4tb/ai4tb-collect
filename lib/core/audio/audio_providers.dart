import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:permission_handler/permission_handler.dart';

import 'native_recorder.dart';

final nativeRecorderProvider = Provider<NativeRecorder>((ref) => NativeRecorder());

enum MicPermission { unknown, granted, denied, permanentlyDenied }

/// Microphone permission, behind a class so tests can replace it.
class MicAccess {
  const MicAccess();

  Future<MicPermission> status() async => _map(await Permission.microphone.status);

  Future<MicPermission> request() async => _map(await Permission.microphone.request());

  Future<void> openSettings() => openAppSettings();

  static MicPermission _map(PermissionStatus status) {
    if (status.isGranted) return MicPermission.granted;
    if (status.isPermanentlyDenied) return MicPermission.permanentlyDenied;
    return MicPermission.denied;
  }
}

final micAccessProvider = Provider<MicAccess>((ref) => const MicAccess());

final playbackProvider = NotifierProvider<PlaybackController, String?>(PlaybackController.new);

/// Holds the path of the file currently playing, or null.
class PlaybackController extends Notifier<String?> {
  AudioPlayer? _player;

  @override
  String? build() {
    ref.onDispose(() => _player?.dispose());
    return null;
  }

  AudioPlayer _ensurePlayer() {
    final existing = _player;
    if (existing != null) return existing;
    final player = AudioPlayer();
    _player = player;
    player.playerStateStream.listen((s) {
      if (s.processingState == ProcessingState.completed) {
        unawaited(player.stop());
        state = null;
      }
    });
    return player;
  }

  Future<void> toggle(String path) async {
    final player = _ensurePlayer();
    await player.stop();
    if (state == path) {
      state = null;
      return;
    }
    state = path;
    await player.setFilePath(path);
    unawaited(player.play());
  }

  Future<void> stop() async {
    await _player?.stop();
    state = null;
  }
}
