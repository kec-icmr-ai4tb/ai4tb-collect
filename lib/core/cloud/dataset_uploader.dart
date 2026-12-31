import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show InsertMode;
import 'package:uuid/uuid.dart';

import '../context/app_context.dart';
import '../db/app_database.dart';
import '../db/audit_repository.dart';
import '../db/settings_store.dart';
import '../export/dataset_exporter.dart';
import 'cloud_store.dart';

abstract final class UploadStops {
  static const offline = 'offline';
  static const full = 'full';
  static const signIn = 'sign_in';
  static const cancelled = 'cancelled';
}

class UploadProgress {
  const UploadProgress({
    required this.filesDone,
    required this.filesTotal,
    required this.bytesDone,
    required this.bytesTotal,
    this.current,
  });

  final int filesDone;
  final int filesTotal;
  final int bytesDone;
  final int bytesTotal;

  /// The file being sent now (path inside the dataset folder).
  final String? current;
}

class UploadFailure {
  const UploadFailure(this.path, this.detail);

  final String path;
  final String detail;

  Map<String, String> toJson() => {'file': path, 'detail': detail};
}

class UploadResult {
  const UploadResult({
    required this.root,
    required this.participants,
    required this.participantsChanged,
    required this.sent,
    required this.replaced,
    required this.moved,
    required this.alreadyThere,
    required this.failed,
    required this.problems,
    this.stoppedBecause,
  });

  /// The dataset folder on the cloud.
  final String root;
  final int participants;

  /// Participants with at least one new or changed file this time.
  final int participantsChanged;

  /// Files that were not on the cloud yet.
  final int sent;

  /// Files that changed on the phone (CSV and JSON) and replaced their cloud copy.
  final int replaced;

  /// Participants whose folder moved to another category, because their study group was corrected.
  final int moved;
  final int alreadyThere;
  final List<UploadFailure> failed;

  /// Recordings or X-rays not sent because they are missing or changed on the phone.
  final List<ExportProblem> problems;

  /// One of [UploadStops] when the upload stopped before the end.
  final String? stoppedBecause;

  bool get complete => stoppedBecause == null && failed.isEmpty;
}

/// What is waiting to be uploaded, worked out on the phone (no internet needed).
class UploadPending {
  const UploadPending({
    required this.root,
    required this.participantsChanged,
    required this.files,
    required this.bytes,
    required this.lastUpload,
  });

  final String root;
  final int participantsChanged;
  final int files;
  final int bytes;
  final DateTime? lastUpload;
}

/// Uploads the dataset to a [CloudStore], file by file: only what is new or changed is sent,
/// and every file is checked against the cloud's own checksum. Nothing on the phone or on
/// the cloud is ever deleted. The cloud folder has the same layout as an export ZIP.
class DatasetUploader {
  DatasetUploader({
    required this._db,
    required this._exporter,
    required this._store,
    DateTime Function()? clock,
    Future<void> Function(Duration)? wait,
  }) : _clock = clock ?? DateTime.now,
       _wait = wait ?? Future<void>.delayed;

  static const historyFolder = 'uploads';

  /// Stands in for the checksum of a file whose upload has started but is not confirmed.
  static const _started = '';
  static const _attempts = 3;
  static const _backoff = [Duration(seconds: 3), Duration(seconds: 15)];

  final AppDatabase _db;
  final DatasetExporter _exporter;
  final CloudStore _store;
  final DateTime Function() _clock;
  final Future<void> Function(Duration) _wait;

  /// Study and test data go into separate folders, e.g. `AI4TB/study/PH01_3f9a1c` and
  /// `AI4TB/TEST/TEST_PH01_3f9a1c` (the TEST_ name keeps a downloaded copy marked).
  ///
  /// The name is made once and kept, whatever hospital or device ID is set later. Its random end
  /// gives an app that is installed again its own folder: study IDs may then start from 0001 again,
  /// and must never replace the files of the participants uploaded before.
  Future<String> rootFor(AppContext context, {required bool test}) async {
    final name = await _db.transaction(() async {
      final settings = SettingsStore(_db);
      final kept = await settings.get(SettingKeys.cloudFolder);
      if (kept != null) return kept;
      final made = '${context.deviceId}_${const Uuid().v4().substring(0, 6)}';
      await settings.set(SettingKeys.cloudFolder, made);
      return made;
    });
    return test ? 'AI4TB/TEST/TEST_$name' : 'AI4TB/study/$name';
  }

