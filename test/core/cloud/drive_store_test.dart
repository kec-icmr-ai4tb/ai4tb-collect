import 'dart:convert';
import 'dart:io';

import 'package:ai4tb_collect/core/cloud/cloud_store.dart';
import 'package:ai4tb_collect/core/cloud/drive_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// A pretend Drive: answers the requests [DriveStore] makes, and remembers them.
class FakeDrive {
  final items = <Map<String, Object?>>[];
  final requests = <String>[];
  final contents = <String, List<int>>{};
  var tokens = <String>[];
  String? failWith;
  var _ids = 0;

  void add(String id, String name, {String? parent, bool folder = false, String? sha}) => items.add({
    'id': id,
    'name': name,
    'parents': [parent ?? 'root'],
    'mimeType': folder ? DriveStore.folderType : 'text/csv',
    'size': '3',
    'sha256Checksum': ?sha,
  });

  late final client = MockClient.streaming((request, body) async {
    final bytes = await body.toBytes();
    final auth = request.headers['Authorization']!;
    requests.add(
      '${request.method} ${request.url.path}${request.url.queryParameters['uploadType'] == null ? '' : ' resumable'}',
    );
    http.StreamedResponse json(Object value, {int status = 200, Map<String, String> headers = const {}}) =>
        http.StreamedResponse(Stream.value(utf8.encode(jsonEncode(value))), status, headers: headers);
    if (failWith == 'offline') throw const SocketException('no network');
    if (auth == 'Bearer old') {
      return json({
        'error': {'code': 401, 'message': 'expired'},
      }, status: 401);
    }
    if (failWith == 'full') {
      return json({
        'error': {
          'code': 403,
          'message': 'The user\'s Drive storage quota has been exceeded.',
          'errors': [
            {'reason': 'storageQuotaExceeded'},
          ],
        },
      }, status: 403);
    }
    final path = request.url.path;
    if (request.method == 'GET' && path == '/drive/v3/files') return json({'files': items});
    if (request.method == 'POST' && path == '/drive/v3/files') {
      final meta = jsonDecode(utf8.decode(bytes)) as Map<String, Object?>;
      final id = 'f${_ids++}';
      add(id, meta['name']! as String, parent: (meta['parents']! as List).single as String, folder: true);
      return json({'id': id});
    }
    if (path.startsWith('/upload/drive/v3/files')) {
      final existing = path.split('/').last;
      if (existing != 'files' && !items.any((i) => i['id'] == existing)) {
        return json({
          'error': {'code': 404, 'message': 'File not found'},
        }, status: 404);
      }
      final id = existing == 'files' ? 'n${_ids++}' : existing;
      if (existing == 'files') {
        final meta = jsonDecode(utf8.decode(bytes)) as Map<String, Object?>;
        add(id, meta['name']! as String, parent: (meta['parents']! as List).single as String);
      }
      return json({}, headers: {'location': 'https://upload.example/session/$id'});
    }
    if (request.method == 'PUT' && request.url.host == 'upload.example') {
      final id = path.split('/').last;
      contents[id] = bytes;
      return json({
        'id': id,
        'name': 'x',
        'size': '${bytes.length}',
        'sha256Checksum': BytesContent.text(utf8.decode(bytes)).hashes.sha256,
      });
    }
    return json({
      'error': {'code': 404, 'message': 'not found'},
    }, status: 404);
  });

  DriveStore store() => DriveStore(
    client: client,
    token: ({bool refresh = false}) async {
      final t = refresh || tokens.isEmpty ? 'new' : tokens.removeAt(0);
      return t;
    },
  );
}

void main() {
  test('list turns the folders the app made into paths under the dataset folder', () async {
    final drive = FakeDrive()
      ..add('top', 'AI4TB', folder: true)
      ..add('study', 'study', parent: 'top', folder: true)
      ..add('phone', 'HUB_PH01', parent: 'study', folder: true)
      ..add('m', 'manifest.csv', parent: 'phone', sha: 'abc')
      ..add('parts', 'participants', parent: 'phone', folder: true)
      ..add('one', 'HUB-0001', parent: 'parts', folder: true)
      ..add('v', 'visit.json', parent: 'one', sha: 'def')
      ..add('other', 'manifest.csv', parent: 'top');

    final files = await drive.store().list('AI4TB/study/HUB_PH01');
    expect(files.keys, unorderedEquals(['manifest.csv', 'participants/HUB-0001/visit.json']));
    expect(files['participants/HUB-0001/visit.json']!.sha256, 'def');
    expect(drive.requests.single, 'GET /drive/v3/files');
  });

  test('put makes only the missing folders, uploads, and a replace keeps the same file', () async {
    final drive = FakeDrive()
      ..add('top', 'AI4TB', folder: true)
      ..add('study', 'study', parent: 'top', folder: true);
    final store = drive.store();
    await store.list('AI4TB/study/HUB_PH01');

    final made = await store.put('AI4TB/study/HUB_PH01', 'participants/HUB-0001/visit.json', BytesContent.text('{}'));
    expect(made.sha256, BytesContent.text('{}').hashes.sha256);
    expect(drive.requests.where((r) => r == 'POST /drive/v3/files'), hasLength(3));
    expect(drive.requests, contains('POST /upload/drive/v3/files resumable'));

    drive.requests.clear();
    final again = await store.put('AI4TB/study/HUB_PH01', 'participants/HUB-0002/visit.json', BytesContent.text('[]'));
    expect(drive.requests.where((r) => r == 'POST /drive/v3/files'), hasLength(1));

    drive.requests.clear();
    final replaced = await store.put(
      'AI4TB/study/HUB_PH01',
      'participants/HUB-0002/visit.json',
      BytesContent.text('[1]'),
      replaceId: again.id,
    );
    expect(replaced.id, again.id);
    expect(drive.requests.first, 'PATCH /upload/drive/v3/files/${again.id} resumable');
    expect(utf8.decode(drive.contents[again.id]!), '[1]');
  });

  test('an expired token is renewed once; no network, a full Drive and other refusals are told apart', () async {
    final drive = FakeDrive()..tokens = ['old'];
    expect(await drive.store().list('AI4TB/study/X'), isEmpty);
    expect(drive.requests, hasLength(2));

    drive.failWith = 'full';
    await expectLater(drive.store().put('AI4TB/study/X', 'a.csv', BytesContent.text('a')), throwsA(isA<CloudFull>()));
    drive.failWith = 'offline';
    await expectLater(drive.store().list('AI4TB/study/X'), throwsA(isA<CloudUnavailable>()));
    drive.failWith = null;
    final store = drive.store();
    await store.list('AI4TB/study/X');
    final made = await store.put('AI4TB/study/X', 'a.csv', BytesContent.text('a'), replaceId: 'gone');
    expect(made.id, isNot('gone'));
  });

  test('files get their proper type', () {
    expect(mimeTypeOf('participants/A/cough/a.wav'), 'audio/wav');
    expect(mimeTypeOf('participants/A/xray/a.DCM'), 'application/dicom');
    expect(mimeTypeOf('checksums.sha256'), 'text/plain');
    expect(mimeTypeOf('participants/A/xray/a.heic'), 'application/octet-stream');
  });
}
