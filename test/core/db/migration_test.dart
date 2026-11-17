import 'dart:io';

import 'package:ai4tb_collect/core/db/app_database.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// The Stage 2 database (schema version 1) and the Stage 3 one (version 2), as created on the phone.
final _v1 = File('test/core/db/schema_v1.sql').readAsStringSync();
final _v2 = File('test/core/db/schema_v2.sql').readAsStringSync();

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
    expect(await _version(db), 3);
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
    expect(await _version(db), 3);
    await db.close();
  });
}
