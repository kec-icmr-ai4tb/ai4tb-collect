import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/db/app_database.dart';
import '../../core/db/db_providers.dart';
import '../../core/db/visit_repository.dart';
import '../../core/forms/form_definition.dart';
import '../../core/forms/form_logic.dart';
import '../../core/forms/form_providers.dart';

class VisitNotFound implements Exception {
  const VisitNotFound(this.visitId);

  final String visitId;
}

class VisitState {
  const VisitState({
    required this.form,
    required this.logic,
    required this.visit,
    required this.values,
    this.invalid = const {},
    this.confirmedUnusual = const {},
    this.saveFailed = false,
  });

  final FormDefinition form;
  final FormLogic logic;
  final VisitRow visit;

  /// Answers and identifiers together, by question key, as shown on screen.
  final Map<String, String?> values;

  /// Questions whose box holds something not allowed (e.g. 400 kg). Their stored value is cleared.
  final Set<String> invalid;

  /// Unusual values the worker has already confirmed, as `key=value`.
  final Set<String> confirmedUnusual;
  final bool saveFailed;

  int get step => visit.currentStep;
  bool get stepsDone => step >= form.steps.length;
  FormStep? get currentStep => stepsDone ? null : form.steps[step];
  Map<String, bool> get visibility => logic.visibility(values);
  StepStatus get status => logic.stepStatus(step, values, invalid: invalid);

  List<Question> get unconfirmedUnusual => [
    for (final q in status.unusual)
      if (!confirmedUnusual.contains('${q.key}=${values[q.key]}')) q,
  ];

  VisitState copyWith({
    VisitRow? visit,
    Map<String, String?>? values,
    Set<String>? invalid,
    Set<String>? confirmedUnusual,
    bool? saveFailed,
  }) => VisitState(
    form: form,
    logic: logic,
    visit: visit ?? this.visit,
    values: values ?? this.values,
    invalid: invalid ?? this.invalid,
    confirmedUnusual: confirmedUnusual ?? this.confirmedUnusual,
    saveFailed: saveFailed ?? this.saveFailed,
  );
}

final visitControllerProvider = AsyncNotifierProvider.autoDispose.family<VisitController, VisitState, String>(
  VisitController.new,
);

class VisitController extends AsyncNotifier<VisitState> {
  VisitController(this.visitId);

  final String visitId;

  /// Saves run one after another, in the order the worker made them.
  Future<void> _queue = Future.value();

  VisitRepository get _repo => ref.read(visitRepositoryProvider);

  VisitState get _s => state.requireValue;

  @override
  Future<VisitState> build() async {
    final form = await ref.watch(visitFormProvider.future);
    var visit = await _repo.visit(visitId);
    if (visit == null) throw VisitNotFound(visitId);

    final values = <String, String?>{...await _repo.answers(visitId)};
    final registration = form.registrationStep;
    if (visit.studyId == null && registration != null && visit.currentStep >= registration) {
      final studyId = await _repo.assignStudyId(visitId, cohort: _cohort(form, values));
      visit = visit.copyWith(studyId: Value(studyId));
    }
    if (visit.studyId case final studyId?) values.addAll(await _repo.identifiers(studyId));

    return VisitState(form: form, logic: FormLogic(form), visit: visit, values: values);
  }

  /// Called on every change. [invalid] means the box holds something not allowed; the stored value is cleared.
  Future<void> answer(Question q, String? value, {bool invalid = false}) {
    final s = _s;
    final values = {...s.values, q.key: value};
    final computed = {
      for (final e in s.logic.computed(values).entries)
        if (values[e.key] != e.value) e.key: e.value,
    };
    values.addAll(computed);
    final invalidKeys = {...s.invalid};
    invalid ? invalidKeys.add(q.key) : invalidKeys.remove(q.key);
    state = AsyncData(s.copyWith(values: values, invalid: invalidKeys));

    final studyId = s.visit.studyId;
    return _enqueue(() async {
      await _store(q, value, studyId, s.form.version);
      for (final e in computed.entries) {
        await _repo.saveAnswer(visitId: visitId, key: e.key, value: e.value, formVersion: s.form.version);
      }
      if (q.role == QuestionRoles.cohort && studyId != null) await _repo.updateCohort(studyId, value);
    });
  }

