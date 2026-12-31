import 'dart:convert';

import 'show_if.dart';

/// Stored codes shared by every question, kept distinct from real answers.
abstract final class AnswerCodes {
  static const yes = 'yes';
  static const no = 'no';
  static const dontKnow = 'dont_know';
  static const notAnswered = 'not_answered';
  static const notApplicable = 'not_applicable';

  /// Export only: the question was not in the form version the entry was saved with.
  static const notAsked = 'not_asked';

  static const reserved = {notAnswered, notApplicable, notAsked};

  /// Separates the codes of a multi-choice answer, e.g. `cbnaat;afb_smear`.
  static const listSeparator = ';';
}

/// Orders form versions such as `1.3.0-draft` by their numbers (the text after `-` is ignored).
int compareFormVersions(String a, String b) {
  List<int> parts(String v) => [for (final p in v.split('-').first.split('.')) int.tryParse(p) ?? 0];
  final x = parts(a);
  final y = parts(b);
  for (var i = 0; i < x.length || i < y.length; i++) {
    final d = (i < x.length ? x[i] : 0) - (i < y.length ? y[i] : 0);
    if (d != 0) return d.sign;
  }
  return 0;
}

bool isFormVersion(String v) => RegExp(r'^\d+(\.\d+)*(-[A-Za-z0-9.]+)?$').hasMatch(v);

/// The codes of a multi-choice answer (empty for no answer).
List<String> splitCodes(String? value) => value == null || value.isEmpty || AnswerCodes.reserved.contains(value)
    ? const []
    : value.split(AnswerCodes.listSeparator);

class LocalizedText {
  const LocalizedText({required this.en, required this.ta});

  factory LocalizedText.fromJson(Object? json, String where) {
    if (json is Map && json['en'] is String && json['ta'] is String) {
      final en = (json['en'] as String).trim();
      final ta = (json['ta'] as String).trim();
      if (en.isNotEmpty && ta.isNotEmpty) return LocalizedText(en: en, ta: ta);
    }
    throw FormatException('$where needs non-empty "en" and "ta" text');
  }

  final String en;
  final String ta;

  String of(String languageCode) => languageCode == 'ta' ? ta : en;
}

enum QuestionType {
  singleChoice('single_choice'),
  multiChoice('multi_choice'),
  yesNo('yes_no'),
  yesNoDontKnow('yes_no_dk'),
  number('number'),
  year('year'),
  text('text'),
  date('date'),
  computed('computed');

  const QuestionType(this.jsonName);

  final String jsonName;

  /// The answer is one or more codes from the question's choices.
  bool get isChoice => this == singleChoice || this == multiChoice || this == yesNo || this == yesNoDontKnow;
  bool get isNumeric => this == number || this == year || this == computed;
}

/// Where an answer is saved. Identifiers go to the protected table only.
enum AnswerStore { answers, identifiers }

enum TextKeyboard { text, phone }

/// A label used instead of the choice's own when an earlier answer matches.
class ConditionalLabel {
  const ConditionalLabel(this.when, this.label);

  final ShowIf when;
  final LocalizedText label;
}

class Choice {
  const Choice(
    this.value,
    this.label, {
    this.icon,
    this.exclusive = false,
    this.retired,
    this.showIf,
    this.labelIf = const [],
    this.group,
    this.tbPositive = false,
    this.notDone = false,
    this.waiting = false,
    this.sameAs,
    this.notTb = false,
    this.confirmedTb = false,
    this.folder,
  });

  final String value;

  /// Name of a picture-card icon from the app's icon catalogue (lib/core/ui/app_icons.dart).
  final String? icon;

  /// Null for the built-in Yes / No / Don't know choices, whose text comes from the translation files.
  final LocalizedText? label;

  /// Multi-choice: picking this clears the others (e.g. "None of these yet").
  final bool exclusive;

  /// The form version from which this choice is no longer offered. Kept to show and export old answers.
  final String? retired;

  /// Offered only when this rule matches the earlier answers.
  final ShowIf? showIf;

  /// Other wording for the same code, depending on an earlier answer (first match wins).
  final List<ConditionalLabel> labelIf;

