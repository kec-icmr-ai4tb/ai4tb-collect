import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/common.dart' show CommonDatabase;
import 'package:sqlite3/sqlite3.dart';

/// The database file before Stage 5c (not encrypted).
const plainDatabaseName = 'ai4tb';

/// The encrypted database (SQLite3MultipleCiphers, default cipher).
const encryptedDatabaseName = 'ai4tb_secure';

const _keyName = 'database_key_v1';

/// The key exists in the Keystore-backed storage, but the encrypted database it opens
/// does not, or the other way round. Never solved by making a new key, which would make
/// the data unreadable for good.
class DatabaseKeyMissing implements Exception {
  const DatabaseKeyMissing();

  @override
  String toString() => 'DatabaseKeyMissing: the encrypted database exists but its key is gone';
}

class EncryptionCheckFailed implements Exception {
  const EncryptionCheckFailed(this.message);

  final String message;

  @override
  String toString() => 'EncryptionCheckFailed: $message';
}

/// What moving the plain database into the encrypted one copied: rows per table.
class EncryptionReport {
  const EncryptionReport(this.rowCounts);

  final Map<String, int> rowCounts;
}

/// Small wrapper so tests can stand in for the Android Keystore.
abstract class KeyStore {
  Future<String?> read(String name);
  Future<void> write(String name, String value);
}

class SecureKeyStore implements KeyStore {
  /// `resetOnError` is on by default in the plugin: any read error would erase the key, and with it
  /// every answer in the encrypted database. An error must reach the caller instead.
  static const options = AndroidOptions(resetOnError: false);

  const SecureKeyStore([this._storage = const FlutterSecureStorage(aOptions: options)]);

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read(String name) => _storage.read(key: name);

  @override
  Future<void> write(String name, String value) => _storage.write(key: name, value: value);
}

/// The database key: 256 random bits made on first run and kept in the Android
/// Keystore-backed storage. Never shown and never exported.
Future<String> databaseKey(KeyStore store, {required bool encryptedDatabaseExists}) async {
  final existing = await store.read(_keyName);
  if (existing != null) return existing;
  if (encryptedDatabaseExists) throw const DatabaseKeyMissing();
  final random = Random.secure();
  final key = base64Url.encode(List<int>.generate(32, (_) => random.nextInt(256)));
  await store.write(_keyName, key);
  return key;
}

String _quote(String s) => "'${s.replaceAll("'", "''")}'";

/// Runs before drift uses the encrypted database.
void unlockDatabase(CommonDatabase db, String key) {
  if (db.select('PRAGMA cipher').isEmpty) {
    throw const EncryptionCheckFailed('SQLite3MultipleCiphers is not linked (check hooks in pubspec.yaml)');
  }
  db.execute('PRAGMA key = ${_quote(key)}');
}

Map<String, int> _rowCounts(CommonDatabase db) {
  final tables = db
      .select("SELECT name FROM sqlite_master WHERE type = 'table' AND name NOT LIKE 'sqlite_%' ORDER BY name")
      .map((r) => r['name'] as String);
  return {for (final t in tables) t: db.select('SELECT COUNT(*) AS n FROM "$t"').first['n'] as int};
}

int _userVersion(CommonDatabase db) => db.select('PRAGMA user_version').first['user_version'] as int;

File _file(String dir, String name) => File(p.join(dir, '$name.sqlite'));

void _deleteWithSideFiles(File f) {
  for (final suffix in ['', '-wal', '-shm', '-journal']) {
    final side = File('${f.path}$suffix');
    if (side.existsSync()) side.deleteSync();
  }
}

/// Moves the plain database (if any) into a new encrypted file: copies it with
/// `VACUUM INTO`, encrypts the copy, checks that every table has the same number of rows,
/// and only then gives the copy its final name and removes the plain file. If anything
/// fails, the plain database is left as it was. Safe to call on every start.
EncryptionReport? encryptExistingDatabase({required String directory, required String key}) {
  final plain = _file(directory, plainDatabaseName);
  final encrypted = _file(directory, encryptedDatabaseName);
  if (encrypted.existsSync()) {
    // The copy was checked before it got this name, so a plain file left over from an
    // interrupted start can go.
    if (plain.existsSync()) _deleteWithSideFiles(plain);
    return null;
  }
  if (!plain.existsSync()) return null;

  final copy = File('${encrypted.path}.tmp');
  if (copy.existsSync()) copy.deleteSync();

  final source = sqlite3.open(plain.path);
  final Map<String, int> counts;
  final int version;
  try {
    counts = _rowCounts(source);
    version = _userVersion(source);
    source.execute('VACUUM INTO ${_quote(copy.path)}');
  } finally {
    source.close();
  }

  final target = sqlite3.open(copy.path);
  try {
    if (target.select('PRAGMA cipher').isEmpty) throw const EncryptionCheckFailed('no cipher support');
    target.execute('PRAGMA rekey = ${_quote(key)}');
  } finally {
    target.close();
  }

  final check = sqlite3.open(copy.path);
  try {
    unlockDatabase(check, key);
    final copied = _rowCounts(check);
    if (copied.length != counts.length || counts.entries.any((e) => copied[e.key] != e.value)) {
      throw EncryptionCheckFailed('row counts differ: $counts vs $copied');
    }
    if (_userVersion(check) != version) check.execute('PRAGMA user_version = $version');
  } catch (_) {
    check.close();
    copy.deleteSync();
    rethrow;
  }
  check.close();

  copy.renameSync(encrypted.path);
  _deleteWithSideFiles(plain);
  return EncryptionReport(counts);
}

/// Opens the encrypted database (in a background isolate, as before).
QueryExecutor openEncryptedDatabase(String key) => driftDatabase(
  name: encryptedDatabaseName,
  native: DriftNativeOptions(setup: (db) => unlockDatabase(db, key)),
);