  Future<UploadPending> pending({required bool test, required bool includeXray, required AppContext context}) async {
    final root = await rootFor(context, test: test);
    final set = await _exporter.files(test: test, includeXray: includeXray, name: root);
    final items = await _items(set);
    final known = {for (final r in await _known(root)) r.path: r};
    for (final MapEntry(key: from, value: to) in _moves(known.keys, items).entries) {
      if (!_holds(known, to)) _rename(known, from, to);
    }
    final waiting = items.where((i) => known[i.path]?.sha256 != i.sha256).toList();
    final last = known.values
        .where((r) => r.sha256 != _started)
        .map((r) => r.uploadedAt)
        .fold<DateTime?>(null, (a, b) => a == null || b.isAfter(a) ? b : a);
    return UploadPending(
      root: root,
      participantsChanged: waiting.map((i) => i.studyId).nonNulls.toSet().length,
      files: waiting.length,
      bytes: waiting.fold(0, (sum, i) => sum + i.content.length),
      lastUpload: last,
    );
  }

  Future<UploadResult> upload({
    required bool test,
    required bool includeXray,
    required AppContext context,
    void Function(UploadProgress)? onProgress,
    bool Function()? cancelled,
  }) async {
    final stamp = AuditStamp.of(context, null)..requireAdmin('upload the dataset');
    final now = _clock();
    final root = await rootFor(context, test: test);
    final set = await _exporter.files(test: test, includeXray: includeXray, name: root);
    if (set.participants == 0) throw const NothingToExport();
    final items = await _items(set);

    final remote = {...await _store.list(root)};
    final failed = <UploadFailure>[];
    final changed = <String>{};
    final notMoved = <String>{};
    var moved = 0;
    String? stopped;
    for (final MapEntry(key: from, value: to) in _moves(remote.keys, items).entries) {
      if (_holds(remote, to)) {
        failed.add(UploadFailure(from, 'the same participant is also in $to'));
        continue;
      }
      final studyId = to.split('/').last;
      try {
        await _store.moveFolder(root, from, to);
      } on CloudUnavailable {
        stopped = UploadStops.offline;
        break;
      } on CloudSignInNeeded {
        stopped = UploadStops.signIn;
        break;
      } on CloudRejected catch (e) {
        failed.add(UploadFailure(from, '${e.status} ${e.detail}'));
        notMoved.add(studyId);
        continue;
      }
      _rename(remote, from, to);
      changed.add(studyId);
      moved++;
    }

    final onCloud = <String, ({String sha256, int size, String id})>{
      for (final MapEntry(key: path, value: r) in remote.entries)
        if (r.sha256 != null) path: (sha256: r.sha256!, size: r.sizeBytes, id: r.id),
    };

    final todo = <_Item>[];
    var alreadyThere = 0;
    for (final item in items) {
      if (notMoved.contains(item.studyId)) continue;
      if (await _isThere(item, remote[item.path])) {
        alreadyThere++;
        onCloud[item.path] = (sha256: item.sha256, size: item.content.length, id: remote[item.path]!.id);
      } else {
        todo.add(item);
      }
    }

    final bytesTotal = todo.fold(0, (sum, i) => sum + i.content.length);
    final problems = <ExportProblem>[];
    var sent = 0;
    var replaced = 0;
    var bytesDone = 0;
    var done = 0;

    void progress(String? current) => onProgress?.call(
      UploadProgress(
        filesDone: done,
        filesTotal: todo.length,
        bytesDone: bytesDone,
        bytesTotal: bytesTotal,
        current: current,
      ),
    );

    /// Sends one file; false when the upload has to stop.
    Future<bool> send(_Item item, {required bool counted}) async {
      if (cancelled?.call() ?? false) {
        stopped = UploadStops.cancelled;
        return false;
      }
      progress(item.path);
      final Hashes local;
      if (item.source case final source?) {
        final hashes = await hashFile(source);
        if (hashes == null || hashes.sha256 != item.sha256) {
          problems.add(
            ExportProblem(
              hashes == null ? ExportProblemKinds.missingFile : ExportProblemKinds.checksumMismatch,
              item.path,
            ),
          );
          done++;
          return true;
        }
        local = hashes;
      } else {
        local = (sha256: item.sha256, md5: item.md5!);
      }
      final before = remote[item.path];
      try {
        final stored = await _sendChecked(root, item, local, before?.id);
        onCloud[item.path] = (sha256: item.sha256, size: item.content.length, id: stored.id);
        if (counted) {
          before == null ? sent++ : replaced++;
          if (item.studyId case final id?) changed.add(id);
        }
      } on CloudUnavailable {
        stopped = UploadStops.offline;
        return false;
      } on CloudFull {
        stopped = UploadStops.full;
        return false;
      } on CloudSignInNeeded {
        stopped = UploadStops.signIn;
        return false;
      } on CloudRejected catch (e) {
        failed.add(UploadFailure(item.path, '${e.status} ${e.detail}'));
      } on _NotVerified {
        failed.add(UploadFailure(item.path, 'checksum of the cloud copy differs'));
      }
      if (counted) {
        done++;
        bytesDone += item.content.length;
      }
      return true;
    }

    // Noted before the first file goes up: if Android closes the app half-way, these participants
    // still count as uploaded, so ParticipantDeleter never gives their IDs out again.
    await _db.batch(
      (b) => b.insertAll(_db.cloudFiles, [
        for (final item in items)
          if (item.studyId != null)
            CloudFilesCompanion.insert(
              root: root,
              path: item.path,
              sha256: _started,
              sizeBytes: item.content.length,
              remoteId: '',
              uploadedAt: now.toUtc(),
            ),
      ], mode: InsertMode.insertOrIgnore),
    );

    progress(null);
    for (final item in stopped == null ? todo : const <_Item>[]) {
      if (!await send(item, counted: true)) break;
    }

    if (stopped == null) {
      final info = _info(
        set: set,
        root: root,
        test: test,
        includeXray: includeXray,
        context: context,
        at: now,
        files: onCloud.length,
        sent: sent,
        replaced: replaced,
        moved: moved,
        alreadyThere: alreadyThere,
        failed: failed,
        problems: problems,
      );
      final history = '$historyFolder/upload_${_fileStamp(now)}.json';
      final infoItems = [_Item.text(history, info), _Item.text(ExportFiles.info, info)];
      final sums = {for (final MapEntry(:key, :value) in onCloud.entries) key: value.sha256};
      for (final i in infoItems) {
        sums[i.path] = i.sha256;
      }
      sums.remove(ExportFiles.checksums);
      final checksums = (sums.keys.toList()..sort()).map((k) => '${sums[k]}  $k\n').join();
      for (final item in [...infoItems, _Item.text(ExportFiles.checksums, checksums)]) {
        if (!await send(item, counted: false)) break;
      }
    }

    await _db.transaction(() async {
      await (_db.delete(_db.cloudFiles)..where((t) => t.root.equals(root))).go();
      await _db.batch(
        (b) => b.insertAll(_db.cloudFiles, [
          for (final MapEntry(key: path, value: f) in onCloud.entries)
            CloudFilesCompanion.insert(
              root: root,
              path: path,
              sha256: f.sha256,
              sizeBytes: f.size,
              remoteId: f.id,
              uploadedAt: now.toUtc(),
            ),
        ]),
      );
      await AuditRepository(_db).add(
        stamp.entry(
          at: now,
          action: AuditActions.uploadDone,
          isTest: false,
          target: root,
          newValue: '${sent + replaced}',
          note:
              stopped ??
              (failed.isNotEmpty || problems.isNotEmpty ? 'problems ${failed.length + problems.length}' : null),
        ),
      );
    });

    return UploadResult(
      root: root,
      participants: set.participants,
      participantsChanged: changed.length,
      sent: sent,
      replaced: replaced,
      moved: moved,
      alreadyThere: alreadyThere,
      failed: failed,
      problems: problems,
      stoppedBecause: stopped,
    );
  }