  void confirmUnusual(List<Question> questions) {
    final s = _s;
    state = AsyncData(
      s.copyWith(confirmedUnusual: {...s.confirmedUnusual, for (final q in questions) '${q.key}=${s.values[q.key]}'}),
    );
  }

  /// Moves to the next step if everything required is answered. Returns false if blocked.
  Future<bool> next() async {
    final s = _s;
    if (s.stepsDone || !s.status.canProceed) return false;

    final step = s.step;
    final skipped = s.logic.unansweredOptional(step, s.values);
    final values = {...s.values, for (final q in skipped) q.key: AnswerCodes.notAnswered};
    final consentQuestion = s.form.steps[step].questions.where((q) => q.role == QuestionRoles.consentObtained).firstOrNull;
    final newStep = step + 1;
    final assignId = s.visit.studyId == null && s.form.registrationStep == newStep;

    var visit = s.visit;
    final ok = await _enqueue(() async {
      for (final q in skipped) {
        await _repo.saveAnswer(visitId: visitId, key: q.key, value: AnswerCodes.notAnswered, formVersion: s.form.version);
      }
      if (consentQuestion != null && values[consentQuestion.key] == consentQuestion.mustEqual) {
        await _repo.recordConsent(visitId: visitId, formVersion: s.form.version, operatorId: visit.operatorId);
      }
      if (assignId) {
        final studyId = await _repo.assignStudyId(visitId, cohort: _cohort(s.form, values));
        visit = visit.copyWith(studyId: Value(studyId));
      }
      await _repo.setCurrentStep(visitId, newStep);
    });
    if (!ok || !ref.mounted) return false;
    state = AsyncData(_s.copyWith(visit: visit.copyWith(currentStep: newStep), values: values));
    return true;
  }

  /// Goes back one step. Returns false on the first step (the screen then leaves the visit).
  Future<bool> back() async {
    final s = _s;
    if (s.step == 0) return false;
    final newStep = s.step - 1;
    state = AsyncData(s.copyWith(visit: s.visit.copyWith(currentStep: newStep)));
    await _enqueue(() => _repo.setCurrentStep(visitId, newStep));
    return true;
  }

  /// Ends the visit early because [q] has an answer that stops it (e.g. consent = No).
  Future<void> endVisit(Question q) async {
    final reason = '${q.key}=${_s.values[q.key]}';
    await _enqueue(() => _repo.endVisit(visitId, reason));
  }

  /// Waits for all saves to finish (used before leaving the screen).
  Future<void> flush() => _queue;

  void dismissSaveError() => state = AsyncData(_s.copyWith(saveFailed: false));

  Future<void> _store(Question q, String? value, String? studyId, String formVersion) {
    if (q.store == AnswerStore.identifiers) {
      if (studyId == null) throw StateError('identifier ${q.key} before the study ID exists');
      return _repo.saveIdentifier(visitId: visitId, studyId: studyId, key: q.key, value: value);
    }
    return _repo.saveAnswer(visitId: visitId, key: q.key, value: value, formVersion: formVersion);
  }

  Future<bool> _enqueue(Future<void> Function() job) {
    final result = _queue.then((_) => job()).then((_) => true, onError: (Object e, StackTrace st) {
      if (ref.mounted && state.hasValue) state = AsyncData(_s.copyWith(saveFailed: true));
      return false;
    });
    _queue = result;
    return result;
  }

  static String? _cohort(FormDefinition form, Map<String, String?> values) {
    final key = form.questionWithRole(QuestionRoles.cohort)?.key;
    return key == null ? null : values[key];
  }
}
