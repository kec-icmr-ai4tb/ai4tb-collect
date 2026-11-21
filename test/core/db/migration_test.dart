import 'dart:io';

import 'package:ai4tb_collect/core/db/app_database.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// The databases of Stage 2 (schema version 1), Stage 3 (version 2), Stage 4a (version 3), Stage 4 (version 4)
/// and Stage 5 (version 5).
final _v1 = File('test/core/db/schema_v1.sql').readAsStringSync();
final _v2 = File('test/core/db/schema_v2.sql').readAsStringSync();
final _v3 = File('test/core/db/schema_v3.sql').readAsStringSync();
final _v4 = File('test/core/db/schema_v4.sql').readAsStringSync();
final _v5 = File('test/core/db/schema_v5.sql').readAsStringSync();

const _current = 6;

/// Opens an old database holding [rows], which the app then upgrades.
AppDatabase _open(String schema, int version, List<String> rows) {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  return AppDatabase(
    NativeDatabase.memory(
      setup: (raw) {
        for (final statement in schema.split(';').map((s) => s.trim()).where((s) => s.isNotEmpty)) {
          raw.execute(statement);
        }
        rows.forEach(raw.execute);
        raw.execute('PRAGMA user_version = $version');
      },
    ),
  );
}

Future<int> _version(AppDatabase db) =>
    db.customSelect('PRAGMA user_version').map((r) => r.read<int>('user_version')).getSingle();

void main() {
  test('a Stage 2 database is upgraded without losing anything', () async {
    final db = _open(_v1, 1, [
      "INSERT INTO settings VALUES ('language', 'ta')",
      "INSERT INTO visits VALUES ('v1', NULL, 'visit', '1.0.0-draft', 'in_progress', NULL, 7, 'HUB', 'd', 'm', "
          "'16', '1.0.0+1', 'DEV', 1, '2026-11-16T03:00:00.000Z', '2026-11-16T03:00:00.000Z')",
      "INSERT INTO answers VALUES ('v1', 'cohort', 'A', '1.0.0-draft', '2026-11-16T03:00:00.000Z', '2026-11-16T03:00:00.000Z')",
    ]);

    final visit = await (db.select(db.visits)..where((t) => t.id.equals('v1'))).getSingle();
    expect(visit.currentStep, 7);
    expect(visit.completedAt, isNull);
    expect((await db.select(db.answers).get()).single.value, 'A');
    expect((await db.select(db.settings).get()).single.value, 'ta');
    expect(await db.select(db.audioAttempts).get(), isEmpty);
    expect(await db.select(db.xrayFiles).get(), isEmpty);
    expect(await db.select(db.auditLog).get(), isEmpty);
    expect(await _version(db), _current);
    await db.close();
  });

  test('a Stage 3 database is upgraded without losing anything; participants start included', () async {
    final db = _open(_v2, 2, [
      "INSERT INTO participants VALUES ('TEST-HUB-0001', 'HUB', 1, 'A', 1, 'DEV', '2026-11-16T03:00:00.000Z')",
      "INSERT INTO visits VALUES ('v1', 'TEST-HUB-0001', 'visit', '1.1.0-draft', 'completed', NULL, 10, 'HUB', 'd', "
          "'m', '16', '1.0.0+1', 'DEV', 1, '2026-11-16T03:00:00.000Z', '2026-11-16T04:00:00.000Z', "
          "'2026-11-16T04:00:00.000Z')",
      "INSERT INTO identifiers VALUES ('TEST-HUB-0001', 'hospital_reg_no', 'OPD-1', '2026-11-16T03:00:00.000Z')",
    ]);

    final participant = await db.select(db.participants).getSingle();
    expect(participant.cohort, 'A');
    expect(participant.excluded, isFalse);
    expect(participant.excludedReason, isNull);
    expect((await db.select(db.visits).getSingle()).completedAt, isNotNull);
    expect((await db.select(db.identifiers).getSingle()).value, 'OPD-1');
    expect(await db.select(db.auditLog).get(), isEmpty);
    expect(await _version(db), _current);
    await db.close();
  });

  test('a Stage 4a database is upgraded: exclusion and change history kept, lab and export tables added', () async {
    final db = _open(_v3, 3, [
      "INSERT INTO participants VALUES ('TEST-HUB-0001', 'HUB', 1, 'A', 1, 'DEV', '2026-11-16T03:00:00.000Z', 1, "
          "'duplicate', '2026-11-17T03:00:00.000Z', 'DEV')",
      "INSERT INTO audit_log VALUES ('a1', '2026-11-17T03:00:00.000Z', 'participant_excluded', 'TEST-HUB-0001', NULL, "
          "NULL, 'included', 'excluded', NULL, 'duplicate', NULL, 'DEV', 'd', '1.0.0+1', 1)",
    ]);

    final participant = await db.select(db.participants).getSingle();
    expect(participant.excluded, isTrue);
    expect(participant.excludedReason, 'duplicate');
    expect(participant.exportedAt, isNull);
    expect((await db.select(db.auditLog).getSingle()).action, 'participant_excluded');
    expect(await db.select(db.labResults).get(), isEmpty);
    expect(await db.select(db.finalClassifications).get(), isEmpty);
    expect(await db.select(db.exports).get(), isEmpty);
    expect(await _version(db), _current);
    await db.close();
  });

  test('a Stage 4 database is upgraded: answers keep their values, saved_by starts empty, no workers yet', () async {
    final db = _open(_v4, 4, [
      "INSERT INTO settings VALUES ('device_registered', 'false')",
      "INSERT INTO visits VALUES ('v1', NULL, 'visit', '1.1.1-draft', 'in_progress', NULL, 2, 'HUB', 'd', 'm', "
          "'16', '1.0.0+1', 'DEV', 1, '2026-11-18T03:00:00.000Z', '2026-11-18T03:00:00.000Z', NULL)",
      "INSERT INTO answers VALUES ('v1', 'cohort', 'B', '1.1.1-draft', '2026-11-18T03:00:00.000Z', '2026-11-18T03:00:00.000Z')",
    ]);

    final answer = await db.select(db.answers).getSingle();
    expect(answer.value, 'B');
    expect(answer.savedBy, isNull);
    expect(await db.select(db.workers).get(), isEmpty);
    expect((await db.select(db.visits).getSingle()).operatorId, 'DEV');
    expect(await _version(db), _current);
    await db.close();
  });

  test('a Stage 5 database is upgraded: workers and answers kept, nothing marked as uploaded yet', () async {
    final db = _open(_v5, 5, [
      "INSERT INTO workers VALUES ('W-01', 'Thiyagu', 'admin', 'h', 's', 1000, 1, '2026-11-19T03:00:00.000Z', 'W-01', "
          "NULL, NULL, 0, NULL)",
      "INSERT INTO visits VALUES ('v1', NULL, 'visit', '1.2.0-draft', 'in_progress', NULL, 2, 'HUB', 'd', 'm', "
          "'16', '1.0.0+1', 'W-01', 1, '2026-11-19T03:00:00.000Z', '2026-11-19T03:00:00.000Z', NULL)",
      "INSERT INTO answers VALUES ('v1', 'cohort', 'C', '1.2.0-draft', '2026-11-19T03:00:00.000Z', "
          "'2026-11-19T03:00:00.000Z', 'W-01')",
    ]);

    expect((await db.select(db.workers).getSingle()).displayName, 'Thiyagu');
    expect((await db.select(db.answers).getSingle()).savedBy, 'W-01');
    expect(await db.select(db.cloudFiles).get(), isEmpty);
    expect(await _version(db), _current);
    await db.close();
  });
}
