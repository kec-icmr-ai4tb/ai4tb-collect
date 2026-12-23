import 'form_definition.dart';

enum InputProblem { notANumber, tooManyDecimals, belowMin, aboveMax, badFormat, tooLong }

/// The result of checking what the worker typed into a number or text box.
class InputCheck {
  const InputCheck.empty() : value = null, problem = null;
  const InputCheck.ok(String this.value) : problem = null;
  const InputCheck.bad(InputProblem this.problem) : value = null;

  /// The value to store (cleaned up), or null if the box is empty or the entry is not allowed.
  final String? value;
  final InputProblem? problem;
}

class StepStatus {
  const StepStatus({
    required this.missing,
    required this.invalid,
    required this.unusual,
    required this.blockedBy,
  });

  final List<Question> missing;
  final List<Question> invalid;
  final List<Question> unusual;

  /// A question whose answer stops the visit going further (e.g. consent = No).
  final Question? blockedBy;

  bool get canProceed => missing.isEmpty && invalid.isEmpty && blockedBy == null;
}

bool isAnswered(String? value) => value != null && value.isNotEmpty && value != AnswerCodes.notAnswered;

String formatNumber(num value) {
  final text = value.toString();
  return text.endsWith('.0') ? text.substring(0, text.length - 2) : text;
}