  /// Shown under one button with the other choices of the same group (see [ChoiceGroup]).
  final String? group;

  /// Lab form: this result counts as positive for TB in the consistency warnings.
  final bool tbPositive;

  /// Lab form: "test not done / sample rejected". Shown as its own button; it closes the test's card.
  final bool notDone;

  /// Lab form: an old "result not ready yet" answer. The test's card still says "Waiting for report".
  final bool waiting;

  /// A retired code that now belongs with this offered code (e.g. an old ZN smear on the AFB smear card).
  final String? sameAs;

  /// Final classification "Not TB": a positive test then shows a warning.
  final bool notTb;

  /// Final classification "Confirmed TB": no positive test then shows a warning.
  final bool confirmedTb;

  /// Study group: the category folder of the dataset that holds these participants, e.g. `confirmed_tb`.
  final String? folder;

  bool get isRetired => retired != null;

  /// The wording for this code, given the other answers of the entry.
  LocalizedText? labelFor(Map<String, String?> values) {
    for (final l in labelIf) {
      if (l.when.matches(values)) return l.label;
    }
    return label;
  }
}

/// Several choices behind one button: tapping it opens a second row to pick from,
/// e.g. culture "Positive" → TB (MTB) / NTM / Not written. Only the second pick is stored.
class ChoiceGroup {
  const ChoiceGroup({required this.key, required this.label, required this.prompt, this.icon});

  final String key;
  final LocalizedText label;

  /// The question shown above the second row.
  final LocalizedText prompt;
  final String? icon;
}

/// "Never smoked" means "No" to "Smoked in the last 7 days?".
class ImpliedAnswer {
  const ImpliedAnswer(this.rule, this.value);

  final ShowIf rule;
  final String value;
}

/// Answers that contradict each other. Pointed out, never blocking: both may be right.
class FormCheck {
  const FormCheck({required this.key, required this.message, this.rule, this.beforeBirth});

  final String key;
  final LocalizedText message;
  final ShowIf? rule;

  /// A year question whose answer lies before the birth year that follows from the age question.
  final ({String year, String age})? beforeBirth;

  Set<String> get fields => {...?rule?.fields, if (beforeBirth case final b?) ...{b.year, b.age}};
}

class Question {
  const Question({
    required this.key,
    required this.type,
    required this.label,
    required this.stepIndex,
    this.hint,
    this.required = false,
    this.choices = const [],
    this.unit,
    this.decimals = 0,
    this.min,
    this.max,
    this.softMin,
    this.softMax,
    this.maxLength,
    this.keyboard = TextKeyboard.text,
    this.pattern,
    this.showIf,
    this.showIfFrom,
    this.implied,
    this.store = AnswerStore.answers,
    this.role,
    this.mustEqual,
    this.blockMessage,
    this.formula,
    this.inputs = const {},
    this.minDate,
    this.softMaxDaysAgo,
    this.icon,
    this.addedIn,
    this.requiredFrom,
    this.retired,
    this.confirmTwice = false,
    this.upperCase = false,
    this.defaultValue,
    this.siteDefaults = const {},
    this.labelBySite = const {},
    this.groups = const {},
  });

  final String key;
  final QuestionType type;

  /// Icon name from the app's icon catalogue, shown on the question card.
  final String? icon;
  final LocalizedText label;
  final int stepIndex;
  final LocalizedText? hint;
  final bool required;
  final List<Choice> choices;
  final LocalizedText? unit;
  final int decimals;
  final num? min;
  final num? max;
  final num? softMin;
  final num? softMax;
  final int? maxLength;
  final TextKeyboard keyboard;
  final RegExp? pattern;
  final ShowIf? showIf;

  /// The form version that added [showIf]; the question was always asked before.
  final String? showIfFrom;

  /// When another answer already settles this one, it is saved without asking.
  final ImpliedAnswer? implied;
  final AnswerStore store;

  /// Tells the app this answer has a special use, e.g. `cohort` or `consent_obtained`.
  final String? role;

  /// The answer needed to continue past this question (e.g. consent must be "yes").
  final String? mustEqual;
  final LocalizedText? blockMessage;
  final String? formula;
  final Map<String, String> inputs;