  /// Participant folders lying in another category than the one they belong to now: from → to.
  static Map<String, String> _moves(Iterable<String> paths, List<_Item> items) {
    String folderOf(String path) => path.split('/').take(2).join('/');
    final wanted = {
      for (final i in items)
        ?i.studyId: folderOf(i.path),
    };
    final moves = <String, String>{};
    for (final path in paths) {
      final to = wanted[_studyIdIn(path)];
      if (to != null && to != folderOf(path)) moves[folderOf(path)] = to;
    }
    return moves;
  }

  static bool _holds(Map<String, Object?> files, String folder) => files.keys.any((k) => k.startsWith('$folder/'));

  static void _rename<T>(Map<String, T> files, String from, String to) {
    for (final path in files.keys.where((k) => k.startsWith('$from/')).toList()) {
      files[to + path.substring(from.length)] = files.remove(path) as T;
    }
  }

  Future<List<CloudFileRow>> _known(String root) =>
      (_db.select(_db.cloudFiles)..where((t) => t.root.equals(root))).get();

  /// Recordings and X-rays first, then each participant's JSON, then the files for the whole
  /// dataset, so the cloud copy's manifest never lists a file that is not there yet.
  Future<List<_Item>> _items(DatasetFiles set) async {
    final media = <_Item>[];
    for (final m in set.media) {
      final file = File(m.source);
      media.add(_Item.media(m, await file.exists() ? await file.length() : 0));
    }
    final texts = [for (final MapEntry(:key, :value) in set.texts.entries) _Item.text(key, value)];
    int rank(_Item i) => i.source != null ? 0 : (i.studyId != null ? 1 : 2);
    return [...media, ...texts]..sort((a, b) {
      final r = rank(a).compareTo(rank(b));
      return r != 0 ? r : a.path.compareTo(b.path);
    });
  }

