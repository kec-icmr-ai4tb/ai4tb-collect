import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/auth/auth_controller.dart';
import '../../core/db/app_database.dart';
import '../../core/db/audio_repository.dart';
import '../../core/db/db_providers.dart';
import '../../core/db/visit_repository.dart';
import '../../core/db/xray_repository.dart';
import '../../core/forms/form_definition.dart';
import '../../core/forms/form_logic.dart';
import '../../core/forms/form_providers.dart';

class VisitNotFound implements Exception {
  const VisitNotFound(this.visitId);

  final String visitId;
}

/// What Next did.
sealed class NextOutcome {
  const NextOutcome();
}

final class NextMoved extends NextOutcome {
  const NextMoved();
}

/// Something is missing, or the save failed.
final class NextBlocked extends NextOutcome {
  const NextBlocked();
}

/// The hospital ID typed is already used by [studyId] at this site. Nothing was saved.
final class NextAlreadyRegistered extends NextOutcome {
  const NextAlreadyRegistered(this.studyId);

  final String studyId;
}

/// Something a step needs besides its questions.
enum StepNeed { coughRecording, xrayFile, earlierSteps }

class VisitState {
  const VisitState({
    required this.form,
    required this.logic,
    required this.visit,
    required this.values,
    this.attempts = const [],
    this.xrays = const [],
    this.invalid = const {},
    this.confirmedUnusual = const {},
    this.saveFailed = false,
    this.returnToReview = false,
  });

  final FormDefinition form;
  final FormLogic logic;
  final VisitRow visit;

  /// Answers and identifiers together, by question key, as shown on screen.
  final Map<String, String?> values;

  /// Cough and quiet-room recordings of this visit.
  final List<AudioAttemptRow> attempts;
  final List<XrayFileRow> xrays;

  /// Questions whose box holds something not allowed (e.g. 400 kg). Their stored value is cleared.
  final Set<String> invalid;

  /// Unusual values the worker has already confirmed, as `key=value`.
  final Set<String> confirmedUnusual;
  final bool saveFailed;

  /// The worker came here from the review screen with "Edit".
  final bool returnToReview;

  int get step => visit.currentStep.clamp(0, form.steps.length - 1);
  FormStep get currentStep => form.steps[step];
  bool get completed => visit.status == VisitStatus.completed;
  Map<String, bool> get visibility => logic.visibility(values, savedWith: savedWith);
  List<bool> get stepVisibility => logic.stepVisibility(values);
  StepStatus get status => logic.stepStatus(step, values, invalid: invalid, savedWith: savedWith);

  /// For a finished visit, the form version it was made with: questions added later are not missing.
  String? get savedWith => completed ? visit.formVersion : null;
  /// Answers that contradict each other.
  List<FormCheck> get contradictions => logic.contradictions(values, savedWith: savedWith, on: visit.createdAt.toLocal());

  /// The contradictions to show under question [q].
  List<FormCheck> contradictionsAt(Question q) => [
    for (final c in contradictions)
      if (logic.checkPlace(c, q.stepIndex) == q.key) c,
  ];

  int? get reviewStep => form.stepOfKind(StepKind.review);

  /// The hospital patient ID typed on the registration step (shown on the phone only).
  String? get hospitalId {
    final key = form.questionWithRole(QuestionRoles.hospitalId)?.key;
    final value = key == null ? null : values[key];
    return isAnswered(value) ? value : null;
  }

  bool get coughDone => attempts.any((a) => a.type == AttemptType.solicited && AttemptStatus.used.contains(a.status));

  List<XrayFileRow> get keptXrays => [for (final x in xrays) if (x.status == XrayStatus.kept) x];

  bool get xrayFileNeeded {
    final key = form.questionWithRole(QuestionRoles.xrayAvailable)?.key;
    return key != null && values[key] == AnswerCodes.yes;
  }

  /// What step [index] still needs besides its questions.
  List<StepNeed> needs(int index) => switch (form.steps[index].kind) {
    StepKind.cough when !coughDone => [StepNeed.coughRecording],
    StepKind.xray when xrayFileNeeded && keptXrays.isEmpty => [StepNeed.xrayFile],
    StepKind.review when incompleteSteps.isNotEmpty => [StepNeed.earlierSteps],
    _ => const [],
  };

  bool isStepComplete(int index) =>
      logic.stepStatus(index, values, invalid: invalid, savedWith: savedWith).canProceed && needs(index).isEmpty;

  /// Shown steps before the review that are not finished yet.
  List<int> get incompleteSteps {
    final review = reviewStep ?? form.steps.length;
    final shown = stepVisibility;
    return [
      for (var i = 0; i < review; i++)
        if (shown[i] && !isStepComplete(i)) i,
    ];
  }

  bool get canProceed => !completed && status.canProceed && needs(step).isEmpty;

  List<Question> get unconfirmedUnusual => [
    for (final q in status.unusual)
      if (!confirmedUnusual.contains('${q.key}=${values[q.key]}')) q,
  ];

