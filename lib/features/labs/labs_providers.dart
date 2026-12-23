import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/db/app_database.dart';
import '../../core/db/db_providers.dart';
import '../../core/db/lab_repository.dart';
import '../../core/forms/form_definition.dart';
import '../../core/forms/form_providers.dart';
import '../../core/i18n/app_localizations.dart';
import '../../core/labs/lab_cards.dart';
import '../visit/widgets/review_view.dart';

final labCardsProvider = FutureProvider<LabCards>(
  (ref) async => LabCards(labForm: await ref.watch(labFormProvider.future), visitForm: await ref.watch(visitFormProvider.future)),
);

Stream<List<FollowUpSummary>> _followUps(Ref ref) async* {
  final visitForm = await ref.watch(visitFormProvider.future);
  final labForm = await ref.watch(labFormProvider.future);
  yield* ref
      .watch(labRepositoryProvider)
      .watchFollowUps(
        plannedKey: visitForm.questionWithRole(QuestionRoles.testsPlanned)?.key,
        finalKey: labForm.questionWithRole(QuestionRoles.finalClassification)?.key,
      );
}

final followUpsProvider = StreamProvider.autoDispose<List<FollowUpSummary>>(_followUps);

/// Participants (not excluded) with tests still waiting for their report: study ID → how many.
final reportsWaitingProvider = StreamProvider<Map<String, int>>((ref) async* {
  final cards = await ref.watch(labCardsProvider.future);
  await for (final list in _followUps(ref)) {
    yield {
      for (final f in list)
        if (!f.participant.excluded)
          if (cards.of(f).waiting.length case final n when n > 0) f.participant.studyId: n,
    };
  }
});

final labTestsProvider = StreamProvider.autoDispose.family<List<LabResultRow>, String>(
  (ref, studyId) => ref.watch(labRepositoryProvider).watchTests(studyId),
);

final classificationProvider = StreamProvider.autoDispose.family<ClassificationRow?, String>(
  (ref, studyId) => ref.watch(labRepositoryProvider).watchClassification(studyId),
);

/// The hospital ID of a participant, shown on the read-back (on the phone only, never saved with lab answers).
final hospitalIdProvider = FutureProvider.autoDispose.family<String?, String>((ref, studyId) async {
  final key = (await ref.watch(visitFormProvider.future)).questionWithRole(QuestionRoles.hospitalId)?.key;
  if (key == null) return null;
  return (await ref.watch(visitRepositoryProvider).identifiers(studyId))[key];
});

/// The final classification as words (e.g. "Not TB"), or null if there is none.
String? classificationText(AppLocalizations l10n, String lang, FormDefinition labForm, ClassificationRow? row) {
  final q = labForm.questionWithRole(QuestionRoles.finalClassification);
  if (row == null || q == null) return null;
  return displayAnswer(l10n, lang, q, decodeAnswers(row.answers)[q.key]);
}

/// "Lab test 2: CBNAAT / GeneXpert".
String labTestName(AppLocalizations l10n, String lang, FormDefinition labForm, LabResultRow row) {
  final q = labForm.questionWithRole(QuestionRoles.labTestType);
  final values = decodeAnswers(row.answers);
  final name = q == null ? null : displayAnswer(l10n, lang, q, values[q.key]);
  return l10n.labTestHeading('${row.testNumber}', name ?? '–');
}
