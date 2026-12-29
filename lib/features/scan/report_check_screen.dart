import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../core/forms/form_definition.dart';
import '../../core/forms/form_logic.dart';
import '../../core/i18n/app_localizations.dart';
import '../../core/scan/patient_id_check.dart';
import '../../core/scan/report_parser.dart';
import '../../core/scan/report_terms.dart';
import '../../core/scan/report_text.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui/app_scaffold.dart';
import '../visit/widgets/question_tile.dart';

String scanNoticeText(AppLocalizations l10n, ReportNotice notice) => switch (notice) {
  ReportNotice.wrongTest => l10n.scanNoticeWrongTest,
  ReportNotice.testNotNamed => l10n.scanNoticeTestNotNamed,
  ReportNotice.trace => l10n.scanNoticeTrace,
  ReportNotice.rifIndeterminate => l10n.scanNoticeRifIndeterminate,
  ReportNotice.cultureTypeUnread => l10n.scanNoticeCultureType,
  ReportNotice.otherSample => l10n.scanNoticeOtherSample,
};

/// Where an answer on the screen comes from: the scan, the user, or nowhere yet.
class ScanMark extends StatelessWidget {
  const ScanMark({super.key, required this.reading, required this.value});

  final FieldReading reading;
  final String? value;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (icon, color, text) = switch (value) {
      final v? when v == reading.value => (Icons.document_scanner_rounded, AppColors.primary, l10n.scanFromScan),
      _? => (Icons.edit_rounded, AppColors.good, l10n.scanChangedByYou),
      null => (
        Icons.warning_rounded,
        AppColors.warning,
        reading.status == FieldStatus.unclear ? l10n.scanUnclear : l10n.scanNotRead,
      ),
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: StatusLine(color: color, icon: icon, text: text),
    );
  }
}

/// "Does this match the paper?": the photo above, what the scan filled in below. Every answer can be
/// changed here. Returns the answers once the user says they match, or null.
class ReportCheckScreen extends StatefulWidget {
  const ReportCheckScreen({
    super.key,
    required this.photo,
    required this.reading,
    required this.testCode,
    required this.form,
    required this.terms,
    this.hospitalId,
    this.idMatch,
    this.readText,
  });

  final File photo;
  final ReportReading reading;
  final String testCode;
  final FormDefinition form;
  final ReportTerms terms;

  /// The participant's hospital ID, and whether the report carries the same one. Null in the scan test.
  final String? hospitalId;
  final PatientIdMatch? idMatch;

  /// Shown folded at the end, for testing the reader. Never saved: it may contain the patient's name.
  final List<TextPiece>? readText;

  static Future<Map<String, String>?> show(BuildContext context, ReportCheckScreen screen) =>
      Navigator.of(context).push<Map<String, String>>(MaterialPageRoute(builder: (_) => screen, fullscreenDialog: true));

  @override
  State<ReportCheckScreen> createState() => _ReportCheckScreenState();
}

class _ReportCheckScreenState extends State<ReportCheckScreen> {
  late final FormLogic _logic = FormLogic(widget.form);
  late final String _typeKey = widget.form.questionWithRole(QuestionRoles.labTestType)!.key;
  late final Map<String, FieldReading> _readings = {
    for (final MapEntry(:key, :value) in widget.reading.fields.entries) widget.terms.fields[key]!.question: value,
  };
  late final Map<String, String?> _draft = {
    _typeKey: widget.testCode,
    for (final MapEntry(:key, :value) in _readings.entries) key: value.value,
  };

  List<Question> get _questions {
    final visible = _logic.visibility(_draft);
    return [
      for (final q in widget.form.questions.values)
        if (q.key != _typeKey && _readings.containsKey(q.key) && visible[q.key] == true) q,
    ];
  }

  Widget _box(String text, {required bool good}) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
    decoration: BoxDecoration(
      color: good ? AppColors.goodSoft : AppColors.warningSoft,
      borderRadius: BorderRadius.circular(AppRadii.field),
    ),
    child: StatusLine(
      color: good ? AppColors.good : AppColors.warning,
      icon: good ? Icons.check_circle_rounded : Icons.warning_rounded,
      text: text,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final questions = _questions;
    return AppScaffold(
      title: Text(l10n.scanCheckTitle),
      body: Column(
        children: [
          SizedBox(
            height: MediaQuery.sizeOf(context).height * .3,
            width: double.infinity,
            child: ColoredBox(
              color: Colors.black,
              child: InteractiveViewer(maxScale: 8, child: Image.file(widget.photo, fit: BoxFit.contain)),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSizes.gutter),
              children: [
                Text(l10n.scanCheckHint, style: theme.textTheme.bodyMedium),
                const SizedBox(height: 12),
                if (widget.idMatch case final match?)
                  _box(switch (match) {
                    PatientIdMatch.same => l10n.scanIdSame,
                    PatientIdMatch.different => l10n.scanIdDifferent(widget.hospitalId ?? ''),
                    PatientIdMatch.notFound => l10n.scanIdNotFound,
                  }, good: match == PatientIdMatch.same),
                for (final notice in widget.reading.notices) _box(scanNoticeText(l10n, notice), good: false),
                for (final q in questions)
                  Padding(
                    key: ValueKey(q.key),
                    padding: const EdgeInsets.only(bottom: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ScanMark(reading: _readings[q.key]!, value: _draft[q.key]),
                        QuestionTile(
                          question: q,
                          value: _draft[q.key],
                          values: _draft,
                          logic: _logic,
                          onAnswer: (q, value, {invalid = false}) => setState(() => _draft[q.key] = value),
                        ),
                      ],
                    ),
                  ),
                if (widget.readText case final pieces?)
                  ExpansionTile(
                    title: Text(l10n.scanReadText),
                    childrenPadding: const EdgeInsets.all(12),
                    expandedCrossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (pieces.isEmpty) Text(l10n.scanNothingRead),
                      for (final line in groupLines(pieces))
                        Text(
                          line.map((p) => '${p.text} (${(p.confidence * 100).round()}%)').join('   '),
                          style: theme.textTheme.bodySmall,
                        ),
                    ],
                  ),
              ],
            ),
          ),
          Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Colors.black26)),
            ),
            padding: const EdgeInsets.fromLTRB(AppSizes.gutter, 10, AppSizes.gutter, 12),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                    label: Text(l10n.cancel),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    key: const ValueKey('scan_matches'),
                    onPressed: () => Navigator.of(context).pop({for (final q in questions) q.key: ?_draft[q.key]}),
                    icon: const Icon(Icons.fact_check_rounded),
                    label: Text(l10n.scanMatches),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
