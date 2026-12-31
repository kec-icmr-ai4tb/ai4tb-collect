import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;

import 'cloud_store.dart';

/// Gives a Google access token for the Drive permission; [refresh] asks for a new one.
typedef TokenSource = Future<String> Function({bool refresh});

/// Google Drive, through its web API, with the `drive.file` permission: the app sees only
/// the files and folders it made itself.
class DriveStore implements CloudStore {
  DriveStore({required this._token, http.Client? client}) : _client = client ?? http.Client();

  static const scope = 'https://www.googleapis.com/auth/drive.file';
  static const folderType = 'application/vnd.google-apps.folder';
  static const _files = 'https://www.googleapis.com/drive/v3/files';
  static const _uploads = 'https://www.googleapis.com/upload/drive/v3/files';
  static const _fileFields = 'id,name,size,md5Checksum,sha256Checksum';
  static const _apiTimeout = Duration(seconds: 60);
  static const _sendTimeout = Duration(minutes: 15);

  final TokenSource _token;
  final http.Client _client;

  /// Folder path (from the top, e.g. `AI4TB/study`) → Drive ID, filled by [list].
  final _folders = <String, String>{};
  final _listed = <String>{};

  @override
  Future<Map<String, RemoteFile>> list(String root) async {
    final items = <_Item>[];
    String? page;
    do {
      final response = await _call(
        () => http.Request(
          'GET',
          Uri.parse(_files).replace(
            queryParameters: {
              'q': 'trashed = false',
              'spaces': 'drive',
              'orderBy': 'createdTime',
              'pageSize': '1000',
              'fields': 'nextPageToken,files(id,name,mimeType,parents,size,md5Checksum,sha256Checksum)',
              'pageToken': ?page,
            },
          ),
        ),
      );
      final body = jsonDecode(response.body) as Map<String, Object?>;
      items.addAll([for (final f in body['files'] as List? ?? const []) _Item.fromJson(f as Map<String, Object?>)]);
      page = body['nextPageToken'] as String?;
    } while (page != null);

    final byId = {for (final i in items) i.id: i};
    String? pathOf(_Item item) {
      final names = [item.name];
      var at = item;
      for (var depth = 0; depth < 32; depth++) {
        final parent = at.parent == null ? null : byId[at.parent];
        if (parent == null) return names.reversed.join('/');
        names.add(parent.name);
        at = parent;
      }
      return null;
    }

    final files = <String, RemoteFile>{};
    for (final item in items) {
      final path = pathOf(item);
      if (path == null) continue;
      if (item.isFolder) {
        _folders.putIfAbsent(path, () => item.id);
      } else if (path.startsWith('$root/')) {
        final inside = path.substring(root.length + 1);
        files.putIfAbsent(
          inside,
          () => RemoteFile(id: item.id, path: inside, sizeBytes: item.size, sha256: item.sha256, md5: item.md5),
        );
      }
    }
    _listed.add(root);
    return files;
  }

  @override
  Future<RemoteFile> put(String root, String path, UploadContent content, {String? replaceId}) async {
    if (!_listed.contains(root)) await list(root);
    if (replaceId != null) {
      try {
        return await _send('PATCH', '$_uploads/$replaceId', const {}, content, path);
      } on CloudRejected catch (e) {
        if (e.status != HttpStatus.notFound) rethrow;
      }
    }
    final parent = await _folder(p.posix.dirname('$root/$path'));
    return _send(
      'POST',
      _uploads,
      {
        'name': p.posix.basename(path),
        'parents': [parent],
      },
      content,
      path,
    );
  }

  @override
  Future<void> moveFolder(String root, String from, String to) async {
    if (!_listed.contains(root)) await list(root);
    final (source, target) = ('$root/$from', '$root/$to');
    final id = _folders[source];
    final above = _folders[p.posix.dirname(source)];
    if (id == null || above == null) throw CloudRejected(HttpStatus.notFound, 'no folder $from');
    final parent = await _folder(p.posix.dirname(target));
    await _call(
      () => http.Request(
        'PATCH',
        Uri.parse('$_files/$id').replace(queryParameters: {'addParents': parent, 'removeParents': above, 'fields': 'id'}),
      )
        ..headers['Content-Type'] = 'application/json; charset=UTF-8'
        ..body = '{}',
    );
    for (final path in _folders.keys.where((k) => k == source || k.startsWith('$source/')).toList()) {
      _folders[target + path.substring(source.length)] = _folders.remove(path)!;
    }
  }

  Future<String> _folder(String path) async {
    if (_folders[path] case final id?) return id;
    final above = p.posix.dirname(path);
    final parent = above == '.' ? 'root' : await _folder(above);
    final response = await _call(
      () => http.Request('POST', Uri.parse(_files).replace(queryParameters: {'fields': 'id'}))
        ..headers['Content-Type'] = 'application/json; charset=UTF-8'
        ..body = jsonEncode({
          'name': p.posix.basename(path),
          'mimeType': folderType,
          'parents': [parent],
        }),
    );
    return _folders[path] = (jsonDecode(response.body) as Map<String, Object?>)['id']! as String;
  }

