/// A "show this question only if…" rule from the form file.
///
/// `{"field": "fever", "equals": "yes"}`, `{"field": "smoking", "in": ["former", "current"]}`,
/// `{"field": "tests_planned", "includes": "chest_xray"}` (multi-choice answers),
/// `{"field": "age_years", "below": 18}`, `{"field": "temperature_f", "atLeast": 100.4}` (numbers),
/// `{"all": [rule, rule]}`, `{"any": [rule, rule]}`.
sealed class ShowIf {
  const ShowIf();

  factory ShowIf.fromJson(Object? json, String where) {
    if (json is! Map<String, Object?>) throw FormatException('$where: showIf must be an object');
    if (json['all'] case final List list) return AllOf([for (final r in list) ShowIf.fromJson(r, where)]);
    if (json['any'] case final List list) return AnyOf([for (final r in list) ShowIf.fromJson(r, where)]);
    final field = json['field'];
    if (field is! String) throw FormatException('$where: showIf needs "field", "all" or "any"');
    if (json['equals'] case final String value) return Equals(field, value);
    if (json['in'] case final List values) return InList(field, values.cast<String>().toSet());
    if (json['includes'] case final String value) return Includes(field, value);
    if (json['atLeast'] case final num limit) return NumberRule(field, atLeast: limit);
    if (json['below'] case final num limit) return NumberRule(field, below: limit);
    throw FormatException('$where: rule on "$field" needs "equals", "in", "includes", "atLeast" or "below"');
  }

  bool matches(Map<String, String?> values);

  Set<String> get fields;

  /// Fields used with "includes" (they must be multi-choice questions).
  Set<String> get includesFields => const {};

  /// Fields compared as numbers (they must be number questions).
  Set<String> get numberFields => const {};
}

/// A number answer at or above [atLeast], or under [below]. False while there is no number.
class NumberRule extends ShowIf {
  const NumberRule(this.field, {this.atLeast, this.below});

  final String field;
  final num? atLeast;
  final num? below;

  @override
  bool matches(Map<String, String?> values) {
    final n = num.tryParse(values[field] ?? '');
    return n != null && (atLeast == null || n >= atLeast!) && (below == null || n < below!);
  }

  @override
  Set<String> get fields => {field};

  @override
  Set<String> get numberFields => {field};
}

class Equals extends ShowIf {
  const Equals(this.field, this.value);

  final String field;
  final String value;

  @override
  bool matches(Map<String, String?> values) => values[field] == value;

  @override
  Set<String> get fields => {field};
}

class InList extends ShowIf {
  const InList(this.field, this.values);

  final String field;
  final Set<String> values;

  @override
  bool matches(Map<String, String?> values) => this.values.contains(values[field]);

  @override
  Set<String> get fields => {field};
}

/// A multi-choice answer (codes separated by `;`) contains [value].
class Includes extends ShowIf {
  const Includes(this.field, this.value);

  final String field;
  final String value;

  @override
  bool matches(Map<String, String?> values) => (values[field] ?? '').split(';').contains(value);

  @override
  Set<String> get fields => {field};

  @override
  Set<String> get includesFields => {field};
}

class AllOf extends ShowIf {
  const AllOf(this.rules);

  final List<ShowIf> rules;

  @override
  bool matches(Map<String, String?> values) => rules.every((r) => r.matches(values));

  @override
  Set<String> get fields => {for (final r in rules) ...r.fields};

  @override
  Set<String> get includesFields => {for (final r in rules) ...r.includesFields};

  @override
  Set<String> get numberFields => {for (final r in rules) ...r.numberFields};
}

class AnyOf extends ShowIf {
  const AnyOf(this.rules);

  final List<ShowIf> rules;

  @override
  bool matches(Map<String, String?> values) => rules.any((r) => r.matches(values));

  @override
  Set<String> get fields => {for (final r in rules) ...r.fields};

  @override
  Set<String> get includesFields => {for (final r in rules) ...r.includesFields};

  @override
  Set<String> get numberFields => {for (final r in rules) ...r.numberFields};
}
