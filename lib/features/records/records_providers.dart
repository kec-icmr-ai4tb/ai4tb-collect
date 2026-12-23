import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/db/app_database.dart';
import '../../core/db/db_providers.dart';
import '../../core/db/records_repository.dart';
import '../../core/forms/form_definition.dart';
import '../../core/forms/form_providers.dart';

final recordsProvider = StreamProvider.autoDispose<List<RecordSummary>>((ref) async* {
  final labForm = await ref.watch(labFormProvider.future);
  yield* ref
      .watch(recordsRepositoryProvider)
      .watchAll(finalKey: labForm.questionWithRole(QuestionRoles.finalClassification)?.key);
});

final participantProvider = StreamProvider.autoDispose.family<ParticipantRow?, String>(
  (ref, studyId) => ref.watch(recordsRepositoryProvider).watchParticipant(studyId),
);

final historyProvider = StreamProvider.autoDispose.family<List<AuditRow>, ({String visitId, String? studyId})>(
  (ref, key) => ref.watch(auditRepositoryProvider).watchFor(visitId: key.visitId, studyId: key.studyId),
);
