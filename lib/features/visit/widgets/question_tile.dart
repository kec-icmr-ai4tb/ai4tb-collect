import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/forms/form_definition.dart';
import '../../../core/forms/form_logic.dart';
import '../../../core/i18n/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/ui/app_icons.dart';
import '../../../core/ui/motion.dart';

typedef AnswerCallback = void Function(Question question, String? value, {bool invalid});

/// One question from the form as a card: its icon and label, the right kind of input,
/// and any warning. The colour of a chosen answer is the same for every answer, because
/// no answer is "good" or "bad".
class QuestionTile extends StatelessWidget {
  const QuestionTile({
    super.key,
    required this.question,
    required this.value,
    required this.logic,
    required this.onAnswer,
    this.invalid = false,
    this.checklist = false,
    this.values = const {},
    this.site,
    this.allowed,
  });

  final Question question;
  final String? value;
  final FormLogic logic;
  final AnswerCallback onAnswer;
  final bool invalid;

  /// All answers of the visit or entry: some choices and labels depend on earlier answers.
  final Map<String, String?> values;

  /// The site of the visit, for site-specific labels.
  final String? site;

  /// Multi-choice: the codes this site offers (null = all).
  final Set<String>? allowed;

  /// A "before you record" checklist item: a tick is drawn when the answer is Yes.
  final bool checklist;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final q = question;
    final optional = !q.required && q.type != QuestionType.computed;
    final choices = q.type.isChoice ? offeredChoices(logic, q, value, values, allowed: allowed) : const <Choice>[];

    final input = switch (q.type) {
      QuestionType.yesNo || QuestionType.yesNoDontKnow => _AnswerButtons(
        question: q,
        value: value,
        onSelect: (v) => onAnswer(q, v),
      ),
      QuestionType.multiChoice => PictureChoices(
        choices: choices,
        values: values,
        isChosen: (c) => splitCodes(value).contains(c.value),
        onTap: (c) => onAnswer(q, logic.toggle(q, value, c.value)),
        multi: true,
      ),
      QuestionType.singleChoice when q.groups.isNotEmpty => _GroupedChoices(
        question: q,
        choices: choices,
        values: values,
        value: value,
        onSelect: (v) => onAnswer(q, v),
      ),
      QuestionType.singleChoice when q.choices.any((c) => c.icon != null) => PictureChoices(
        choices: choices,
        values: values,
        isChosen: (c) => value == c.value,
        onTap: (c) => onAnswer(q, c.value),
      ),
      QuestionType.singleChoice => _ChoiceList(choices: choices, values: values, value: value, onSelect: (v) => onAnswer(q, v)),
      QuestionType.text when q.confirmTwice => _TwiceField(
        question: q,
        initial: value,
        logic: logic,
        onChanged: (v, bad) => onAnswer(q, v, invalid: bad),
      ),
      QuestionType.number || QuestionType.year || QuestionType.text => EntryField(
        question: q,
        initial: value,
        logic: logic,
        onChanged: (v, bad) => onAnswer(q, v, invalid: bad),
      ),
      QuestionType.date => _DateField(question: q, value: value, logic: logic, onSelect: (v) => onAnswer(q, v)),
      QuestionType.computed => _ComputedValue(question: q, value: value),
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (q.icon case final icon?) ...[
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(color: AppColors.primarySoft, borderRadius: BorderRadius.circular(12)),
                  child: Icon(AppIcons.named(icon), color: AppColors.primary, size: 24),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text.rich(
                    TextSpan(
                      text: q.labelAt(site).of(lang),
                      children: [
                        if (optional)
                          TextSpan(
                            text: '  ${l10n.optionalTag}',
                            style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w400),
                          ),
                      ],
                    ),
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              ),
              if (checklist && value == AnswerCodes.yes) ...[
                const SizedBox(width: 8),
                const DrawTick(size: 32),
              ],
            ],
          ),
          if (q.hint != null)
            Padding(padding: const EdgeInsets.only(top: 4), child: Text(q.hint!.of(lang), style: theme.textTheme.bodySmall)),
          const SizedBox(height: 12),
          input,
          if (q.type == QuestionType.text && q.store == AnswerStore.answers)
            StatusLine(color: AppColors.warning, icon: Icons.warning_rounded, text: l10n.noIdentifiersInText),
          Reveal(
            visible: !invalid && logic.isUnusual(q, value),
            child: StatusLine(color: AppColors.warning, icon: Icons.warning_rounded, text: l10n.unusualValue),
          ),
        ],
      ),
    );
  }
}