  VisitState copyWith({
    VisitRow? visit,
    Map<String, String?>? values,
    List<AudioAttemptRow>? attempts,
    List<XrayFileRow>? xrays,
    Set<String>? invalid,
    Set<String>? confirmedUnusual,
    bool? saveFailed,
    bool? returnToReview,
  }) => VisitState(
    form: form,
    logic: logic,
    visit: visit ?? this.visit,
    values: values ?? this.values,
    attempts: attempts ?? this.attempts,
    xrays: xrays ?? this.xrays,
    invalid: invalid ?? this.invalid,
    confirmedUnusual: confirmedUnusual ?? this.confirmedUnusual,
    saveFailed: saveFailed ?? this.saveFailed,
    returnToReview: returnToReview ?? this.returnToReview,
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

  /// Whoever is signed in now, stored with every answer.
  String? get _savedBy => ref.read(signedInWorkerProvider)?.id;

  @override
  Future<VisitState> build() async {
    final form = await ref.watch(visitFormProvider.future);
    var visit = await _repo.visit(visitId);
    if (visit == null) throw VisitNotFound(visitId);

    final values = <String, String?>{...await _repo.answers(visitId)};
    final registration = form.registrationStep;
    if (visit.studyId == null && registration != null && visit.currentStep > registration) {
      final studyId = await _repo.assignStudyId(visitId, cohort: _cohort(form, values));
      visit = visit.copyWith(studyId: Value(studyId));
    }
    if (visit.studyId case final studyId?) values.addAll(await _repo.identifiers(studyId));

    final logic = FormLogic(form);
    final current = visit.currentStep.clamp(0, form.steps.length - 1);
    if (!logic.stepVisibility(values)[current]) {
      final shown = logic.nextShownStep(current, values) ?? logic.previousShownStep(current, values) ?? 0;
      await _repo.setCurrentStep(visitId, shown);
      visit = visit.copyWith(currentStep: shown);
    }

    final audio = ref.read(audioRepositoryProvider);
    final xray = ref.read(xrayRepositoryProvider);
    final attempts = await audio.forVisit(visitId);
    final xrays = await xray.forVisit(visitId);
    final subs = [
      audio.watchForVisit(visitId).listen((rows) {
        if (state.hasValue) state = AsyncData(_s.copyWith(attempts: rows));
      }),
      xray.watchForVisit(visitId).listen((rows) {
        if (state.hasValue) state = AsyncData(_s.copyWith(xrays: rows));
      }),
    ];
    ref.onDispose(() {
      for (final s in subs) {
        unawaited(s.cancel());
      }
    });

    return VisitState(form: form, logic: logic, visit: visit, values: values, attempts: attempts, xrays: xrays);
  }

  /// Called on every change. [invalid] means the box holds something not allowed; the stored value is cleared.
  Future<void> answer(Question q, String? value, {bool invalid = false}) {
    final s = _s;
    if (s.completed) return Future.value();
    final values = {...s.values, q.key: value};
    final derived = {
      for (final e in s.logic.derived(s.values, values).entries)
        if (values[e.key] != e.value) e.key: e.value,
    };
    values.addAll(derived);
    final invalidKeys = {...s.invalid};
    invalid ? invalidKeys.add(q.key) : invalidKeys.remove(q.key);
    state = AsyncData(s.copyWith(values: values, invalid: invalidKeys));

    final studyId = s.visit.studyId;
    return _enqueue(() async {
      await _store(q, value, s.form.version);
      for (final e in derived.entries) {
        await _repo.saveAnswer(visitId: visitId, key: e.key, value: e.value, formVersion: s.form.version, savedBy: _savedBy);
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

  /// Moves on if everything needed is done: to the review screen when the worker came from
  /// there, otherwise to the next shown step. Leaving the registration step saves the identifiers
  /// and makes the study ID, unless the hospital ID is already used.
  Future<NextOutcome> next() async {
    final s = _s;
    if (!s.canProceed || s.currentStep.kind == StepKind.review) return const NextBlocked();

    final step = s.step;
    final skipped = s.logic.unansweredOptional(step, s.values);
    final values = {...s.values, for (final q in skipped) q.key: AnswerCodes.notAnswered};
    final consentQuestion = s.currentStep.questions.where((q) => q.role == QuestionRoles.consentObtained).firstOrNull;
    final review = s.reviewStep;
    final newStep = s.returnToReview && review != null ? review : s.logic.nextShownStep(step, values);
    if (newStep == null) return const NextBlocked();
    final registration = s.form.registrationStep;
    final registering = step == registration;
    final assignId = !registering && s.visit.studyId == null && registration != null && newStep > registration;
    final identifiers = {
      if (registering)
        for (final q in s.currentStep.questions)
          if (q.store == AnswerStore.identifiers && !q.isRetired) q.key: values[q.key],
    };

    var visit = s.visit;
    String? duplicate;
    final ok = await _enqueue(() async {
      for (final q in skipped) {
        await _repo.saveAnswer(
          visitId: visitId,
          key: q.key,
          value: AnswerCodes.notAnswered,
          formVersion: s.form.version,
          savedBy: _savedBy,
        );
      }
      if (consentQuestion != null && values[consentQuestion.key] == consentQuestion.mustEqual) {
        await _repo.recordConsent(visitId: visitId, formVersion: s.form.version, operatorId: _savedBy ?? visit.operatorId);
      }
      if (registering) {
        try {
          final studyId = await _repo.register(
            visitId,
            identifiers: identifiers,
            uniqueKey: s.form.questionWithRole(QuestionRoles.hospitalId)?.key,
            cohort: _cohort(s.form, values),
          );
          visit = visit.copyWith(studyId: Value(studyId));
        } on AlreadyRegistered catch (e) {
          duplicate = e.studyId;
          return;
        }
      }
      if (assignId) {
        final studyId = await _repo.assignStudyId(visitId, cohort: _cohort(s.form, values));
        visit = visit.copyWith(studyId: Value(studyId));
      }
      await _repo.setCurrentStep(visitId, newStep);
    });
    if (!ok || !ref.mounted) return const NextBlocked();
    if (duplicate case final studyId?) return NextAlreadyRegistered(studyId);
    state = AsyncData(
      _s.copyWith(visit: visit.copyWith(currentStep: newStep), values: values, returnToReview: newStep != review && s.returnToReview),
    );
    return const NextMoved();
  }

  /// Goes back one shown step. Returns false on the first step (the screen then leaves the visit).
  Future<bool> back() async {
    final s = _s;
    if (s.completed) return false;
    final newStep = s.logic.previousShownStep(s.step, s.values);
    if (newStep == null) return false;
    state = AsyncData(s.copyWith(visit: s.visit.copyWith(currentStep: newStep), returnToReview: false));
    await _enqueue(() => _repo.setCurrentStep(visitId, newStep));
    return true;
  }

  /// "Edit" on the review screen: opens [index]; Next then returns to the review.
  Future<void> editStep(int index) async {
    final s = _s;
    if (s.completed) return;
    state = AsyncData(s.copyWith(visit: s.visit.copyWith(currentStep: index), returnToReview: true));
    await _enqueue(() => _repo.setCurrentStep(visitId, index));
  }

  /// Finishes and locks the visit. Returns false if something is still missing. An answer whose
  /// save failed earlier is saved again first, so what is locked is what the screen showed.
  Future<bool> finish() async {
    final s = _s;
    final finishStep = s.form.stepOfKind(StepKind.finish);
    if (s.completed || finishStep == null || s.incompleteSteps.isNotEmpty) return false;
    final ok = await _enqueue(() async {
      final stored = await _repo.answers(visitId);
      for (final q in s.form.questions.values) {
        if (q.store != AnswerStore.answers || stored[q.key] == s.values[q.key]) continue;
        await _store(q, s.values[q.key], s.form.version);
      }
      await _repo.completeVisit(visitId, finishStep: finishStep);
    });
    if (!ok || !ref.mounted) return false;
    final visit = await _repo.visit(visitId);
    if (visit != null && ref.mounted) state = AsyncData(_s.copyWith(visit: visit, returnToReview: false));
    return true;
  }

  /// Ends the visit early because [q] has an answer that stops it (e.g. consent = No).
  Future<void> endVisit(Question q) async {
    final reason = '${q.key}=${_s.values[q.key]}';
    await _enqueue(() => _repo.endVisit(visitId, reason));
  }

  /// The patient is already in the study as [studyId]: this visit is ended and kept, without a study ID.
  Future<void> endAsAlreadyRegistered(String studyId) =>
      _enqueue(() => _repo.endVisit(visitId, '${VisitEndReasons.alreadyRegistered}=$studyId'));

  /// Waits for all saves to finish (used before leaving the screen).
  Future<void> flush() => _queue;

  /// Re-reads the saved answers, e.g. after an amendment.
  Future<void> reload() async {
    final visit = await _repo.visit(visitId);
    if (visit == null) return;
    final values = <String, String?>{...await _repo.answers(visitId)};
    if (visit.studyId case final studyId?) values.addAll(await _repo.identifiers(studyId));
    if (ref.mounted && state.hasValue) state = AsyncData(_s.copyWith(visit: visit, values: values));
  }

  void dismissSaveError() => state = AsyncData(_s.copyWith(saveFailed: false));

  /// Identifiers are held on screen and saved by Next, after the duplicate check.
  Future<void> _store(Question q, String? value, String formVersion) {
    if (q.store == AnswerStore.identifiers) return Future.value();
    return _repo.saveAnswer(visitId: visitId, key: q.key, value: value, formVersion: formVersion, savedBy: _savedBy);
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
