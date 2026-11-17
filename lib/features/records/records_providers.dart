import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/db/app_database.dart';
import '../../core/db/db_providers.dart';
import '../../core/db/records_repository.dart';

final recordsProvider = StreamProvider.autoDispose<List<RecordSummary>>(
  (ref) => ref.watch(recordsRepositoryProvider).watchAll(),
);

final participantProvider = StreamProvider.autoDispose.family<ParticipantRow?, String>(
  (ref, studyId) => ref.watch(recordsRepositoryProvider).watchParticipant(studyId),
);

final historyProvider = StreamProvider.autoDispose.family<List<AuditRow>, ({String visitId, String? studyId})>(
  (ref, key) => ref.watch(auditRepositoryProvider).watchFor(visitId: key.visitId, studyId: key.studyId),
);
