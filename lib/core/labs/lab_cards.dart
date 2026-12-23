import '../db/app_database.dart';
import '../db/lab_repository.dart';
import '../forms/form_definition.dart';

enum LabCardStatus { waiting, entered, notDone }

/// One test on a participant's lab screen.
class LabCard {
  const LabCard({
    required this.testCode,
    required this.status,
    this.choice,
    this.entries = const [],
    this.planned = false,
    this.added,
    this.xrayValues,
  });

  /// The test's code, as in the visit's tests question (e.g. `cbnaat`, `chest_xray`).
  final String testCode;
  final LabCardStatus status;

  /// The test's name and icon (from the visit's tests question, or the lab form's test types).
  final Choice? choice;

  /// Lab entries in use for this test, oldest first. Empty for the chest X-ray.
  final List<LabResultRow> entries;

  /// Chosen in the visit.
  final bool planned;

  /// Added later on the lab screen (not set aside).
  final AddedTestRow? added;

  /// Chest X-ray: the reading's answers (null for lab tests).
  final Map<String, String?>? xrayValues;

  bool get isXray => xrayValues != null;
  LabResultRow? get latest => entries.lastOrNull;
}

enum LabWarningKind {
  /// A test is positive, but the final diagnosis is "Not TB".
  positiveButNotTb,

  /// The final diagnosis is "Confirmed TB", but no test is positive.
  confirmedWithoutPositive,

  /// Some tests are still waiting for their report.
  testsWaiting,
}

class LabWarning {
  const LabWarning(this.kind, [this.cards = const []]);

  final LabWarningKind kind;

  /// [LabWarningKind.testsWaiting]: the tests concerned.
  final List<LabCard> cards;
}

/// A participant's test cards and the warnings to show. Warnings never block saving.
class LabOverview {
  const LabOverview({required this.cards, required this.warnings});

  final List<LabCard> cards;
  final List<LabWarning> warnings;

  List<LabCard> get waiting => [
    for (final c in cards)
      if (c.status == LabCardStatus.waiting) c,
  ];
}

/// Builds the cards from the tests chosen in the visit, the tests added later, and any test
/// type that already has an entry (e.g. entries made before Stage 7), in the form's order.
class LabCards {
  LabCards({required this.labForm, this.visitForm});

  final FormDefinition labForm;
  final FormDefinition? visitForm;

  Question? get _testsQuestion => visitForm?.questionWithRole(QuestionRoles.testsPlanned);
  Question? get _typeQuestion => labForm.questionWithRole(QuestionRoles.labTestType);
  Question? get _finalQuestion => labForm.questionWithRole(QuestionRoles.finalClassification);

  List<Question> get _resultQuestions => [
    for (final step in labForm.steps)
      if (step.role == StepRoles.labTest)
        for (final q in step.questions)
          if (q.role == QuestionRoles.result) q,
  ];

  /// The step entered from the chest X-ray card (the step with a `testCode`).
  FormStep? get xrayStep => labForm.steps.where((s) => s.testCode != null && s.role != StepRoles.labTest).firstOrNull;

  String? get xrayCode => xrayStep?.testCode;

  Question? get _xrayResult => xrayStep?.questions.where((q) => q.role == QuestionRoles.result).firstOrNull;

  /// The card a lab entry belongs to: its test type, or the offered type an old code now belongs with.
  String? cardCodeOf(Map<String, String?> values) {
    final q = _typeQuestion;
    if (q == null) return null;
    final code = values[q.key];
    return q.choice(code)?.sameAs ?? code;
  }

  /// The result answer of a lab entry and its choice.
  (Question, Choice?)? resultOf(Map<String, String?> values) {
    for (final q in _resultQuestions) {
      final value = values[q.key];
      if (value != null && value.isNotEmpty) return (q, q.choice(value));
    }
    return null;
  }

  LabCardStatus entryStatus(Map<String, String?> values) {
    final result = resultOf(values);
    final choice = result?.$2;
    if (choice == null || choice.waiting) return LabCardStatus.waiting;
    return choice.notDone ? LabCardStatus.notDone : LabCardStatus.entered;
  }

