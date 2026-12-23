import 'package:drift/drift.dart';

import 'dataset_ids.dart';
import 'tables.dart';

export 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Settings,
    Participants,
    Identifiers,
    Visits,
    ConsentRecords,
    Answers,
    AudioAttempts,
    XrayFiles,
    AuditLog,
    LabResults,
    FinalClassifications,
    Exports,
    Workers,
    CloudFiles,
    LabTestsAdded,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  @override
  int get schemaVersion => 8;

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
      if (from < 4) {
        await m.addColumn(participants, participants.exportedAt);
        await m.createTable(labResults);
        await m.createTable(finalClassifications);
        await m.createTable(exports);
      }
      if (from < 5) {
        await m.addColumn(answers, answers.savedBy);
        await m.createTable(workers);
      }
      if (from < 6) {
        await m.createTable(cloudFiles);
      }
      if (from < 7) {
        await m.createTable(labTestsAdded);
      }
      if (from < 8) {
        await m.addColumn(participants, participants.datasetId);
        await m.addColumn(participants, participants.datasetSerial);
        for (final test in [false, true]) {
          await customStatement(
            'UPDATE participants SET dataset_serial = (SELECT COUNT(*) FROM participants p '
            'WHERE p.is_test = participants.is_test AND (p.created_at < participants.created_at '
            'OR (p.created_at = participants.created_at AND p.study_id <= participants.study_id))) '
            'WHERE is_test = ?',
            [if (test) 1 else 0],
          );
          await customStatement(
            "UPDATE participants SET dataset_id = ? || '-' || substr('0000' || dataset_serial, -4) WHERE is_test = ?",
            [datasetIdPrefix(isTest: test), if (test) 1 else 0],
          );
        }
        await m.create(participantsDatasetId);
      }
    },
    beforeOpen: (details) => customStatement('PRAGMA foreign_keys = ON'),
  );
}
