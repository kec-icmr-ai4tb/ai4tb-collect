import 'dart:convert';

import 'show_if.dart';

/// Stored codes shared by every question, kept distinct from real answers.
abstract final class AnswerCodes {
  static const yes = 'yes';
  static const no = 'no';
  static const dontKnow = 'dont_know';
  static const notAnswered = 'not_answered';
  static const notApplicable = 'not_applicable';

  static const reserved = {notAnswered, notApplicable};
}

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
  yesNo('yes_no'),
  yesNoDontKnow('yes_no_dk'),
  number('number'),
  year('year'),
  text('text'),
  computed('computed');

  const QuestionType(this.jsonName);

  final String jsonName;

  bool get isChoice => this == singleChoice || this == yesNo || this == yesNoDontKnow;
  bool get isNumeric => this == number || this == year || this == computed;
}

/// Where an answer is saved. Identifiers go to the protected table only.
enum AnswerStore { answers, identifiers }

enum TextKeyboard { text, phone }

class Choice {
  const Choice(this.value, this.label);

  final String value;

  /// Null for the built-in Yes / No / Don't know choices, whose text comes from the translation files.
  final LocalizedText? label;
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
    this.store = AnswerStore.answers,
    this.role,
    this.mustEqual,
    this.blockMessage,
    this.formula,
    this.inputs = const {},
  });

  final String key;
  final QuestionType type;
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
  final AnswerStore store;

  /// Tells the app this answer has a special use, e.g. `cohort` or `consent_obtained`.
  final String? role;

  /// The answer needed to continue past this question (e.g. consent must be "yes").
  final String? mustEqual;
  final LocalizedText? blockMessage;
  final String? formula;
  final Map<String, String> inputs;
}

/// Tells the app a step has a special job, e.g. `registration` (study ID is made here).
abstract final class StepRoles {
  static const registration = 'registration';
}

abstract final class QuestionRoles {
  static const cohort = 'cohort';
  static const consentObtained = 'consent_obtained';
}

class FormStep {
  const FormStep({required this.key, required this.title, required this.questions, this.role});

  final String key;
  final LocalizedText title;
  final List<Question> questions;
  final String? role;
}

class FormDefinition {
  FormDefinition({required this.formId, required this.version, required this.draft, required this.steps})
    : questions = {for (final s in steps) for (final q in s.questions) q.key: q};

  final String formId;
  final String version;
  final bool draft;
  final List<FormStep> steps;
  final Map<String, Question> questions;

  int? get registrationStep {
    final i = steps.indexWhere((s) => s.role == StepRoles.registration);
    return i < 0 ? null : i;
  }

  Question? questionWithRole(String role) {
    for (final q in questions.values) {
      if (q.role == role) return q;
    }
    return null;
  }

  static FormDefinition parse(String source) => _Parser().form(jsonDecode(source));
}

const knownFormulas = {'bmi'};
const _keyPattern = r'^[a-z][a-z0-9_]*$';

class _Parser {
  final _seen = <String>{};
  int? _registrationStep;

  FormDefinition form(Object? json) {
    final map = _map(json, 'form');
    final formId = _string(map, 'formId', 'form');
    final version = _string(map, 'version', 'form');
    final stepsJson = map['steps'];
    if (stepsJson is! List || stepsJson.isEmpty) throw const FormatException('form needs a non-empty "steps" list');
    final steps = [for (var i = 0; i < stepsJson.length; i++) _step(stepsJson[i], i)];
    return FormDefinition(formId: formId, version: version, draft: map['draft'] == true, steps: steps);
  }

  FormStep _step(Object? json, int index) {
    final map = _map(json, 'step ${index + 1}');
    final key = _key(map, 'step ${index + 1}');
    final role = map['role'] as String?;
    if (role == StepRoles.registration) {
      if (_registrationStep != null) throw const FormatException('only one step can have role "registration"');
      _registrationStep = index;
    }
    final questionsJson = map['questions'];
    if (questionsJson is! List || questionsJson.isEmpty) {
      throw FormatException('step "$key" needs a non-empty "questions" list');
    }
    return FormStep(
      key: key,
      title: LocalizedText.fromJson(map['title'], 'step "$key" title'),
      role: role,
      questions: [for (final q in questionsJson) _question(q, index)],
    );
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
    for (final ref in showIf?.fields ?? const <String>{}) {
      if (!_seen.contains(ref) || ref == key) throw FormatException('$where: showIf must refer to an earlier question, not "$ref"');
    }

    final choices = switch (type) {
      QuestionType.yesNo => const [Choice(AnswerCodes.yes, null), Choice(AnswerCodes.no, null)],
      QuestionType.yesNoDontKnow => const [
        Choice(AnswerCodes.yes, null),
        Choice(AnswerCodes.no, null),
        Choice(AnswerCodes.dontKnow, null),
      ],
      QuestionType.singleChoice => _choices(map['choices'], where),
      _ => const <Choice>[],
    };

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
      store: store,
      role: map['role'] as String?,
      mustEqual: mustEqual,
      blockMessage: map['blockMessage'] == null ? null : LocalizedText.fromJson(map['blockMessage'], '$where blockMessage'),
      formula: formula,
      inputs: inputs,
    );
  }

  List<Choice> _choices(Object? json, String where) {
    if (json is! List || json.isEmpty) throw FormatException('$where needs a non-empty "choices" list');
    final values = <String>{};
    return [
      for (final c in json)
        () {
          final map = _map(c, '$where choice');
          final value = _string(map, 'value', '$where choice');
          if (AnswerCodes.reserved.contains(value)) throw FormatException('$where: "$value" is a reserved code');
          if (!values.add(value)) throw FormatException('$where: choice "$value" appears twice');
          return Choice(value, LocalizedText.fromJson(map['label'], '$where choice "$value"'));
        }(),
    ];
  }

  static Map<String, Object?> _map(Object? json, String where) {
    if (json is Map<String, Object?>) return json;
    throw FormatException('$where must be an object');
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