class StatusLine extends StatelessWidget {
  const StatusLine({super.key, required this.color, required this.text, this.icon});

  final Color color;
  final String text;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyMedium?.copyWith(color: color, fontWeight: FontWeight.w600);
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[Icon(icon, color: color, size: 22), const SizedBox(width: 6)],
          Expanded(child: Text(icon == null ? text : text.replaceFirst(RegExp(r'^[⚠✕]\s*'), ''), style: style)),
        ],
      ),
    );
  }
}

/// The choices to show for [q]: those offered now, plus any already chosen (e.g. a code no
/// longer offered on an old entry), in form order. "Not done" choices get their own button
/// on the lab screens and are left out here.
List<Choice> offeredChoices(
  FormLogic logic,
  Question q,
  String? value,
  Map<String, String?> values, {
  Set<String>? allowed,
}) {
  final shown = {
    ...logic.offeredChoices(q, values, allowed: allowed),
    for (final code in splitCodes(value)) ?q.choice(code),
  };
  return [
    for (final c in q.choices)
      if (shown.contains(c) && !c.notDone) c,
  ];
}

String choiceLabel(AppLocalizations l10n, Choice choice, String lang, [Map<String, String?> values = const {}]) =>
    choice.labelFor(values)?.of(lang) ??
    switch (choice.value) {
      AnswerCodes.yes => l10n.answerYes,
      AnswerCodes.no => l10n.answerNo,
      AnswerCodes.dontKnow => l10n.answerDontKnow,
      _ => choice.value,
    };

IconData _answerIcon(String value) => switch (value) {
  AnswerCodes.yes => AppIcons.named('yes'),
  AnswerCodes.no => AppIcons.named('no'),
  _ => AppIcons.named('dont_know'),
};

/// Yes / No / Don't know as three big buttons side by side, with ✓ ✕ ? icons.
/// A touch anywhere but in a text box. Moving from one box to the next keeps the keyboard open.
void _closeKeyboard(PointerDownEvent _) => FocusManager.instance.primaryFocus?.unfocus();

class _AnswerButtons extends StatelessWidget {
  const _AnswerButtons({required this.question, required this.value, required this.onSelect});

