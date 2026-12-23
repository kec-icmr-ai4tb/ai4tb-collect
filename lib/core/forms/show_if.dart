/// A "show this question only if…" rule from the form file.
///
/// `{"field": "fever", "equals": "yes"}`, `{"field": "smoking", "in": ["former", "current"]}`,
/// `{"field": "tests_planned", "includes": "chest_xray"}` (multi-choice answers),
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
    throw FormatException('$where: showIf on "$field" needs "equals", "in" or "includes"');
  }

  bool matches(Map<String, String?> values);

  Set<String> get fields;

  /// Fields used with "includes" (they must be multi-choice questions).
  Set<String> get includesFields => const {};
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
}