  /// The test's name and icon.
  Choice? testChoice(String code) => _testsQuestion?.choice(code) ?? _typeQuestion?.choice(code);

  /// Tests that can be added on the lab screen: every test in the form, not only the site's.
  List<Choice> addableTests(Iterable<String> onScreen) => [
    for (final c in _testsQuestion?.activeChoices ?? const <Choice>[])
      if (!c.exclusive && !onScreen.contains(c.value) && _knows(c.value)) c,
  ];

  bool _knows(String code) => code == xrayCode || (_typeQuestion?.activeChoices.any((c) => c.value == code) ?? false);

  LabOverview build({
    String? planned,
    List<AddedTestRow> added = const [],
    List<LabResultRow> tests = const [],
    Map<String, String?> classification = const {},
  }) {
    final plannedCodes = {
      for (final code in splitCodes(planned))
        if (!(_testsQuestion?.choice(code)?.exclusive ?? false)) code,
    };
    final addedByCode = <String, AddedTestRow>{
      for (final a in added.reversed)
        if (a.status == LabStatus.kept) a.testCode: a,
    };
    final entries = <String, List<LabResultRow>>{};
    for (final t in tests) {
      if (t.status != LabStatus.kept) continue;
      final code = cardCodeOf(decodeAnswers(t.answers));
      if (code != null) (entries[code] ??= []).add(t);
    }

    final xray = xrayCode;
    final xrayQ = _xrayResult;
    final xrayValue = xrayQ == null ? null : classification[xrayQ.key];
    final codes = {...plannedCodes, ...addedByCode.keys, ...entries.keys, if (xray != null && xrayValue != null) xray};
    final order = [
      for (final c in _testsQuestion?.choices ?? const <Choice>[]) c.value,
      for (final c in _typeQuestion?.choices ?? const <Choice>[]) c.value,
    ];
    final sorted = [
      for (final code in order)
        if (codes.remove(code)) code,
      ...codes,
    ];

    final cards = <LabCard>[];
    for (final code in sorted) {
      if (code == xray) {
        if (xrayQ == null) continue;
        final choice = xrayQ.choice(xrayValue);
        cards.add(
          LabCard(
            testCode: code,
            choice: testChoice(code),
            planned: plannedCodes.contains(code),
            added: addedByCode[code],
            xrayValues: {for (final q in xrayStep!.questions) q.key: classification[q.key]},
            status: choice == null || xrayValue == null
                ? LabCardStatus.waiting
                : (choice.notDone ? LabCardStatus.notDone : LabCardStatus.entered),
          ),
        );
        continue;
      }
      if (!_knows(code) && entries[code] == null) continue;
      final list = (entries[code] ?? const <LabResultRow>[]).toList()
        ..sort((a, b) => a.testNumber.compareTo(b.testNumber));
      cards.add(
        LabCard(
          testCode: code,
          choice: testChoice(code),
          planned: plannedCodes.contains(code),
          added: addedByCode[code],
          entries: list,
          status: list.isEmpty ? LabCardStatus.waiting : entryStatus(decodeAnswers(list.last.answers)),
        ),
      );
    }

    final positive = tests.any(
      (t) => t.status == LabStatus.kept && (resultOf(decodeAnswers(t.answers))?.$2?.tbPositive ?? false),
    );
    final finalQ = _finalQuestion;
    final finalChoice = finalQ?.choice(classification[finalQ.key]);
    final waiting = [
      for (final c in cards)
        if (c.status == LabCardStatus.waiting) c,
    ];
    return LabOverview(
      cards: cards,
      warnings: [
        if (positive && (finalChoice?.notTb ?? false)) const LabWarning(LabWarningKind.positiveButNotTb),
        if (!positive && (finalChoice?.confirmedTb ?? false)) const LabWarning(LabWarningKind.confirmedWithoutPositive),
        if (waiting.isNotEmpty) LabWarning(LabWarningKind.testsWaiting, waiting),
      ],
    );
  }

  /// The overview for one participant on the lab list.
  LabOverview of(FollowUpSummary f) => build(
    planned: f.planned,
    added: f.added,
    tests: f.tests,
    classification: f.classification == null ? const {} : decodeAnswers(f.classification!.answers),
  );
}