  /// Dates: the earliest allowed date. The latest is always today.
  final DateTime? minDate;

  /// Dates: older than this many days asks "Are you sure?".
  final int? softMaxDaysAgo;

  /// The form version this question first appeared in. Older entries export `not_asked`.
  final String? addedIn;

  /// The form version that made this question required; it was optional before.
  final String? requiredFrom;

  /// The form version from which this question is no longer asked. Old answers are kept.
  final String? retired;

  /// Text: typed twice, and used only when both entries match.
  final bool confirmTwice;

  /// Text: trimmed and stored in capitals.
  final bool upperCase;

  /// Filled in when a new entry starts: a choice code, or `today` for a date.
  final String? defaultValue;

  /// Multi-choice: the choices each site offers until the admin chooses (site code → codes).
  final Map<String, List<String>> siteDefaults;

  /// The label to use at a site instead of [label].
  final Map<String, LocalizedText> labelBySite;

  /// Single choice: groups of choices behind one button, by group key.
  final Map<String, ChoiceGroup> groups;

  bool get isRetired => retired != null;

  /// Choices still offered for new answers.
  List<Choice> get activeChoices => [
    for (final c in choices)
      if (!c.isRetired) c,
  ];

  Choice? choice(String? code) => choices.where((c) => c.value == code).firstOrNull;

  LocalizedText labelAt(String? site) => labelBySite[site] ?? label;

  /// True when an entry saved with form [version] was never asked this question.
  bool notAskedIn(String version) =>
      (addedIn != null && compareFormVersions(version, addedIn!) < 0) ||
      (retired != null && compareFormVersions(version, retired!) >= 0);

  /// True when an entry saved with form [version] had to answer this question.
  bool requiredIn(String version) =>
      required &&
      !notAskedIn(version) &&
      (requiredFrom == null || compareFormVersions(version, requiredFrom!) >= 0);

  /// False for an entry saved with a form [version] from before [showIf] was added.
  bool showIfAppliesIn(String? version) =>
      version == null || showIfFrom == null || compareFormVersions(version, showIfFrom!) >= 0;
}

/// Tells the app a step has a special job, e.g. `registration` (study ID is made here).
abstract final class StepRoles {
  static const registration = 'registration';

  /// Lab form: filled once per lab test. The other lab form steps are filled once per participant.
  static const labTest = 'lab_test';
}

abstract final class QuestionRoles {
  static const cohort = 'cohort';
  static const consentObtained = 'consent_obtained';

  /// Used by the dataset summary on the phone.
  static const age = 'age';
  static const sex = 'sex';

  /// "yes" allows the cough recordings to be stored and exported.
  static const consentAudio = 'consent_audio';

  /// Lab form: which test this is (shown as the test's name).
  static const labTestType = 'lab_test_type';

  /// Lab form: until this is answered, the participant's lab results are "pending".
  static const finalClassification = 'final_classification';

  /// X-ray step: "yes" means a file must be attached.
  static const xrayAvailable = 'xray_available';

  /// X-ray step: names the source codes of the stored files. No longer asked: every new file is a `digital_file`.
  static const xraySource = 'xray_source';

  /// Registration: the hospital's own patient ID (an identifier; unique per site).
  static const hospitalId = 'hospital_id';

  /// Visit: the tests the participant is having (multi-choice; the lab screen makes a card for each).
  static const testsPlanned = 'tests_planned';

  /// Lab form: the result of a lab test (decides the card's status).
  static const result = 'result';
}

/// What a step shows besides its questions.
enum StepKind {
  questions('questions'),
  cough('cough'),
  xray('xray'),
  review('review'),
  finish('finish');

  const StepKind(this.jsonName);

  final String jsonName;
}

/// Recording protocol for the cough step.
class CoughSettings {
  const CoughSettings({required this.ambientSeconds, required this.coughSeconds, required this.maxAttempts});

  final double ambientSeconds;
  final double coughSeconds;

  /// After this many cough attempts the worker may continue with a flagged recording.
  final int maxAttempts;
}

