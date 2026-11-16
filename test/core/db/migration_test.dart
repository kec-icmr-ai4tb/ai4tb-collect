import 'dart:io';

import 'package:ai4tb_collect/core/db/app_database.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// The Stage 2 database (schema version 1), as created on the phone.
final _v1 = File('test/core/db/schema_v1.sql').readAsStringSync();

void main() {
  test('a Stage 2 database is upgraded without losing anything', () async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    final db = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          for (final statement in _v1.split(';').map((s) => s.trim()).where((s) => s.isNotEmpty)) {
            raw.execute(statement);
          }
          raw.execute("INSERT INTO settings VALUES ('language', 'ta')");
          raw.execute(
            "INSERT INTO visits VALUES ('v1', NULL, 'visit', '1.0.0-draft', 'in_progress', NULL, 7, 'HUB', 'd', 'm', "
            "'16', '1.0.0+1', 'DEV', 1, '2026-11-16T03:00:00.000Z', '2026-11-16T03:00:00.000Z')",
          );
          raw.execute("INSERT INTO answers VALUES ('v1', 'cohort', 'A', '1.0.0-draft', '2026-11-16T03:00:00.000Z', '2026-11-16T03:00:00.000Z')");
          raw.execute('PRAGMA user_version = 1');
        },
      ),
    );

    final visit = await (db.select(db.visits)..where((t) => t.id.equals('v1'))).getSingle();
    expect(visit.currentStep, 7);
    expect(visit.completedAt, isNull);
    expect((await db.select(db.answers).get()).single.value, 'A');
    expect((await db.select(db.settings).get()).single.value, 'ta');
    expect(await db.select(db.audioAttempts).get(), isEmpty);
    expect(await db.select(db.xrayFiles).get(), isEmpty);
    expect(await db.customSelect('PRAGMA user_version').map((r) => r.read<int>('user_version')).getSingle(), 2);
    await db.close();
  });
}