  Future<bool> _isThere(_Item item, RemoteFile? remote) async {
    if (remote == null) return false;
    if (remote.sha256 != null) return remote.sha256 == item.sha256;
    if (remote.md5 == null) return false;
    final md5 = item.md5 ?? (await hashFile(item.source!))?.md5;
    return md5 == remote.md5;
  }

  /// Sends a file and checks the cloud's checksum of what it stored; tries again
  /// (waiting a little longer each time) when the connection drops or the copy differs.
  Future<RemoteFile> _sendChecked(String root, _Item item, Hashes local, String? replaceId) async {
    for (var attempt = 1; ; attempt++) {
      try {
        final stored = await _store.put(root, item.path, item.content, replaceId: replaceId);
        final ok = stored.sha256 != null ? stored.sha256 == local.sha256 : stored.md5 == local.md5;
        if (ok) return stored;
        replaceId = stored.id;
        if (attempt >= _attempts) throw const _NotVerified();
      } on CloudUnavailable {
        if (attempt >= _attempts) rethrow;
      }
      await _wait(_backoff[attempt - 1]);
    }
  }

  String _info({
    required DatasetFiles set,
    required String root,
    required bool test,
    required bool includeXray,
    required AppContext context,
    required DateTime at,
    required int files,
    required int sent,
    required int replaced,
    required int moved,
    required int alreadyThere,
    required List<UploadFailure> failed,
    required List<ExportProblem> problems,
  }) =>
      '${const JsonEncoder.withIndent('  ').convert({
        'export_name': root.split('/').last,
        'kind': 'cloud_upload',
        'cloud_folder': root,
        'is_test_data': test,
        'created_at': at.toUtc().toIso8601String(),
        'site_code': context.siteCode,
        'exported_by': context.operatorId,
        'device_id': context.deviceId,
        'device_model': context.deviceModel,
        'android_version': context.androidVersion,
        'app_version': context.appVersion,
        ...set.forms,
        'participant_count': set.participants,
        'participants_by_site': set.bySite,
        'participants_by_category': set.byCategory,
        'excluded_count': set.excluded,
        'lab_pending_count': set.labPending,
        'not_included': {'unfinished_visits': set.unfinished},
        'audio_withheld_no_consent': set.audioWithheld,
        'xray_files_included': includeXray,
        'xray_may_contain_identifiers': true,
        'identifiers_included': false,
        'files_on_cloud': files,
        'files_sent_new': sent,
        'files_replaced': replaced,
        'participants_moved': moved,
        'files_already_there': alreadyThere,
        'problems': [for (final pr in problems) pr.toJson()],
        'failed': [for (final f in failed) f.toJson()],
        'checksum_file': ExportFiles.checksums,
        'note': 'Uploaded file by file. Nothing is deleted from the phone or from this folder by the app. '
            'Files that changed on the phone (CSV, JSON) replace their copy here; '
            'When a wrong study group is corrected, the participant\'s folder moves to the right category; '
            'files no longer in the dataset (for example an X-ray set aside later) stay here. '
            'Each upload is also kept in $historyFolder/.',
      })}\n';

  static String _fileStamp(DateTime at) {
    final u = at.toUtc();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${u.year}-${two(u.month)}-${two(u.day)}_${two(u.hour)}${two(u.minute)}${two(u.second)}Z';
  }
}

class _NotVerified implements Exception {
  const _NotVerified();
}

class _Item {
  const _Item._(this.path, this.source, this.content, this.sha256, this.md5);

  factory _Item.text(String path, String text) {
    final content = BytesContent.text(text);
    final h = content.hashes;
    return _Item._(path, null, content, h.sha256, h.md5);
  }

  _Item.media(ExportMedia m, int length)
    : this._(m.path, m.source, FileContent(File(m.source), length), m.expectedSha ?? '', null);

  final String path;

  /// The file on the phone (recordings and X-rays); null for text made by the app.
  final String? source;
  final UploadContent content;

  /// What the file must be: saved when it was recorded or copied, or worked out from the text.
  final String sha256;
  final String? md5;

  String? get studyId => _studyIdIn(path);
}

/// The study ID in `<category>/<study ID>/…`; null for the files of the whole dataset.
String? _studyIdIn(String path) {
  final parts = path.split('/');
  return parts.length > 2 ? parts[1] : null;
}
