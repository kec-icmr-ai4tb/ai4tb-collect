import 'package:material_ui/material_ui.dart';

import '../../core/i18n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../visit/widgets/visit_parts.dart';
import 'lab_widgets.dart';

/// One line of the read-back: a question and its answer in words. [code] is the stored
/// answer, when it is a result (shown big and coloured).
typedef ReadbackLine = ({String label, String value, String? code});

/// Full-screen check before a lab result is saved: the report as entered, in big words,
/// next to the participant's study ID and hospital ID. Returns true for "Correct, save".
class LabReadbackScreen extends StatelessWidget {
  const LabReadbackScreen({
    super.key,
    required this.title,
    required this.icon,
    required this.studyId,
    required this.hospitalId,
    required this.lines,
    this.changes = const [],
    this.reasonLine,
    this.warnings = const [],
  });

  final String title;
  final IconData icon;
  final String studyId;
  final String? hospitalId;
  final List<ReadbackLine> lines;

  /// For a change: "Result: Negative → Positive".
  final List<String> changes;
  final String? reasonLine;
  final List<String> warnings;

  static Future<bool> show(BuildContext context, LabReadbackScreen screen) async =>
      await Navigator.of(context).push<bool>(MaterialPageRoute(fullscreenDialog: true, builder: (_) => screen)) ??
      false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: AppColors.ground,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(l10n.readbackTitle),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppSizes.gutter),
                children: [
                  StudyIdCard(studyId: studyId, showHint: false, hospitalId: hospitalId),
                  Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(color: AppColors.labsSoft, borderRadius: BorderRadius.circular(14)),
                        child: Icon(icon, color: AppColors.labs, size: 30),
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: Text(title, style: theme.textTheme.headlineSmall)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  for (final line in lines) _Line(line: line),
                  if (changes.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(l10n.readbackChanges, style: theme.textTheme.titleMedium),
                    for (final c in changes)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(c, style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700)),
                      ),
                  ],
                  if (reasonLine != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      reasonLine!,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppColors.warning,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                  if (warnings.isNotEmpty) const SizedBox(height: 12),
                  for (final w in warnings) LabWarningBox(text: w),
                  const SizedBox(height: 8),
                  Text(l10n.readbackAsk, style: theme.textTheme.titleMedium, textAlign: TextAlign.center),
                ],
              ),
            ),
            Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(AppSizes.gutter, 10, AppSizes.gutter, 12),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      key: const ValueKey('readback_back'),
                      onPressed: () => Navigator.pop(context, false),
                      icon: const Icon(Icons.arrow_back_rounded),
                      label: Text(l10n.readbackBack),
                      style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(64)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      key: const ValueKey('readback_save'),
                      onPressed: () => Navigator.pop(context, true),
                      icon: const Icon(Icons.check_rounded),
                      label: Text(l10n.readbackSave),
                      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(64)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.line});

  final ReadbackLine line;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final code = line.code;
    final style = code == null ? null : toneStyle(resultTone(code));
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: style?.$2 ?? AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: style?.$1 ?? AppColors.line, width: style == null ? 1 : 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(line.label, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 2),
          Row(
            children: [
              if (style != null) ...[Icon(style.$3, color: style.$1, size: 34), const SizedBox(width: 8)],
              Expanded(
                child: Text(
                  line.value,
                  style: (style == null ? theme.textTheme.titleLarge : theme.textTheme.headlineMedium)?.copyWith(
                    color: style?.$1 ?? AppColors.ink,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
