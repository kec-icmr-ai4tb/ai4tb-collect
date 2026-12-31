import 'dart:typed_data';

import 'package:ai4tb_collect/core/cloud/cloud_store.dart';
import 'package:ai4tb_collect/core/cloud/google_account.dart';
import 'package:crypto/crypto.dart';

/// An in-memory cloud. [failAfter] puts succeed, then the connection "drops";
/// [garble] paths are stored wrongly that many times.
class FakeCloud implements CloudStore {
  final files = <String, ({String id, Uint8List bytes})>{};
  final puts = <String>[];
  final moves = <(String, String)>[];

  /// Thrown by the next moves, when set.
  Exception? failMove;
  int? failAfter;
  final garble = <String, int>{};
  bool reportSha256 = true;
  var _ids = 0;

  Map<String, Uint8List> under(String root) => {
    for (final e in files.entries)
      if (e.key.startsWith('$root/')) e.key.substring(root.length + 1): e.value.bytes,
  };

  RemoteFile _remote(String path, String id, Uint8List bytes) => RemoteFile(
    id: id,
    path: path,
    sizeBytes: bytes.length,
    sha256: reportSha256 ? sha256.convert(bytes).toString() : null,
    md5: md5.convert(bytes).toString(),
  );

  @override
  Future<Map<String, RemoteFile>> list(String root) async {
    if (failAfter == 0) throw const CloudUnavailable('offline');
    return {
      for (final MapEntry(:key, :value) in under(root).entries) key: _remote(key, files['$root/$key']!.id, value),
    };
  }

  @override
  Future<RemoteFile> put(String root, String path, UploadContent content, {String? replaceId}) async {
    if (failAfter != null && puts.length >= failAfter!) throw const CloudUnavailable('offline');
    puts.add(path);
    var bytes = Uint8List.fromList(await content.open().expand((c) => c).toList());
    if ((garble[path] ?? 0) > 0) {
      garble[path] = garble[path]! - 1;
      bytes = Uint8List.fromList([...bytes, 0]);
    }
    final full = '$root/$path';
    final id = replaceId ?? files[full]?.id ?? 'id${_ids++}';
    files[full] = (id: id, bytes: bytes);
    return _remote(path, id, bytes);
  }

  @override
  Future<void> moveFolder(String root, String from, String to) async {
    if (failMove case final e?) throw e;
    moves.add((from, to));
    for (final key in files.keys.where((k) => k.startsWith('$root/$from/')).toList()) {
      files['$root/$to${key.substring('$root/$from'.length)}'] = files.remove(key)!;
    }
  }
}

/// A Google account that "signs in" without any screens.
class FakeCloudAccount implements CloudAccount {
  FakeCloudAccount([this.email = 'ai4tb.project@gmail.com']);

  final String email;
  var connected = false;

  @override
  Future<String> connect() async {
    connected = true;
    return email;
  }

  @override
  Future<void> disconnect() async => connected = false;

  @override
  Future<String> token(String email, {bool refresh = false}) async => 'token';
}
