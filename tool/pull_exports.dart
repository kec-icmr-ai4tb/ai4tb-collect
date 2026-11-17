// Copies the export ZIP files from the USB-connected phone to exports_from_phone/ on this PC,
// byte for byte, then checks each one with verify_export.dart.
// Usage: dart run tool/pull_exports.dart
// Debug builds only (uses `adb run-as`). Existing local files are never overwritten.
// (Alternatively, tap "Save to Downloads" in the app and copy Download/AI4TB by USB.)
import 'dart:io';

const _package = 'icmr.ai4tb.app';
const _remoteDir = 'app_flutter/exports';
const _localDir = 'exports_from_phone';

Future<void> main() async {
  final adb = _findAdb();
  final list = await Process.run(adb, ['shell', 'run-as', _package, 'ls', _remoteDir]);
  if (list.exitCode != 0) {
    stderr.writeln('Could not list exports on the phone:\n${list.stderr}${list.stdout}');
    exit(1);
  }
  final names = (list.stdout as String).split(RegExp(r'\s+')).where((n) => n.endsWith('.zip')).toList();
  if (names.isEmpty) {
    stdout.writeln('No export files found on the phone.');
    return;
  }

  await Directory(_localDir).create();
  final pulled = <String>[];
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
    pulled.add(target.path);
  }

  var allPass = true;
  for (final path in pulled) {
    stdout.writeln();
    final check = await Process.start(
      Platform.resolvedExecutable,
      ['run', 'tool/verify_export.dart', path],
      mode: ProcessStartMode.inheritStdio,
    );
    allPass = await check.exitCode == 0 && allPass;
  }
  exit(allPass ? 0 : 1);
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
