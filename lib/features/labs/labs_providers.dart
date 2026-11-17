import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/db/app_database.dart';
import '../../core/db/db_providers.dart';
import '../../core/db/lab_repository.dart';
import '../../core/forms/form_definition.dart';
import '../../core/i18n/app_localizations.dart';
import '../visit/widgets/review_view.dart';

final followUpsProvider = StreamProvider.autoDispose<List<FollowUpSummary>>(
  (ref) => ref.watch(labRepositoryProvider).watchFollowUps(),
);

final labPendingCountProvider = StreamProvider<int>((ref) => ref.watch(labRepositoryProvider).watchPendingCount());

final labTestsProvider = StreamProvider.autoDispose.family<List<LabResultRow>, String>(
  (ref, studyId) => ref.watch(labRepositoryProvider).watchTests(studyId),
);

final classificationProvider = StreamProvider.autoDispose.family<ClassificationRow?, String>(
  (ref, studyId) => ref.watch(labRepositoryProvider).watchClassification(studyId),
);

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