  /// A resumable upload: one request opens it, the next sends the content.
  Future<RemoteFile> _send(
    String method,
    String url,
    Map<String, Object?> metadata,
    UploadContent content,
    String path,
  ) async {
    final type = mimeTypeOf(path);
    final opened = await _call(
      () =>
          http.Request(
              method,
              Uri.parse(url).replace(queryParameters: {'uploadType': 'resumable', 'fields': _fileFields}),
            )
            ..headers.addAll({
              'Content-Type': 'application/json; charset=UTF-8',
              'X-Upload-Content-Type': type,
              'X-Upload-Content-Length': '${content.length}',
            })
            ..body = jsonEncode(metadata),
    );
    final session = opened.headers['location'];
    if (session == null) throw const CloudRejected(0, 'no upload address');
    final response = await _call(() {
      final request = http.StreamedRequest('PUT', Uri.parse(session))
        ..contentLength = content.length
        ..headers['Content-Type'] = type;
      content.open().listen(request.sink.add, onError: request.sink.addError, onDone: request.sink.close);
      return request;
    }, timeout: _sendTimeout);
    final f = _Item.fromJson(jsonDecode(response.body) as Map<String, Object?>);
    return RemoteFile(id: f.id, path: path, sizeBytes: f.size, sha256: f.sha256, md5: f.md5);
  }

  /// Sends a request with the access token, once more with a fresh token if Google says it expired.
  Future<http.Response> _call(http.BaseRequest Function() build, {Duration timeout = _apiTimeout}) async {
    for (var attempt = 0; ; attempt++) {
      final request = build()..headers['Authorization'] = 'Bearer ${await _token(refresh: attempt > 0)}';
      final http.Response response;
      try {
        response = await http.Response.fromStream(await _client.send(request).timeout(timeout)).timeout(timeout);
      } on SocketException catch (e) {
        throw CloudUnavailable(e.message);
      } on TimeoutException {
        throw const CloudUnavailable('timeout');
      } on HandshakeException catch (e) {
        throw CloudUnavailable(e.message);
      } on http.ClientException catch (e) {
        throw CloudUnavailable(e.message);
      }
      final status = response.statusCode;
      if (status >= 200 && status < 300) return response;
      if (status == HttpStatus.unauthorized) {
        if (attempt == 0) continue;
        throw CloudSignInNeeded(_message(response));
      }
      final reasons = _reasons(response);
      if (reasons.contains('storageQuotaExceeded')) throw const CloudFull();
      if (status == 429 ||
          status >= 500 ||
          reasons.any((r) => r.contains('RateLimitExceeded') || r == 'rateLimitExceeded')) {
        throw CloudUnavailable('$status ${_message(response)}');
      }
      throw CloudRejected(status, _message(response));
    }
  }

  static Map<String, Object?>? _error(http.Response r) {
    try {
      return (jsonDecode(r.body) as Map<String, Object?>)['error'] as Map<String, Object?>?;
    } on Object {
      return null;
    }
  }

  static String _message(http.Response r) => _error(r)?['message'] as String? ?? r.reasonPhrase ?? '';

  static List<String> _reasons(http.Response r) => [
    for (final e in _error(r)?['errors'] as List? ?? const [])
      if ((e as Map<String, Object?>)['reason'] case final String reason) reason,
  ];
}

String mimeTypeOf(String path) => switch (p.extension(path).toLowerCase()) {
  '.csv' => 'text/csv',
  '.json' => 'application/json',
  '.txt' || '.sha256' => 'text/plain',
  '.wav' => 'audio/wav',
  '.dcm' => 'application/dicom',
  '.jpg' || '.jpeg' => 'image/jpeg',
  '.png' => 'image/png',
  _ => 'application/octet-stream',
};

class _Item {
  const _Item({
    required this.id,
    required this.name,
    required this.isFolder,
    required this.size,
    this.parent,
    this.sha256,
    this.md5,
  });

  factory _Item.fromJson(Map<String, Object?> j) => _Item(
    id: j['id']! as String,
    name: j['name'] as String? ?? '',
    isFolder: j['mimeType'] == DriveStore.folderType,
    parent: (j['parents'] as List?)?.firstOrNull as String?,
    size: int.tryParse('${j['size'] ?? ''}') ?? 0,
    sha256: j['sha256Checksum'] as String?,
    md5: j['md5Checksum'] as String?,
  );

  final String id;
  final String name;
  final bool isFolder;
  final String? parent;
  final int size;
  final String? sha256;
  final String? md5;
}