class FormStep {
  const FormStep({
    required this.key,
    required this.title,
    required this.questions,
    this.kind = StepKind.questions,
    this.role,
    this.showIf,
    this.skipMessage,
    this.cough,
    this.icon,
    this.testCode,
  });

  final String key;
  final LocalizedText title;

  /// Icon name from the app's icon catalogue, shown in the step progress row.
  final String? icon;
  final List<Question> questions;
  final StepKind kind;
  final String? role;

  /// The whole step is skipped when this rule fails (e.g. no consent to store audio).
  final ShowIf? showIf;

  /// Shown on the review screen when the step was skipped.
  final LocalizedText? skipMessage;
  final CoughSettings? cough;

  /// Lab form: the test (a code of the visit's tests question) this step records,
  /// e.g. the X-ray reading for `chest_xray`. Filled once per participant.
  final String? testCode;
}

class FormDefinition {
  FormDefinition({required this.formId, required this.version, required this.steps, this.checks = const []})
    : questions = {for (final s in steps) for (final q in s.questions) q.key: q};

  final String formId;
  final String version;
  final List<FormStep> steps;
  final Map<String, Question> questions;
  final List<FormCheck> checks;

  int? get registrationStep {
    final i = steps.indexWhere((s) => s.role == StepRoles.registration);
    return i < 0 ? null : i;
  }

  int? stepWithRole(String role) {
    final i = steps.indexWhere((s) => s.role == role);
    return i < 0 ? null : i;
  }

  int? stepOfKind(StepKind kind) {
    final i = steps.indexWhere((s) => s.kind == kind);
    return i < 0 ? null : i;
  }

  Question? questionWithRole(String role) {
    for (final q in questions.values) {
      if (q.role == role) return q;
    }
    return null;
  }

  int? stepWithTestCode(String code) {
    final i = steps.indexWhere((s) => s.testCode == code);
    return i < 0 ? null : i;
  }

  static FormDefinition parse(String source) => _Parser().form(jsonDecode(source));
}

const knownFormulas = {'bmi'};
const _keyPattern = r'^[a-z][a-z0-9_]*$';

class _Parser {
  final _seen = <String>{};
  final _types = <String, QuestionType>{};
  int? _registrationStep;

  void _checkIncludes(ShowIf? rule, String where) {
    for (final field in rule?.includesFields ?? const <String>{}) {
      if (_types[field] != QuestionType.multiChoice) {
        throw FormatException('$where: "includes" needs a multi_choice question, not "$field"');
      }
    }
  }

  void _checkNumbers(Iterable<String> fields, String where) {
    for (final field in fields) {
      if (!_types[field]!.isNumeric) throw FormatException('$where: "$field" must be a number question');
    }
  }

  void _checkRefs(ShowIf? rule, String key, String where) {
    for (final ref in rule?.fields ?? const <String>{}) {
      if (!_seen.contains(ref) || ref == key) throw FormatException('$where: showIf must refer to an earlier question, not "$ref"');
    }
    _checkIncludes(rule, where);
    _checkNumbers(rule?.numberFields ?? const {}, where);
  }

  static String? _version(Map<String, Object?> map, String field, String where) {
    final v = map[field];
    if (v == null) return null;
    if (v is String && isFormVersion(v)) return v;
    throw FormatException('$where: "$field" must be a form version like 1.3.0-draft');
  }

  FormDefinition form(Object? json) {
    final map = _map(json, 'form');
    final formId = _string(map, 'formId', 'form');
    final version = _string(map, 'version', 'form');
    final stepsJson = map['steps'];
    if (stepsJson is! List || stepsJson.isEmpty) throw const FormatException('form needs a non-empty "steps" list');
    final steps = [for (var i = 0; i < stepsJson.length; i++) _step(stepsJson[i], i)];
    _checkStepOrder(steps);
    return FormDefinition(formId: formId, version: version, steps: steps, checks: _checks(map['checks']));
  }