class FormLogic {
  FormLogic(this.form, {DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  final FormDefinition form;
  final DateTime Function() _clock;

  /// Which questions are shown, given the current answers. A question is hidden if its
  /// show-if rule fails, if the rule depends on a question that is itself hidden,
  /// or if its whole step is skipped. Retired questions are hidden too, unless
  /// [historical] (used to read entries saved while they were still asked).
  Map<String, bool> visibility(Map<String, String?> values, {bool historical = false}) =>
      _visibility(values, historical).questions;

  /// Which steps are shown (false = skipped, e.g. the cough step without audio consent).
  List<bool> stepVisibility(Map<String, String?> values) => _visibility(values, false).steps;

  ({Map<String, bool> questions, List<bool> steps}) _visibility(Map<String, String?> values, bool historical) {
    final shownValues = <String, String?>{};
    final visible = <String, bool>{};
    final steps = <bool>[];
    for (final step in form.steps) {
      final stepShown = step.showIf?.matches(shownValues) ?? true;
      steps.add(stepShown);
      for (final q in step.questions) {
        final show = stepShown && (historical || !q.isRetired) && (q.showIf?.matches(shownValues) ?? true);
        visible[q.key] = show;
        if (show) shownValues[q.key] = values[q.key];
      }
    }
    return (questions: visible, steps: steps);
  }

  /// The next shown step after [from], or null if there is none.
  int? nextShownStep(int from, Map<String, String?> values) {
    final steps = stepVisibility(values);
    for (var i = from + 1; i < steps.length; i++) {
      if (steps[i]) return i;
    }
    return null;
  }

  int? previousShownStep(int from, Map<String, String?> values) {
    final steps = stepVisibility(values);
    for (var i = from - 1; i >= 0; i--) {
      if (steps[i]) return i;
    }
    return null;
  }

  DateTime today() {
    final now = _clock();
    return DateTime(now.year, now.month, now.day);
  }

  num? minFor(Question q) => q.min;

  num? maxFor(Question q) => q.type == QuestionType.year ? (q.max ?? _clock().year) : q.max;

  InputCheck checkInput(Question q, String raw) {
    final text = raw.trim();
    if (text.isEmpty) return const InputCheck.empty();
    return switch (q.type) {
      QuestionType.number || QuestionType.year => _checkNumber(q, text),
      QuestionType.text => _checkText(q, text),
      _ => InputCheck.ok(text),
    };
  }

  InputCheck _checkNumber(Question q, String text) {
    final match = RegExp(r'^\d+(?:\.(\d+))?$').firstMatch(text);
    if (match == null) return const InputCheck.bad(InputProblem.notANumber);
    final fraction = match.group(1)?.replaceFirst(RegExp(r'0+$'), '');
    if (fraction != null && fraction.length > q.decimals) return const InputCheck.bad(InputProblem.tooManyDecimals);
    final value = num.parse(text);
    final min = minFor(q);
    final max = maxFor(q);
    if (min != null && value < min) return const InputCheck.bad(InputProblem.belowMin);
    if (max != null && value > max) return const InputCheck.bad(InputProblem.aboveMax);
    return InputCheck.ok(_canonical(value, q.decimals));
  }

  InputCheck _checkText(Question q, String raw) {
    final text = q.upperCase ? raw.toUpperCase() : raw;
    if (q.maxLength != null && text.length > q.maxLength!) return const InputCheck.bad(InputProblem.tooLong);
    if (q.pattern != null && !q.pattern!.hasMatch(text)) return const InputCheck.bad(InputProblem.badFormat);
    return InputCheck.ok(text);
  }

  /// Possible but unusual ("Are you sure? 250 kg").
  bool isUnusual(Question q, String? value) {
    if (!isAnswered(value)) return false;
    if (q.type == QuestionType.date) {
      final date = DateTime.tryParse(value!);
      return date != null && q.softMaxDaysAgo != null && today().difference(date).inDays > q.softMaxDaysAgo!;
    }
    if (!q.type.isNumeric) return false;
    final n = num.tryParse(value!);
    if (n == null) return false;
    return (q.softMin != null && n < q.softMin!) || (q.softMax != null && n > q.softMax!);
  }

  /// Values for the automatically calculated questions (e.g. BMI), or null when an input is missing.
  Map<String, String?> computed(Map<String, String?> values) => {
    for (final q in form.questions.values)
      if (q.type == QuestionType.computed) q.key: _compute(q, values),
  };

  String? _compute(Question q, Map<String, String?> values) {
    num? input(String name) {
      final key = q.inputs[name];
      return key == null ? null : num.tryParse(values[key] ?? '');
    }

    switch (q.formula) {
      case 'bmi':
        final weight = input('weightKg');
        final height = input('heightCm');
        if (weight == null || height == null || height <= 0) return null;
        final metres = height / 100;
        return _canonical(weight / (metres * metres), q.decimals);
    }
    return null;
  }

  /// [savedWith]: for a finished entry, the form version it was saved with. Questions
  /// that version did not ask are then not counted as missing.
  StepStatus stepStatus(int stepIndex, Map<String, String?> values, {Set<String> invalid = const {}, String? savedWith}) {
    final visible = visibility(values);
    final missing = <Question>[];
    final bad = <Question>[];
    final unusual = <Question>[];
    Question? blockedBy;
    for (final q in form.steps[stepIndex].questions) {
      if (visible[q.key] != true) continue;
      final value = values[q.key];
      if (invalid.contains(q.key)) {
        bad.add(q);
      } else if (q.required &&
          q.type != QuestionType.computed &&
          !isAnswered(value) &&
          !(savedWith != null && q.notAskedIn(savedWith))) {
        missing.add(q);
      }
      if (q.mustEqual != null && isAnswered(value) && value != q.mustEqual) blockedBy ??= q;
      if (isUnusual(q, value)) unusual.add(q);
    }
    return StepStatus(missing: missing, invalid: bad, unusual: unusual, blockedBy: blockedBy);
  }

  /// Visible optional questions on the step that were left empty. These are stored as `not_answered`.
  List<Question> unansweredOptional(int stepIndex, Map<String, String?> values) {
    final visible = visibility(values);
    return [
      for (final q in form.steps[stepIndex].questions)
        if (visible[q.key] == true &&
            !q.required &&
            q.type != QuestionType.computed &&
            q.store == AnswerStore.answers &&
            values[q.key] == null)
          q,
    ];
  }

  /// The choices to offer for [q] now: not retired, their own show-if matching, and (for a
  /// multi-choice question) within [allowed] when given. An exclusive choice is always offered.
  List<Choice> offeredChoices(Question q, Map<String, String?> values, {Set<String>? allowed}) => [
    for (final c in q.activeChoices)
      if ((c.showIf?.matches(values) ?? true) && (allowed == null || c.exclusive || allowed.contains(c.value))) c,
  ];

  /// The value a new entry starts with (e.g. today's date, or a pre-selected sample type).
  String? initialValue(Question q) => switch (q.defaultValue) {
    null => null,
    'today' when q.type == QuestionType.date => dateCode(today()),
    final code => code,
  };

  /// A multi-choice answer after [code] is ticked or unticked, codes in form order.
  /// Ticking an exclusive choice clears the others; ticking another clears the exclusive one.
  String? toggle(Question q, String? current, String code) {
    final chosen = splitCodes(current).toSet();
    final exclusive = {for (final c in q.choices) if (c.exclusive) c.value};
    if (chosen.contains(code)) {
      chosen.remove(code);
    } else if (exclusive.contains(code)) {
      chosen
        ..clear()
        ..add(code);
    } else {
      chosen
        ..removeAll(exclusive)
        ..add(code);
    }
    final ordered = [for (final c in q.choices) if (chosen.contains(c.value)) c.value];
    return ordered.isEmpty ? null : ordered.join(AnswerCodes.listSeparator);
  }

  /// What the export writes for a visit answer. [shown] comes from [visibility] with
  /// `historical: true`; [savedWith] is the form version the visit was saved with.
  static String visitExportValue(Question q, String? value, {required bool shown, required String savedWith}) {
    if (!shown) return AnswerCodes.notApplicable;
    if (value != null && value.isNotEmpty) return value;
    return q.notAskedIn(savedWith) ? AnswerCodes.notAsked : AnswerCodes.notAnswered;
  }

  /// What the export writes for a lab answer. A lab entry only ever stores answers that
  /// were on screen, so a stored answer is always exported, even if a later form version
  /// would no longer ask it.
  static String labExportValue(Question q, String? value, {required bool shown, required String savedWith}) {
    if (value != null && value.isNotEmpty) return value;
    if (q.notAskedIn(savedWith)) return AnswerCodes.notAsked;
    return shown ? AnswerCodes.notAnswered : AnswerCodes.notApplicable;
  }

  static String dateCode(DateTime d) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${d.year}-${two(d.month)}-${two(d.day)}';
  }

  static String _canonical(num value, int decimals) {
    if (decimals == 0) return value.round().toString();
    var text = value.toStringAsFixed(decimals);
    if (text.contains('.')) text = text.replaceFirst(RegExp(r'\.?0+$'), '');
    return text;
  }
}
