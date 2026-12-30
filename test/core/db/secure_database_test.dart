import 'dart:io';

import 'package:ai4tb_collect/core/db/app_database.dart';
import 'package:ai4tb_collect/core/db/secure_database.dart';
import 'package:ai4tb_collect/core/db/visit_repository.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';

import '../../helpers/test_db.dart';

class _MemoryKeys implements KeyStore {
  final values = <String, String>{};

  @override
  Future<String?> read(String name) async => values[name];

  @override
  Future<void> write(String name, String value) async => values[name] = value;
}

class _LockedKeys extends _MemoryKeys {
  @override
  Future<String?> read(String name) async => throw StateError('Keystore error');
}

void main() {
  late Directory dir;

  setUp(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    dir = Directory.systemTemp.createTempSync('ai4tb_secure');
  });
  tearDown(() => dir.deleteSync(recursive: true));

  File plain() => File(p.join(dir.path, '$plainDatabaseName.sqlite'));
  File encrypted() => File(p.join(dir.path, '$encryptedDatabaseName.sqlite'));

  /// A Stage 4/5b database on disk, unencrypted, with a visit and its answers.
  Future<void> makePlainDatabase() async {
    final db = AppDatabase(NativeDatabase(plain()));
    final visits = VisitRepository(db);
    final v = await visits.createVisit(context: testAppContext, formId: 'visit', formVersion: 'v');
    await visits.assignStudyId(v.id);
    await visits.saveAnswer(visitId: v.id, key: 'age_years', value: '45', formVersion: 'v');
    await db.close();
  }

  test('the key is made once, kept, and never replaced while the encrypted database exists', () async {
    final keys = _MemoryKeys();
    final key = await databaseKey(keys, encryptedDatabaseExists: false);
    expect(key.length, greaterThanOrEqualTo(43));
    expect(await databaseKey(keys, encryptedDatabaseExists: true), key);
    await expectLater(databaseKey(_MemoryKeys(), encryptedDatabaseExists: true), throwsA(isA<DatabaseKeyMissing>()));
  });

  test('a key that cannot be read is an error; it is never erased or replaced', () async {
    expect(SecureKeyStore.options.toMap()['resetOnError'], 'false');
    final keys = _LockedKeys();
    for (final exists in [true, false]) {
      await expectLater(databaseKey(keys, encryptedDatabaseExists: exists), throwsA(isA<StateError>()));
    }
    expect(keys.values, isEmpty);
  });

  test('the existing data moves into an encrypted file that cannot be read without the key', () async {
    await makePlainDatabase();
    const key = 'test-key-0123456789abcdefghijklmnopqrstuvw';

    final report = encryptExistingDatabase(directory: dir.path, key: key);
    expect(report, isNotNull);
    expect(report!.rowCounts['visits'], 1);
    expect(report.rowCounts['answers'], 1);
    expect(report.rowCounts['participants'], 1);
    expect(plain().existsSync(), isFalse);
    expect(encrypted().existsSync(), isTrue);
    expect(File('${encrypted().path}.tmp').existsSync(), isFalse);

    final bytes = encrypted().readAsBytesSync();
    expect(String.fromCharCodes(bytes).contains('TEST-HUB-0001'), isFalse, reason: 'no readable text in the file');
    expect(String.fromCharCodes(bytes.take(16)).startsWith('SQLite format 3'), isFalse);

    final noKey = sqlite3.open(encrypted().path);
    expect(() => noKey.select('SELECT COUNT(*) FROM visits'), throwsA(isA<SqliteException>()));
    noKey.close();
    final wrongKey = sqlite3.open(encrypted().path);
    expect(() {
      unlockDatabase(wrongKey, 'not-the-key');
      wrongKey.select('SELECT COUNT(*) FROM visits');
    }, throwsA(isA<SqliteException>()));
    wrongKey.close();

    final db = AppDatabase(NativeDatabase(encrypted(), setup: (raw) => unlockDatabase(raw, key)));
    expect((await db.select(db.participants).getSingle()).studyId, 'TEST-HUB-0001');
    expect((await db.select(db.answers).getSingle()).value, '45');
    final version = await db.customSelect('PRAGMA user_version').getSingle();
    expect(version.read<int>('user_version'), db.schemaVersion);
    await db.close();

    expect(encryptExistingDatabase(directory: dir.path, key: key), isNull, reason: 'runs once only');
  });

  test('a fresh install has nothing to move; a plain file left over after the move is removed', () async {
    expect(encryptExistingDatabase(directory: dir.path, key: 'k'), isNull);
    await makePlainDatabase();
    encryptExistingDatabase(directory: dir.path, key: 'k');
    await makePlainDatabase();
    expect(encryptExistingDatabase(directory: dir.path, key: 'k'), isNull);
    expect(plain().existsSync(), isFalse);
  });
}