  List<FormCheck> _checks(Object? json) {
    if (json == null) return const [];
    if (json is! List) throw const FormatException('"checks" must be a list');
    final keys = <String>{};
    return [
      for (final (i, item) in json.indexed)
        () {
          final map = _map(item, 'check ${i + 1}');
          final key = _string(map, 'key', 'check ${i + 1}');
          final where = 'check "$key"';
          if (!keys.add(key)) throw FormatException('$where appears twice');
          final rule = map['if'] == null ? null : ShowIf.fromJson(map['if'], where);
          final birth = map['beforeBirth'] == null ? null : _map(map['beforeBirth'], where);
          if ((rule == null) == (birth == null)) throw FormatException('$where needs either "if" or "beforeBirth"');
          final check = FormCheck(
            key: key,
            message: LocalizedText.fromJson(map['message'], '$where message'),
            rule: rule,
            beforeBirth: birth == null ? null : (year: _string(birth, 'year', where), age: _string(birth, 'age', where)),
          );
          for (final field in check.fields) {
            if (!_seen.contains(field)) throw FormatException('$where: there is no question "$field"');
          }
          _checkNumbers({...?rule?.numberFields, if (birth != null) ...check.fields}, where);
          _checkIncludes(rule, where);
          return check;
        }(),
    ];
  }

  FormStep _step(Object? json, int index) {
    final map = _map(json, 'step ${index + 1}');
    final key = _key(map, 'step ${index + 1}');
    final where = 'step "$key"';
    final role = map['role'] as String?;
    if (role == StepRoles.registration) {
      if (_registrationStep != null) throw const FormatException('only one step can have role "registration"');
      _registrationStep = index;
    }

    final kindName = map['kind'] as String? ?? StepKind.questions.jsonName;
    final kind = StepKind.values.where((k) => k.jsonName == kindName).firstOrNull;
    if (kind == null) throw FormatException('$where has unknown kind "$kindName"');

    final showIf = map['showIf'] == null ? null : ShowIf.fromJson(map['showIf'], where);
    for (final ref in showIf?.fields ?? const <String>{}) {
      if (!_seen.contains(ref)) throw FormatException('$where: showIf must refer to a question in an earlier step, not "$ref"');
    }
    _checkIncludes(showIf, where);

    final questionsJson = map['questions'] ?? const <Object?>[];
    if (questionsJson is! List) throw FormatException('$where: "questions" must be a list');
    final noQuestions = kind == StepKind.review || kind == StepKind.finish;
    if (noQuestions && questionsJson.isNotEmpty) throw FormatException('$where (${kind.jsonName}) cannot have questions');
    if (!noQuestions && kind != StepKind.xray && questionsJson.isEmpty) {
      throw FormatException('$where needs a non-empty "questions" list');
    }

    final questions = [for (final q in questionsJson) _question(q, index)];
    if (kind == StepKind.xray) {
      for (final role in [QuestionRoles.xrayAvailable, QuestionRoles.xraySource]) {
        if (!questions.any((q) => q.role == role)) throw FormatException('$where needs a question with role "$role"');
      }
    }

    return FormStep(
      key: key,
      title: LocalizedText.fromJson(map['title'], '$where title'),
      kind: kind,
      role: role,
      showIf: showIf,
      skipMessage: map['skipMessage'] == null ? null : LocalizedText.fromJson(map['skipMessage'], '$where skipMessage'),
      cough: kind == StepKind.cough ? _coughSettings(map['settings'], where) : null,
      questions: questions,
      icon: _icon(map, where),
      testCode: map['testCode'] as String?,
    );
  }

  CoughSettings _coughSettings(Object? json, String where) {
    final map = _map(json, '$where settings');
    final ambient = map['ambientSeconds'];
    final cough = map['coughSeconds'];
    final attempts = map['maxAttempts'];
    if (ambient is! num || ambient <= 0 || cough is! num || cough <= 0 || attempts is! int || attempts < 1) {
      throw FormatException('$where settings need positive "ambientSeconds", "coughSeconds" and "maxAttempts"');
    }
    return CoughSettings(ambientSeconds: ambient.toDouble(), coughSeconds: cough.toDouble(), maxAttempts: attempts);
  }

