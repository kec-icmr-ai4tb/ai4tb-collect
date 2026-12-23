import 'package:drift/drift.dart';

@DataClassName('SettingRow')
class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

@DataClassName('ParticipantRow')
@TableIndex(name: 'participants_dataset_id', columns: {#datasetId}, unique: true)
class Participants extends Table {
  /// The hub ID, e.g. `HUB-0001`: one series per hub.
  TextColumn get studyId => text()();
  TextColumn get siteCode => text()();
  IntColumn get serial => integer()();

  /// The overall dataset ID, e.g. `AI4TB-0001`: one series across all hubs, given with the study ID.
  /// Null only for a moment while an older database is upgraded.
  TextColumn get datasetId => text().nullable()();
  IntColumn get datasetSerial => integer().nullable()();
  TextColumn get cohort => text().nullable()();
  BoolColumn get isTest => boolean()();
  TextColumn get createdBy => text()();
  DateTimeColumn get createdAt => dateTime()();

  /// Set aside from the dataset with a reason. The data itself is kept.
  BoolColumn get excluded => boolean().withDefault(const Constant(false))();
  TextColumn get excludedReason => text().nullable()();
  DateTimeColumn get excludedAt => dateTime().nullable()();
  TextColumn get excludedBy => text().nullable()();

  /// When the participant was last included in an export file.
  DateTimeColumn get exportedAt => dateTime().nullable()();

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

  /// Set when the visit is finished and locked.
  DateTimeColumn get completedAt => dateTime().nullable()();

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

  /// Worker who saved the current value (null for answers saved before Stage 5).
  TextColumn get savedBy => text().nullable()();

  @override
  Set<Column> get primaryKey => {visitId, key};
}

/// Staff who use the app. Never deleted (their IDs are on records), only deactivated.
@DataClassName('WorkerRow')
class Workers extends Table {
  /// Shown on records, e.g. `W-01`.
  TextColumn get id => text()();
  TextColumn get displayName => text()();

  /// One of [WorkerRoles] (lib/core/auth/roles.dart).
  TextColumn get role => text()();

  /// PBKDF2-HMAC-SHA256 of the PIN; the PIN itself is never stored.
  TextColumn get pinHash => text()();
  TextColumn get pinSalt => text()();
  IntColumn get pinIterations => integer()();
  BoolColumn get active => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime()();
  TextColumn get createdBy => text()();
  DateTimeColumn get deactivatedAt => dateTime().nullable()();
  TextColumn get deactivatedBy => text().nullable()();

  /// Wrong PINs in a row; reset by a correct one.
  IntColumn get failedAttempts => integer().withDefault(const Constant(0))();
  DateTimeColumn get lockedUntil => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// One cough or quiet-room recording. Rows are never deleted for real participants;
/// a recording that is not used is marked `rejected` with a reason.
@DataClassName('AudioAttemptRow')
class AudioAttempts extends Table {
  @override
  String get tableName => 'audio_attempts';

  TextColumn get id => text()();
  TextColumn get visitId => text().references(Visits, #id)();
  TextColumn get studyId => text().references(Participants, #studyId)();

  /// `ambient` or `solicited`.
  TextColumn get type => text()();
  IntColumn get attempt => integer()();
  TextColumn get fileName => text()();

  /// `pending`, `accepted`, `accepted_flagged` or `rejected`.
  TextColumn get status => text()();
  TextColumn get statusReason => text().nullable()();
  DateTimeColumn get statusChangedAt => dateTime().nullable()();

  DateTimeColumn get recordedAt => dateTime()();
  TextColumn get formVersion => text()();
  TextColumn get operatorId => text()();
  TextColumn get deviceId => text()();
  TextColumn get deviceModel => text()();
  TextColumn get androidVersion => text()();
  TextColumn get appVersion => text()();
  BoolColumn get isTest => boolean()();

  /// What the worker ticked before recording (JSON copy of the checklist answers).
  TextColumn get environment => text().nullable()();

  RealColumn get maxSeconds => real()();

  /// `max_duration`, `stopped` or `error`.
  TextColumn get stopReason => text()();
  TextColumn get recorderError => text().nullable()();
  IntColumn get frames => integer()();

  IntColumn get fileSizeBytes => integer()();
  TextColumn get sha256 => text()();

  /// True when the header reads back as PCM, 44,100 Hz, 16-bit, mono.
  BoolColumn get formatOk => boolean()();
  TextColumn get headerError => text().nullable()();
  TextColumn get audioFormat => text().nullable()();
  IntColumn get sampleRate => integer().nullable()();
  IntColumn get bitsPerSample => integer().nullable()();
  IntColumn get channels => integer().nullable()();
  RealColumn get durationSeconds => real().nullable()();

  /// `UNPROCESSED` or `VOICE_RECOGNITION`.
  TextColumn get audioSource => text().nullable()();
  BoolColumn get unprocessedSupported => boolean().nullable()();

  /// `off`, `not_present`, `still_on` or `unknown`.
  TextColumn get autoGain => text().nullable()();
  TextColumn get noiseSuppression => text().nullable()();
  TextColumn get echoCancellation => text().nullable()();

  /// Null when the file is digital silence (or could not be measured).
  RealColumn get peakDbfs => real().nullable()();
  RealColumn get rmsDbfs => real().nullable()();
  RealColumn get clippingPercent => real().nullable()();

  /// Background level the cough was compared with (from the quiet-room sample).
  RealColumn get noiseDbfs => real().nullable()();
  IntColumn get coughCount => integer().nullable()();

  /// `good`, `check` or `retry` (the traffic light).
  TextColumn get quality => text().nullable()();

  /// Comma-separated problems found, e.g. `too_quiet,few_coughs`.
  TextColumn get qualityFlags => text().nullable()();
  TextColumn get ambientAttemptId => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// A chest X-ray file, copied byte for byte. May contain the patient's name.
@DataClassName('XrayFileRow')
class XrayFiles extends Table {
  @override
  String get tableName => 'xray_files';

  TextColumn get id => text()();
  TextColumn get visitId => text().references(Visits, #id)();
  TextColumn get studyId => text().references(Participants, #studyId)();
  IntColumn get fileNumber => integer()();
  TextColumn get fileName => text()();
  TextColumn get extension => text()();

  /// `digital_file`, `film_photo` or `screen_photo`.
  TextColumn get sourceType => text()();
  IntColumn get sizeBytes => integer()();
  TextColumn get sha256 => text()();
  BoolColumn get mayContainIdentifiers => boolean()();

  /// `kept` or `rejected`.
  TextColumn get status => text()();
  TextColumn get statusReason => text().nullable()();
  DateTimeColumn get statusChangedAt => dateTime().nullable()();

  DateTimeColumn get addedAt => dateTime()();
  TextColumn get formVersion => text()();
  TextColumn get operatorId => text()();
  BoolColumn get isTest => boolean()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Every change made after a visit is finished: who, when, old → new, and why.
/// Identifier values are never written here, only the fact that they changed.
@DataClassName('AuditRow')
class AuditLog extends Table {
  @override
  String get tableName => 'audit_log';

  TextColumn get id => text()();
  DateTimeColumn get at => dateTime()();

  /// One of [AuditActions].
  TextColumn get action => text()();
  TextColumn get studyId => text().nullable()();
  TextColumn get visitId => text().nullable()();

  /// What changed: a question key or a file name.
  TextColumn get target => text().nullable()();
  TextColumn get oldValue => text().nullable()();
  TextColumn get newValue => text().nullable()();

  /// Extra detail, e.g. why a recording was set aside.
  TextColumn get note => text().nullable()();

  /// Why the worker made the change (a reason code).
  TextColumn get reason => text().nullable()();
  TextColumn get formVersion => text().nullable()();
  TextColumn get operatorId => text()();
  TextColumn get deviceId => text()();
  TextColumn get appVersion => text()();
  BoolColumn get isTest => boolean()();

  @override
  Set<Column> get primaryKey => {id};
}

/// One lab test for a participant, entered after the visit. Answers come from the lab form
/// and are stored as JSON (question key → stored code). Rows are never deleted for real
/// participants; a wrong entry is set aside (`rejected`) with a reason.
@DataClassName('LabResultRow')
class LabResults extends Table {
  @override
  String get tableName => 'lab_results';

  TextColumn get id => text()();
  TextColumn get studyId => text().references(Participants, #studyId)();
  IntColumn get testNumber => integer()();
  TextColumn get formId => text()();
  TextColumn get formVersion => text()();
  TextColumn get answers => text()();

  /// `kept` or `rejected`.
  TextColumn get status => text()();
  TextColumn get statusReason => text().nullable()();
  DateTimeColumn get statusChangedAt => dateTime().nullable()();

  DateTimeColumn get createdAt => dateTime()();
  TextColumn get createdBy => text()();
  DateTimeColumn get updatedAt => dateTime()();
  TextColumn get deviceId => text()();
  TextColumn get appVersion => text()();
  BoolColumn get isTest => boolean()();

  @override
  Set<Column> get primaryKey => {id};
}

/// A test added from the participant's lab screen after the visit (it was not chosen in
/// the visit). Never deleted; one added by mistake is set aside (`rejected`) with a reason.
@DataClassName('AddedTestRow')
class LabTestsAdded extends Table {
  @override
  String get tableName => 'lab_tests_added';

  TextColumn get id => text()();
  TextColumn get studyId => text().references(Participants, #studyId)();

  /// A code of the visit's tests question, e.g. `truenat`.
  TextColumn get testCode => text()();

  /// `kept` or `rejected`.
  TextColumn get status => text()();
  TextColumn get statusReason => text().nullable()();
  DateTimeColumn get statusChangedAt => dateTime().nullable()();

  DateTimeColumn get addedAt => dateTime()();
  TextColumn get addedBy => text()();
  TextColumn get deviceId => text()();
  TextColumn get appVersion => text()();
  TextColumn get formVersion => text()();
  BoolColumn get isTest => boolean()();

  @override
  Set<Column> get primaryKey => {id};
}

/// The radiologist's X-ray reading and the study doctor's final classification:
/// one row per participant, answers from the lab form as JSON.
@DataClassName('ClassificationRow')
class FinalClassifications extends Table {
  @override
  String get tableName => 'final_classification';

  TextColumn get studyId => text().references(Participants, #studyId)();
  TextColumn get formId => text()();
  TextColumn get formVersion => text()();
  TextColumn get answers => text()();
  DateTimeColumn get createdAt => dateTime()();
  TextColumn get createdBy => text()();
  DateTimeColumn get updatedAt => dateTime()();
  TextColumn get updatedBy => text()();
  TextColumn get deviceId => text()();
  TextColumn get appVersion => text()();
  BoolColumn get isTest => boolean()();

  @override
  Set<Column> get primaryKey => {studyId};
}

/// Every export file made on this phone.
@DataClassName('ExportRow')
class Exports extends Table {
  @override
  String get tableName => 'exports';

  TextColumn get id => text()();
  TextColumn get fileName => text()();
  DateTimeColumn get createdAt => dateTime()();
  TextColumn get createdBy => text()();
  TextColumn get deviceId => text()();
  TextColumn get appVersion => text()();
  BoolColumn get isTest => boolean()();
  IntColumn get participantCount => integer()();
  BoolColumn get includesXray => boolean()();
  IntColumn get sizeBytes => integer()();
  TextColumn get sha256 => text()();

  /// Problems found while exporting (JSON list), e.g. a file whose checksum no longer matches.
  TextColumn get problems => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// What this phone knows is on the cloud copy: one row per file, as last checked or sent.
/// Only a note for showing what is waiting; the upload itself always asks the cloud.
@DataClassName('CloudFileRow')
class CloudFiles extends Table {
  @override
  String get tableName => 'cloud_files';

  /// The dataset folder on the cloud, e.g. `AI4TB/HUB/PH01/study`.
  TextColumn get root => text()();

  /// Path inside that folder, e.g. `participants/HUB-0001/visit.json`.
  TextColumn get path => text()();
  TextColumn get sha256 => text()();
  IntColumn get sizeBytes => integer()();
  TextColumn get remoteId => text()();
  DateTimeColumn get uploadedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {root, path};
}
