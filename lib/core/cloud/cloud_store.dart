import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:crypto/crypto.dart';

/// A file in the cloud copy of the dataset.
class RemoteFile {
  const RemoteFile({required this.id, required this.path, required this.sizeBytes, this.sha256, this.md5});

  final String id;

  /// Path inside the dataset folder, e.g. `confirmed_tb/HUB-0001/visit.json`.
  final String path;
  final int sizeBytes;

  /// The cloud's own checksums of the stored copy (null when it does not report one).
  final String? sha256;
  final String? md5;
}

/// The SHA-256 and MD5 of some content, worked out on the phone.
typedef Hashes = ({String sha256, String md5});

/// Something to send: a file on the phone, or text made by the app.
sealed class UploadContent {
  const UploadContent();

  int get length;
  Stream<List<int>> open();
}

class FileContent extends UploadContent {
  const FileContent(this.file, this.length);

  final File file;

  @override
  final int length;

  @override
  Stream<List<int>> open() => file.openRead();
}

class BytesContent extends UploadContent {
  BytesContent.text(String text) : bytes = utf8.encode(text);

  final List<int> bytes;

  @override
  int get length => bytes.length;

  @override
  Stream<List<int>> open() => Stream.value(bytes);

  Hashes get hashes => (sha256: sha256.convert(bytes).toString(), md5: md5.convert(bytes).toString());
}

/// Where the dataset is uploaded. Google Drive is the first; a study server or a storage
/// bucket can take its place without changes elsewhere in the app.
abstract interface class CloudStore {
  /// Every file under the folder [root] (e.g. `AI4TB/study/PH01_3f9a1c`), keyed by its path inside it.
  /// Empty when the folder does not exist yet.
  Future<Map<String, RemoteFile>> list(String root);

  /// Stores [content] as [root]/[path], creating folders as needed. With [replaceId], that
  /// file gets the new content (the cloud may keep the old one as an earlier version).
  /// Returns what the cloud now holds, with its own checksums.
  Future<RemoteFile> put(String root, String path, UploadContent content, {String? replaceId});

  /// Moves the folder [root]/[from] with everything in it to [root]/[to], in one step.
  /// Only the folder above may differ, e.g. `confirmed_tb/HUB-0001` to `other_respiratory/HUB-0001`.
  Future<void> moveFolder(String root, String from, String to);
}

/// No connection, or the cloud did not answer (worth trying again later).
class CloudUnavailable implements Exception {
  const CloudUnavailable(this.detail);

  final String detail;

  @override
  String toString() => 'CloudUnavailable: $detail';
}

/// The cloud account has no space left.
class CloudFull implements Exception {
  const CloudFull();

  @override
  String toString() => 'CloudFull';
}

/// The account must be connected (again) before uploading.
class CloudSignInNeeded implements Exception {
  const CloudSignInNeeded([this.detail = '']);

  final String detail;

  @override
  String toString() => 'CloudSignInNeeded: $detail';
}

/// The cloud refused this one request (the others may still work).
class CloudRejected implements Exception {
  const CloudRejected(this.status, this.detail);

  final int status;
  final String detail;

  @override
  String toString() => 'CloudRejected($status): $detail';
}

/// The SHA-256 and MD5 of a file, read in the background; null when the file is missing.
Future<Hashes?> hashFile(String path) => Isolate.run(() => _hash(path));

Future<Hashes?> _hash(String path) async {
  final file = File(path);
  if (!await file.exists()) return null;
  final shaOut = _DigestSink();
  final md5Out = _DigestSink();
  final shaIn = sha256.startChunkedConversion(shaOut);
  final md5In = md5.startChunkedConversion(md5Out);
  await for (final chunk in file.openRead()) {
    shaIn.add(chunk);
    md5In.add(chunk);
  }
  shaIn.close();
  md5In.close();
  return (sha256: shaOut.value.toString(), md5: md5Out.value.toString());
}

class _DigestSink implements Sink<Digest> {
  late Digest value;

  @override
  void add(Digest data) => value = data;

  @override
  void close() {}
}
