// Copies the prototype recordings from the USB-connected phone to
// recordings_from_phone/ on this PC, byte for byte, then checks each WAV.
// Usage: dart run tool/pull_recordings.dart
// Debug builds only (uses `adb run-as`). Existing local files are never overwritten.
import 'dart:io';

const _package = 'icmr.ai4tb.app';
const _remoteDir = 'app_flutter/recordings';
const _localDir = 'recordings_from_phone';

Future<void> main() async {
  final adb = _findAdb();
  final list = await Process.run(adb, ['shell', 'run-as', _package, 'ls', _remoteDir]);
  if (list.exitCode != 0) {
    stderr.writeln('Could not list recordings on the phone:\n${list.stderr}${list.stdout}');
    exit(1);
  }
  final names = (list.stdout as String)
      .split(RegExp(r'\s+'))
      .where((n) => n.endsWith('.wav') || n.endsWith('.json'))
      .toList();
  if (names.isEmpty) {
    stdout.writeln('No recordings found on the phone.');
    return;
  }

  await Directory(_localDir).create();
  final pulledWavs = <String>[];
  for (final name in names) {
    final target = File('$_localDir/$name');
    if (target.existsSync()) {
      stdout.writeln('skip (already here)  $name');
      continue;
    }
    final result = await Process.run(
      adb,
      ['exec-out', 'run-as', _package, 'cat', '$_remoteDir/$name'],
      stdoutEncoding: null,
    );
    if (result.exitCode != 0) {
      stderr.writeln('FAILED  $name: ${result.stderr}');
      continue;
    }
    await target.writeAsBytes(result.stdout as List<int>, flush: true);
    stdout.writeln('copied  $name');
    if (name.endsWith('.wav')) pulledWavs.add(target.path);
  }

  if (pulledWavs.isNotEmpty) {
    stdout.writeln();
    final check = await Process.start(
      Platform.resolvedExecutable,
      ['run', 'tool/check_wav.dart', ...pulledWavs],
      mode: ProcessStartMode.inheritStdio,
    );
    exit(await check.exitCode);
  }
}

String _findAdb() {
  final exe = Platform.isWindows ? 'adb.exe' : 'adb';
  final roots = [
    Platform.environment['ANDROID_HOME'],
    Platform.environment['ANDROID_SDK_ROOT'],
    if (Platform.isWindows) '${Platform.environment['LOCALAPPDATA']}\\Android\\Sdk',
  ];
  for (final root in roots.whereType<String>()) {
    final candidate = File('$root${Platform.pathSeparator}platform-tools${Platform.pathSeparator}$exe');
    if (candidate.existsSync()) return candidate.path;
  }
  return exe;
}
