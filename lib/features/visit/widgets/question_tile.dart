import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/forms/form_definition.dart';
import '../../../core/forms/form_logic.dart';
import '../../../core/i18n/app_localizations.dart';
import '../../../core/theme/app_theme.dart';

typedef AnswerCallback = void Function(Question question, String? value, {bool invalid});

/// One question from the form: its label, the right kind of input, and any warning.
class QuestionTile extends StatelessWidget {
  const QuestionTile({
    super.key,
    required this.question,
    required this.value,
    required this.logic,
    required this.onAnswer,
    this.invalid = false,
  });

  final Question question;
  final String? value;
  final FormLogic logic;
  final AnswerCallback onAnswer;
  final bool invalid;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final q = question;
    final optional = !q.required && q.type != QuestionType.computed;

    final input = switch (q.type) {
      QuestionType.yesNo || QuestionType.yesNoDontKnow => _ChoiceRow(
        question: q,
        value: value,
        onSelect: (v) => onAnswer(q, v),
      ),
      QuestionType.singleChoice => _ChoiceList(question: q, value: value, onSelect: (v) => onAnswer(q, v)),
      QuestionType.number || QuestionType.year || QuestionType.text => EntryField(
        question: q,
        initial: value,
        logic: logic,
        onChanged: (v, bad) => onAnswer(q, v, invalid: bad),
      ),
      QuestionType.date => _DateField(question: q, value: value, logic: logic, onSelect: (v) => onAnswer(q, v)),
      QuestionType.computed => _ComputedValue(question: q, value: value),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            text: q.label.of(lang),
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
        if (q.hint != null) Text(q.hint!.of(lang), style: theme.textTheme.bodySmall),
        const SizedBox(height: 8),
        input,
        if (q.type == QuestionType.text && q.store == AnswerStore.answers)
          StatusLine(color: AppColors.warning, text: '⚠ ${l10n.noIdentifiersInText}'),
        if (!invalid && logic.isUnusual(q, value))
          StatusLine(color: AppColors.warning, text: l10n.unusualValue),
      ],
    );
  }
}

class StatusLine extends StatelessWidget {
  const StatusLine({super.key, required this.color, required this.text});

  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Text(
        text,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: color, fontWeight: FontWeight.w600),
      ),
    );
  }
}

String choiceLabel(AppLocalizations l10n, Choice choice, String lang) =>
    choice.label?.of(lang) ??
    switch (choice.value) {
      AnswerCodes.yes => l10n.answerYes,
      AnswerCodes.no => l10n.answerNo,
      AnswerCodes.dontKnow => l10n.answerDontKnow,
      _ => choice.value,
    };

/// Yes / No / Don't know as big buttons side by side.
class _ChoiceRow extends StatelessWidget {
  const _ChoiceRow({required this.question, required this.value, required this.onSelect});

  final Question question;
  final String? value;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final choices = question.choices;
    return Row(
      children: [
        for (var i = 0; i < choices.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: _SelectableBox(
              label: choiceLabel(l10n, choices[i], lang),
              selected: value == choices[i].value,
              centered: true,
              onTap: () => onSelect(choices[i].value),
            ),
          ),
        ],
      ],
    );
  }
}

class _ChoiceList extends StatelessWidget {
  const _ChoiceList({required this.question, required this.value, required this.onSelect});

  final Question question;
  final String? value;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    return Column(
      children: [
        for (final choice in question.choices)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _SelectableBox(
              label: choiceLabel(l10n, choice, lang),
              selected: value == choice.value,
              onTap: () => onSelect(choice.value),
            ),
          ),
      ],
    );
  }
}

class _SelectableBox extends StatelessWidget {
  const _SelectableBox({required this.label, required this.selected, required this.onTap, this.centered = false});

  final String label;
  final bool selected;
  final bool centered;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? Colors.white : Colors.black;
    final text = Text(
      label,
      textAlign: centered ? TextAlign.center : TextAlign.start,
      style: TextStyle(fontSize: 18, fontWeight: selected ? FontWeight.w700 : FontWeight.w500, color: fg),
    );
    final icon = Icon(
      selected ? Icons.check_circle : Icons.radio_button_unchecked,
      color: selected ? Colors.white : Colors.black54,
      size: centered ? 20 : 26,
    );
    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: Material(
        color: selected ? AppColors.primary : Colors.white,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: selected ? AppColors.primary : Colors.black38, width: 2),
          borderRadius: BorderRadius.circular(10),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSizes.touchTarget),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: centered ? 6 : 12, vertical: 8),
              child: centered
                  ? Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (selected) ...[icon, const SizedBox(width: 4)],
                          Flexible(child: text),
                        ],
                      ),
                    )
                  : Row(children: [icon, const SizedBox(width: 12), Expanded(child: text)]),
            ),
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

    final field = TextField(
      controller: _controller,
      keyboardType: keyboard,
      textInputAction: TextInputAction.done,
      inputFormatters: [
        if (allowed != null) FilteringTextInputFormatter.allow(allowed),
        if (q.maxLength != null) LengthLimitingTextInputFormatter(q.maxLength),
      ],
      onChanged: _changed,
      style: const TextStyle(fontSize: 20, color: Colors.black),
      decoration: InputDecoration(
        border: const OutlineInputBorder(),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: _problem == null ? Colors.black45 : AppColors.bad, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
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
                Flexible(child: Text(q.unit!.of(lang), style: Theme.of(context).textTheme.titleMedium)),
              ],
            ],
          )
        else
          field,
        if (_problem != null)
          StatusLine(color: AppColors.bad, text: _problemText(l10n, lang, _problem!)),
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
      icon: const Icon(Icons.calendar_month),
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
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F4F8),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.black26),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isAnswered(value))
            Text('$value $unit', style: theme.textTheme.titleLarge)
          else
            Text(l10n.computedWaiting, style: theme.textTheme.bodyMedium),
          Text(l10n.computedHint, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}
