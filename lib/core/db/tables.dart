import 'package:drift/drift.dart';

@DataClassName('SettingRow')
class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

@DataClassName('ParticipantRow')
class Participants extends Table {
  TextColumn get studyId => text()();
  TextColumn get siteCode => text()();
  IntColumn get serial => integer()();
  TextColumn get cohort => text().nullable()();
  BoolColumn get isTest => boolean()();
  TextColumn get createdBy => text()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {studyId};
}

/// Protected: names, phone numbers and hospital numbers. Never exported.
@DataClassName('IdentifierRow')
class Identifiers extends Table {
  TextColumn get studyId => text().references(Participants, #studyId)();
  TextColumn get key => text()();
  TextColumn get value => text()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {studyId, key};
}

@DataClassName('VisitRow')
class Visits extends Table {
  TextColumn get id => text()();
  TextColumn get studyId => text().nullable().references(Participants, #studyId)();
  TextColumn get formId => text()();
  TextColumn get formVersion => text()();
  TextColumn get status => text()();
  TextColumn get endReason => text().nullable()();
  IntColumn get currentStep => integer()();
  TextColumn get siteCode => text()();
  TextColumn get deviceId => text()();
  TextColumn get deviceModel => text()();
  TextColumn get androidVersion => text()();
  TextColumn get appVersion => text()();
  TextColumn get operatorId => text()();
  BoolColumn get isTest => boolean()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('ConsentRow')
class ConsentRecords extends Table {
  @override
  String get tableName => 'consent';

  TextColumn get visitId => text().references(Visits, #id)();
  TextColumn get formVersion => text()();
  TextColumn get recordedBy => text()();
  DateTimeColumn get recordedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {visitId};
}

@DataClassName('AnswerRow')
class Answers extends Table {
  TextColumn get visitId => text().references(Visits, #id)();
  TextColumn get key => text()();
  TextColumn get value => text().nullable()();
  TextColumn get formVersion => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {visitId, key};
}
