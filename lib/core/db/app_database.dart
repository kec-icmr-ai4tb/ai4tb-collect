import 'package:drift/drift.dart';

import 'tables.dart';

export 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [Settings, Participants, Identifiers, Visits, ConsentRecords, Answers, AudioAttempts, XrayFiles, AuditLog],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.addColumn(visits, visits.completedAt);
        await m.createTable(audioAttempts);
        await m.createTable(xrayFiles);
      }
      if (from < 3) {
        await m.addColumn(participants, participants.excluded);
        await m.addColumn(participants, participants.excludedReason);
        await m.addColumn(participants, participants.excludedAt);
        await m.addColumn(participants, participants.excludedBy);
        await m.createTable(auditLog);
      }
    },
    beforeOpen: (details) => customStatement('PRAGMA foreign_keys = ON'),
  );
}