  static void _checkStepOrder(List<FormStep> steps) {
    for (final kind in StepKind.values.where((k) => k != StepKind.questions)) {
      if (steps.where((s) => s.kind == kind).length > 1) throw FormatException('only one step can be "${kind.jsonName}"');
    }
    final finish = steps.indexWhere((s) => s.kind == StepKind.finish);
    final review = steps.indexWhere((s) => s.kind == StepKind.review);
    if (finish >= 0 && finish != steps.length - 1) throw const FormatException('the "finish" step must be last');
    if (finish >= 0 && review != finish - 1) throw const FormatException('the "review" step must come just before "finish"');
    if (finish < 0 && review >= 0) throw const FormatException('a "review" step needs a "finish" step after it');
    for (final i in [review, finish]) {
      if (i >= 0 && steps[i].showIf != null) throw const FormatException('review and finish steps cannot be skipped');
    }
  }

  Question _question(Object? json, int stepIndex) {
    final map = _map(json, 'question');
    final key = _key(map, 'question');
    final where = 'question "$key"';
    if (!_seen.add(key)) throw FormatException('$where appears twice');

    final typeName = _string(map, 'type', where);
    final type = QuestionType.values.where((t) => t.jsonName == typeName).firstOrNull;
    if (type == null) throw FormatException('$where has unknown type "$typeName"');

    final store = switch (map['store']) {
      null || 'answers' => AnswerStore.answers,
      'identifiers' => AnswerStore.identifiers,
      final other => throw FormatException('$where has unknown store "$other"'),
    };
    if (store == AnswerStore.identifiers && (_registrationStep == null || stepIndex < _registrationStep!)) {
      throw FormatException('$where stores an identifier before the study ID exists (registration step)');
    }

    final showIf = map['showIf'] == null ? null : ShowIf.fromJson(map['showIf'], where);
    _checkRefs(showIf, key, where);

    final groups = _groups(map['groups'], type, where);
    final choices = switch (type) {
      QuestionType.yesNo => const [Choice(AnswerCodes.yes, null), Choice(AnswerCodes.no, null)],
      QuestionType.yesNoDontKnow => const [
        Choice(AnswerCodes.yes, null),
        Choice(AnswerCodes.no, null),
        Choice(AnswerCodes.dontKnow, null),
      ],
      QuestionType.singleChoice || QuestionType.multiChoice => _choices(map['choices'], key, type, groups, where),
      _ => const <Choice>[],
    };
    _types[key] = type;

    final min = map['min'] as num?;
    final max = map['max'] as num?;
    final softMin = map['softMin'] as num?;
    final softMax = map['softMax'] as num?;
    if (type == QuestionType.number && (min == null || max == null)) {
      throw FormatException('$where needs "min" and "max"');
    }
    if (type == QuestionType.year && min == null) throw FormatException('$where needs "min"');
    final ordered = [min, softMin, softMax, max].whereType<num>().toList();
    for (var i = 1; i < ordered.length; i++) {
      if (ordered[i] < ordered[i - 1]) throw FormatException('$where: limits must go min ≤ softMin ≤ softMax ≤ max');
    }

    final formula = map['formula'] as String?;
    final inputs = (map['inputs'] as Map?)?.cast<String, String>() ?? const <String, String>{};
    if (type == QuestionType.computed) {
      if (!knownFormulas.contains(formula)) throw FormatException('$where has unknown formula "$formula"');
      for (final input in inputs.values) {
        if (!_seen.contains(input) || input == key) throw FormatException('$where: input "$input" must be an earlier question');
      }
    }

    final mustEqual = map['mustEqual'] as String?;
    if (mustEqual != null && !choices.any((c) => c.value == mustEqual)) {
      throw FormatException('$where: mustEqual "$mustEqual" is not one of its choices');
    }

    DateTime? minDate;
    if (type == QuestionType.date) {
      minDate = DateTime.tryParse(map['minDate'] as String? ?? '');
      if (minDate == null) throw FormatException('$where needs "minDate" as YYYY-MM-DD');
    }
    final softMaxDaysAgo = map['softMaxDaysAgo'] as int?;

    final confirmTwice = map['confirmTwice'] == true;
    final upperCase = switch (map['normalize']) {
      null => false,
      'upper' => true,
      final other => throw FormatException('$where has unknown normalize "$other"'),
    };
    if ((confirmTwice || upperCase) && type != QuestionType.text) {
      throw FormatException('$where: confirmTwice and normalize are for text questions');
    }

    if (map['requiredFrom'] != null && map['required'] != true) {
      throw FormatException('$where: "requiredFrom" is for required questions');
    }

    final defaultValue = map['default'] as String?;
    if (defaultValue != null) {
      final ok = switch (type) {
        QuestionType.date => defaultValue == 'today',
        QuestionType.singleChoice => choices.any((c) => c.value == defaultValue && !c.isRetired),
        _ => false,
      };
      if (!ok) throw FormatException('$where: default "$defaultValue" is not allowed');
    }

    final siteDefaults = <String, List<String>>{};
    if (map['siteDefaults'] case final Map<String, Object?> sites) {
      if (type != QuestionType.multiChoice) throw FormatException('$where: siteDefaults are for multi_choice questions');
      final codes = [for (final c in choices) if (!c.isRetired && !c.exclusive) c.value];
      for (final MapEntry(key: site, value: list) in sites.entries) {
        if (!RegExp(r'^[A-Z]{2,5}$').hasMatch(site)) throw FormatException('$where: "$site" is not a site code');
        if (list == 'all') {
          siteDefaults[site] = codes;
        } else if (list is List && list.every((c) => codes.contains(c))) {
          siteDefaults[site] = list.cast<String>();
        } else {
          throw FormatException('$where: siteDefaults for $site must be "all" or a list of its choices');
        }
      }
    }

    final labelBySite = <String, LocalizedText>{
      if (map['labelBySite'] case final Map<String, Object?> labels)
        for (final e in labels.entries) e.key: LocalizedText.fromJson(e.value, '$where labelBySite ${e.key}'),
    };

    ImpliedAnswer? implied;
    if (map['implied'] != null) {
      final json = _map(map['implied'], '$where implied');
      final rule = ShowIf.fromJson(json['if'], '$where implied');
      _checkRefs(rule, key, where);
      final value = _string(json, 'value', '$where implied');
      if (showIf == null || !choices.any((c) => c.value == value && !c.isRetired)) {
        throw FormatException('$where: "implied" needs a showIf rule and one of the choices as its value');
      }
      implied = ImpliedAnswer(rule, value);
    }

    final pattern = map['pattern'] as String?;
    return Question(
      key: key,
      type: type,
      label: LocalizedText.fromJson(map['label'], '$where label'),
      stepIndex: stepIndex,
      hint: map['hint'] == null ? null : LocalizedText.fromJson(map['hint'], '$where hint'),
      required: map['required'] == true,
      choices: choices,
      unit: map['unit'] == null ? null : LocalizedText.fromJson(map['unit'], '$where unit'),
      decimals: (map['decimals'] as int?) ?? 0,
      min: min,
      max: max,
      softMin: softMin,
      softMax: softMax,
      maxLength: map['maxLength'] as int?,
      keyboard: map['keyboard'] == 'phone' ? TextKeyboard.phone : TextKeyboard.text,
      pattern: pattern == null ? null : RegExp(pattern),
      showIf: showIf,
      showIfFrom: _version(map, 'showIfFrom', where),
      implied: implied,
      store: store,
      role: map['role'] as String?,
      mustEqual: mustEqual,
      blockMessage: map['blockMessage'] == null ? null : LocalizedText.fromJson(map['blockMessage'], '$where blockMessage'),
      formula: formula,
      inputs: inputs,
      minDate: minDate,
      softMaxDaysAgo: softMaxDaysAgo,
      icon: _icon(map, where),
      addedIn: _version(map, 'addedIn', where),
      requiredFrom: _version(map, 'requiredFrom', where),
      retired: _version(map, 'retired', where),
      confirmTwice: confirmTwice,
      upperCase: upperCase,
      defaultValue: defaultValue,
      siteDefaults: siteDefaults,
      labelBySite: labelBySite,
      groups: groups,
    );
  }