  final Question question;
  final String? value;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final choices = question.choices;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < choices.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: Pop(
              trigger: value == choices[i].value,
              child: _Choosable(
                selected: value == choices[i].value,
                onTap: () => onSelect(choices[i].value),
                minHeight: 76,
                child: Builder(
                  builder: (context) {
                    final fg = value == choices[i].value ? Colors.white : AppColors.primary;
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(_answerIcon(choices[i].value), color: fg, size: 28),
                        const SizedBox(height: 2),
                        Text(
                          choiceLabel(l10n, choices[i], lang),
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.labelLarge?.copyWith(color: fg),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Choices with icons: picture cards, two per row, with a tick badge on the chosen ones.
/// [multi]: several can be ticked ("tick all that apply").
class PictureChoices extends StatelessWidget {
  const PictureChoices({
    super.key,
    required this.choices,
    required this.isChosen,
    required this.onTap,
    this.values = const {},
    this.multi = false,
  });

  final List<Choice> choices;
  final Map<String, String?> values;
  final bool Function(Choice choice) isChosen;
  final ValueChanged<Choice> onTap;
  final bool multi;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    return LayoutBuilder(
      builder: (context, box) {
        final width = (box.maxWidth - 10) / 2;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final c in choices)
              SizedBox(
                width: width,
                child: Pop(
                  trigger: isChosen(c),
                  child: _Choosable(
                    selected: isChosen(c),
                    soft: true,
                    multi: multi,
                    onTap: () => onTap(c),
                    minHeight: 96,
                    child: Stack(
                      alignment: Alignment.center,
                      clipBehavior: Clip.none,
                      children: [
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(AppIcons.named(c.icon ?? 'place_other'), color: AppColors.primary, size: 34),
                            const SizedBox(height: 6),
                            Text(
                              choiceLabel(l10n, c, lang, values),
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.labelLarge?.copyWith(color: AppColors.ink),
                            ),
                          ],
                        ),
                        if (isChosen(c))
                          const Positioned(
                            right: -6,
                            top: -6,
                            child: CircleAvatar(
                              radius: 13,
                              backgroundColor: AppColors.primary,
                              child: Icon(Icons.check_rounded, color: Colors.white, size: 18),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _ChoiceList extends StatelessWidget {
  const _ChoiceList({required this.choices, required this.values, required this.value, required this.onSelect});

  final List<Choice> choices;
  final Map<String, String?> values;
  final String? value;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    return Column(
      children: [
        for (final choice in choices)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Pop(
              trigger: value == choice.value,
              child: _Choosable(
                selected: value == choice.value,
                onTap: () => onSelect(choice.value),
                child: Builder(
                  builder: (context) {
                    final selected = value == choice.value;
                    final fg = selected ? Colors.white : AppColors.ink;
                    return Row(
                      children: [
                        Icon(
                          selected ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                          color: selected ? Colors.white : AppColors.inkSoft,
                          size: 26,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            choiceLabel(l10n, choice, lang, values),
                            style: TextStyle(fontSize: 18, fontWeight: selected ? FontWeight.w700 : FontWeight.w500, color: fg),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// A tappable answer: filled with the primary colour when chosen (or, for picture
/// cards, a light wash with a primary border).
class _Choosable extends StatelessWidget {
  const _Choosable({
    required this.selected,
    required this.onTap,
    required this.child,
    this.minHeight = AppSizes.touchTarget,
    this.soft = false,
    this.multi = false,
  });

  final bool selected;
  final VoidCallback onTap;
  final Widget child;
  final double minHeight;
  final bool soft;
  final bool multi;

  @override
  Widget build(BuildContext context) {
    final fill = !selected ? AppColors.surface : (soft ? AppColors.primaryWash : AppColors.primary);
    return Semantics(
      button: !multi,
      checked: multi ? selected : null,
      selected: multi ? null : selected,
      inMutuallyExclusiveGroup: !multi,
      child: Material(
        color: fill,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: selected ? AppColors.primary : AppColors.lineStrong, width: 2),
          borderRadius: BorderRadius.circular(AppRadii.button),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadii.button),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: minHeight),
            child: Padding(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10), child: child),
          ),
        ),
      ),
    );
  }
}

/// A number or text box. Checks the entry on every key press and shows the problem in words.
class EntryField extends StatefulWidget {
  const EntryField({
    super.key,
    required this.question,
    required this.initial,
    required this.logic,
    required this.onChanged,
  });

  final Question question;
  final String? initial;
  final FormLogic logic;
  final void Function(String? value, bool invalid) onChanged;

  @override
  State<EntryField> createState() => _EntryFieldState();
}

class _EntryFieldState extends State<EntryField> {
  late final TextEditingController _controller;
  InputProblem? _problem;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _controller = TextEditingController(text: initial == null || initial == AnswerCodes.notAnswered ? '' : initial);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _changed(String text) {
    final check = widget.logic.checkInput(widget.question, text);
    setState(() => _problem = check.problem);
    widget.onChanged(check.value, check.problem != null);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final q = widget.question;
    final numeric = q.type == QuestionType.number || q.type == QuestionType.year;

    final (keyboard, allowed) = switch ((numeric, q.keyboard)) {
      (true, _) when q.decimals > 0 => (const TextInputType.numberWithOptions(decimal: true), RegExp(r'[0-9.]')),
      (true, _) => (TextInputType.number, RegExp(r'[0-9]')),
      (false, TextKeyboard.phone) => (TextInputType.phone, RegExp(r'[0-9]')),
      (false, TextKeyboard.text) => (TextInputType.text, null),
    };

    final bad = _problem != null;
    final field = TextField(
      controller: _controller,
      keyboardType: keyboard,
      onTapOutside: _closeKeyboard,
      textInputAction: TextInputAction.done,
      inputFormatters: [
        if (allowed != null) FilteringTextInputFormatter.allow(allowed),
        if (q.maxLength != null) LengthLimitingTextInputFormatter(q.maxLength),
      ],
      onChanged: _changed,
      style: TextStyle(fontSize: numeric ? 26 : 20, fontWeight: numeric ? FontWeight.w700 : FontWeight.w400, color: AppColors.ink),
      decoration: InputDecoration(
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.field),
          borderSide: BorderSide(color: bad ? AppColors.bad : AppColors.lineStrong, width: bad ? 2.5 : 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (numeric)
          Row(
            children: [
              SizedBox(width: 170, child: field),
              if (q.unit != null) ...[
                const SizedBox(width: 12),
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(color: AppColors.primarySoft, borderRadius: BorderRadius.circular(AppRadii.chip)),
                    child: Text(
                      q.unit!.of(lang),
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(color: AppColors.primaryDark),
                    ),
                  ),
                ),
              ],
            ],
          )
        else
          field,
        Reveal(
          visible: bad,
          child: StatusLine(color: AppColors.bad, icon: Icons.error_rounded, text: bad ? _problemText(l10n, lang, _problem!) : ''),
        ),
      ],
    );
  }

  String _problemText(AppLocalizations l10n, String lang, InputProblem problem) {
    final q = widget.question;
    return switch (problem) {
      InputProblem.notANumber => l10n.problemNotANumber,
      InputProblem.tooManyDecimals => q.decimals == 0 ? l10n.problemWholeNumber : l10n.problemDecimals(q.decimals),
      InputProblem.belowMin || InputProblem.aboveMax => l10n.problemRange(
        formatNumber(widget.logic.minFor(q) ?? 0),
        formatNumber(widget.logic.maxFor(q) ?? 0),
        q.unit?.of(lang) ?? '',
      ),
      InputProblem.badFormat => l10n.problemBadFormat,
      InputProblem.tooLong => l10n.problemTooLong(q.maxLength ?? 0),
    };
  }
}

/// Shows a stored `YYYY-MM-DD` date as DD-MM-YYYY.
String displayDate(String value) {
  final date = DateTime.tryParse(value);
  if (date == null) return value;
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(date.day)}-${two(date.month)}-${date.year}';
}

/// A date chosen from a calendar, between the form's earliest date and today.
class _DateField extends StatelessWidget {
  const _DateField({required this.question, required this.value, required this.logic, required this.onSelect});

  final Question question;
  final String? value;
  final FormLogic logic;
  final ValueChanged<String> onSelect;

  Future<void> _pick(BuildContext context) async {
    final today = logic.today();
    final first = question.minDate ?? DateTime(today.year - 10);
    final current = isAnswered(value) ? DateTime.tryParse(value!) : null;
    final picked = await showDatePicker(
      context: context,
      firstDate: first,
      lastDate: today,
      initialDate: current ?? today,
      initialEntryMode: DatePickerEntryMode.calendarOnly,
    );
    if (picked == null) return;
    String two(int n) => n.toString().padLeft(2, '0');
    onSelect('${picked.year}-${two(picked.month)}-${two(picked.day)}');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final answered = isAnswered(value);
    return OutlinedButton.icon(
      onPressed: () => _pick(context),
      icon: const Icon(Icons.calendar_month_rounded),
      label: Text(
        answered ? displayDate(value!) : l10n.pickDate,
        style: TextStyle(fontSize: 20, fontWeight: answered ? FontWeight.w700 : FontWeight.w600),
      ),
      style: OutlinedButton.styleFrom(alignment: Alignment.centerLeft),
    );
  }
}

class _ComputedValue extends StatelessWidget {
  const _ComputedValue({required this.question, required this.value});

  final Question question;
  final String? value;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final unit = question.unit?.of(lang) ?? '';
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: AppColors.primaryWash, borderRadius: BorderRadius.circular(AppRadii.field)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isAnswered(value))
            Text('$value $unit', style: theme.textTheme.headlineSmall?.copyWith(color: AppColors.primaryDark))
          else
            Text(l10n.computedWaiting, style: theme.textTheme.bodyMedium),
          Text(l10n.computedHint, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}

/// Single choice with grouped choices: one button per group opens a second row
/// (e.g. culture "Positive" → TB (MTB) / NTM / Not written). Only the second pick is stored.
class _GroupedChoices extends StatefulWidget {
  const _GroupedChoices({
    required this.question,
    required this.choices,
    required this.values,
    required this.value,
    required this.onSelect,
  });

  final Question question;
  final List<Choice> choices;
  final Map<String, String?> values;
  final String? value;
  final ValueChanged<String> onSelect;

  @override
  State<_GroupedChoices> createState() => _GroupedChoicesState();
}

class _GroupedChoicesState extends State<_GroupedChoices> {
  String? _open;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final chosenGroup = widget.question.choice(widget.value)?.group;
    final open = chosenGroup ?? _open;

    Widget button({required bool selected, required String label, required VoidCallback onTap, String? icon}) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Pop(
        trigger: selected,
        child: _Choosable(
          selected: selected,
          onTap: onTap,
          minHeight: 60,
          child: Row(
            children: [
              Icon(
                selected ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                color: selected ? Colors.white : AppColors.inkSoft,
                size: 26,
              ),
              const SizedBox(width: 12),
              if (icon != null) ...[
                Icon(AppIcons.named(icon), color: selected ? Colors.white : AppColors.primary, size: 26),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                    color: selected ? Colors.white : AppColors.ink,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    final rows = <Widget>[];
    final seen = <String>{};
    for (final c in widget.choices) {
      final groupKey = c.group;
      if (groupKey == null) {
        rows.add(
          button(
            selected: widget.value == c.value,
            label: choiceLabel(l10n, c, lang, widget.values),
            icon: c.icon,
            onTap: () {
              setState(() => _open = null);
              widget.onSelect(c.value);
            },
          ),
        );
        continue;
      }
      if (!seen.add(groupKey)) continue;
      final group = widget.question.groups[groupKey]!;
      final members = [for (final m in widget.choices) if (m.group == groupKey) m];
      rows.add(
        button(
          selected: open == groupKey,
          label: group.label.of(lang),
          icon: group.icon,
          onTap: () => setState(() => _open = groupKey),
        ),
      );
      rows.add(
        Reveal(
          visible: open == groupKey,
          child: Container(
            margin: const EdgeInsets.only(left: 24, bottom: 8),
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
            decoration: BoxDecoration(
              color: AppColors.primaryWash,
              borderRadius: BorderRadius.circular(AppRadii.card),
              border: Border.all(color: AppColors.line),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(group.prompt.of(lang), style: theme.textTheme.titleSmall),
                ),
                for (final m in members)
                  button(
                    selected: widget.value == m.value,
                    label: choiceLabel(l10n, m, lang, widget.values),
                    icon: m.icon,
                    onTap: () => widget.onSelect(m.value),
                  ),
              ],
            ),
          ),
        ),
      );
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: rows);
  }
}

/// A text box typed twice (the hospital patient ID). The value counts only when both boxes
/// are allowed and the same; the second box is never stored.
class _TwiceField extends StatefulWidget {
  const _TwiceField({required this.question, required this.initial, required this.logic, required this.onChanged});

  final Question question;
  final String? initial;
  final FormLogic logic;
  final void Function(String? value, bool invalid) onChanged;

  @override
  State<_TwiceField> createState() => _TwiceFieldState();
}

class _TwiceFieldState extends State<_TwiceField> {
  late final TextEditingController _first;
  late final TextEditingController _second;
  InputProblem? _problem;
  bool _mismatch = false;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    final text = initial == null || initial == AnswerCodes.notAnswered ? '' : initial;
    _first = TextEditingController(text: text);
    _second = TextEditingController(text: text);
  }

  @override
  void dispose() {
    _first.dispose();
    _second.dispose();
    super.dispose();
  }

  void _changed() {
    final first = widget.logic.checkInput(widget.question, _first.text);
    final second = widget.logic.checkInput(widget.question, _second.text);
    final mismatch = first.problem == null && _second.text.trim().isNotEmpty && first.value != second.value;
    setState(() {
      _problem = first.problem;
      _mismatch = mismatch;
    });
    final same = first.problem == null && second.problem == null && first.value == second.value;
    widget.onChanged(same ? first.value : null, first.problem != null);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final q = widget.question;

    Widget box(TextEditingController controller, {required bool bad, String? label}) => TextField(
      controller: controller,
      onTapOutside: _closeKeyboard,
      textInputAction: TextInputAction.next,
      textCapitalization: q.upperCase ? TextCapitalization.characters : TextCapitalization.none,
      autocorrect: false,
      enableSuggestions: false,
      inputFormatters: [if (q.maxLength != null) LengthLimitingTextInputFormatter(q.maxLength)],
      onChanged: (_) => _changed(),
      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.ink, letterSpacing: 1),
      decoration: InputDecoration(
        labelText: label,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.field),
          borderSide: BorderSide(color: bad ? AppColors.bad : AppColors.lineStrong, width: bad ? 2.5 : 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        box(_first, bad: _problem != null),
        Reveal(
          visible: _problem != null,
          child: StatusLine(
            color: AppColors.bad,
            icon: Icons.error_rounded,
            text: switch (_problem) {
              InputProblem.tooLong => l10n.problemTooLong(q.maxLength ?? 0),
              _ => l10n.problemIdCharacters,
            },
          ),
        ),
        const SizedBox(height: 12),
        box(_second, bad: _mismatch, label: l10n.typeItAgain),
        Reveal(
          visible: _mismatch,
          child: StatusLine(color: AppColors.bad, icon: Icons.error_rounded, text: l10n.entriesDontMatch),
        ),
      ],
    );
  }
}