  Map<String, ChoiceGroup> _groups(Object? json, QuestionType type, String where) {
    if (json == null) return const {};
    if (type != QuestionType.singleChoice || json is! Map<String, Object?>) {
      throw FormatException('$where: "groups" must be an object on a single_choice question');
    }
    return {
      for (final e in json.entries)
        e.key: () {
          final map = _map(e.value, '$where group "${e.key}"');
          return ChoiceGroup(
            key: e.key,
            label: LocalizedText.fromJson(map['label'], '$where group "${e.key}" label'),
            prompt: LocalizedText.fromJson(map['prompt'], '$where group "${e.key}" prompt'),
            icon: _icon(map, '$where group "${e.key}"'),
          );
        }(),
    };
  }

  List<Choice> _choices(Object? json, String key, QuestionType type, Map<String, ChoiceGroup> groups, String where) {
    if (json is! List || json.isEmpty) throw FormatException('$where needs a non-empty "choices" list');
    final values = <String>{};
    final choices = [
      for (final c in json)
        () {
          final map = _map(c, '$where choice');
          final value = _string(map, 'value', '$where choice');
          final at = '$where choice "$value"';
          if (AnswerCodes.reserved.contains(value)) throw FormatException('$where: "$value" is a reserved code');
          if (value.contains(AnswerCodes.listSeparator)) throw FormatException('$at must not contain "${AnswerCodes.listSeparator}"');
          if (!values.add(value)) throw FormatException('$where: choice "$value" appears twice');
          final exclusive = map['exclusive'] == true;
          if (exclusive && type != QuestionType.multiChoice) throw FormatException('$at: exclusive is for multi_choice questions');
          final group = map['group'] as String?;
          if (group != null && !groups.containsKey(group)) throw FormatException('$at: unknown group "$group"');
          final showIf = map['showIf'] == null ? null : ShowIf.fromJson(map['showIf'], at);
          _checkRefs(showIf, key, at);
          final labelIf = [
            for (final l in (map['labelIf'] as List?) ?? const [])
              () {
                final m = _map(l, '$at labelIf');
                final when = ShowIf.fromJson(m['if'], '$at labelIf');
                _checkRefs(when, key, at);
                return ConditionalLabel(when, LocalizedText.fromJson(m['label'], '$at labelIf label'));
              }(),
          ];
          return Choice(
            value,
            LocalizedText.fromJson(map['label'], at),
            icon: _icon(map, at),
            exclusive: exclusive,
            retired: _version(map, 'retired', at),
            showIf: showIf,
            labelIf: labelIf,
            group: group,
            tbPositive: map['tbPositive'] == true,
            notDone: map['notDone'] == true,
            waiting: map['waiting'] == true,
            sameAs: map['sameAs'] as String?,
            notTb: map['notTb'] == true,
            confirmedTb: map['confirmedTb'] == true,
            folder: map['folder'] as String?,
          );
        }(),
    ];
    if (choices.where((c) => c.exclusive).length > 1) throw FormatException('$where: only one choice can be exclusive');
    for (final c in choices) {
      final same = c.sameAs;
      if (same == null) continue;
      final target = choices.where((t) => t.value == same).firstOrNull;
      if (!c.isRetired || target == null || target.isRetired) {
        throw FormatException('$where choice "${c.value}": sameAs is for a retired choice and must name an offered one');
      }
    }
    for (final g in groups.keys) {
      if (!choices.any((c) => c.group == g)) throw FormatException('$where: group "$g" has no choices');
    }
    return choices;
  }

  static Map<String, Object?> _map(Object? json, String where) {
    if (json is Map<String, Object?>) return json;
    throw FormatException('$where must be an object');
  }

  static String? _icon(Map<String, Object?> map, String where) {
    final icon = map['icon'];
    if (icon == null) return null;
    if (icon is String && RegExp(_keyPattern).hasMatch(icon)) return icon;
    throw FormatException('$where: "icon" must be a lower_snake_case name');
  }

  static String _string(Map<String, Object?> map, String field, String where) {
    final value = map[field];
    if (value is String && value.isNotEmpty) return value;
    throw FormatException('$where needs "$field"');
  }

  static String _key(Map<String, Object?> map, String where) {
    final key = _string(map, 'key', where);
    if (!RegExp(_keyPattern).hasMatch(key)) throw FormatException('$where key "$key" must be lower_snake_case');
    return key;
  }
}
