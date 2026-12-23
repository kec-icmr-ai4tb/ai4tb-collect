import 'package:material_ui/material_ui.dart';

import '../../core/db/app_database.dart';
import '../../core/db/lab_repository.dart';
import '../../core/forms/form_definition.dart';
import '../../core/i18n/app_localizations.dart';
import '../../core/labs/lab_cards.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui/app_icons.dart';
import '../visit/widgets/question_tile.dart';

/// Lab answers shown as coloured result chips.
const resultKeys = {'lab_result', 'lab_culture_result', 'lab_rif_resistance', 'lab_smear_grade', 'xray_read'};

enum ResultTone { found, notFound, other }

const _found = {
  'mtb_detected',
  'positive_mtb',
  'positive_ntm',
  'positive_type_not_written',
  'detected',
  'scanty',
  '1plus',
  '2plus',
  '3plus',
  'abnormal_tb',
};
const _notFound = {'mtb_not_detected', 'negative', 'not_detected', 'no_mtb', 'normal'};

ResultTone resultTone(String value) =>
    _found.contains(value) ? ResultTone.found : (_notFound.contains(value) ? ResultTone.notFound : ResultTone.other);

/// Colour, soft colour and icon of a result: red ＋ found, green − not found, amber otherwise.
(Color, Color, IconData) toneStyle(ResultTone tone) => switch (tone) {
  ResultTone.found => (AppColors.bad, AppColors.badSoft, Icons.add_circle_rounded),
  ResultTone.notFound => (AppColors.good, AppColors.goodSoft, Icons.remove_circle_rounded),
  ResultTone.other => (AppColors.warning, AppColors.warningSoft, Icons.error_rounded),
};

/// The icon of a test (cartridge test, microscope, culture tube, X-ray), from the forms.
IconData labCardIcon(LabCard card) => AppIcons.named(card.choice?.icon ?? 'labs');

/// The icon of a lab entry's test type, from the lab form.
IconData? labTestIcon(FormDefinition form, LabResultRow test) {
  final q = form.questionWithRole(QuestionRoles.labTestType);
  final choice = q?.choice(decodeAnswers(test.answers)[q.key]);
  return choice?.icon == null ? null : AppIcons.named(choice!.icon!);
}

String labCardName(AppLocalizations l10n, String lang, LabCard card) =>
    card.choice == null ? card.testCode : choiceLabel(l10n, card.choice!, lang);

/// The words of a warning (never blocking).
String labWarningText(AppLocalizations l10n, String lang, LabWarning w) => switch (w.kind) {
  LabWarningKind.positiveButNotTb => l10n.labWarnPositiveNotTb,
  LabWarningKind.confirmedWithoutPositive => l10n.labWarnConfirmedNoPositive,
  LabWarningKind.testsWaiting => l10n.labWarnWaiting(w.cards.map((c) => labCardName(l10n, lang, c)).join(', ')),
};

/// A lab result as a chip: colour, icon and words together (never colour alone).
class ResultChip extends StatelessWidget {
  const ResultChip({super.key, required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final (fg, bg, icon) = toneStyle(resultTone(value));
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadii.chip),
        border: Border.all(color: fg),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 20, color: fg),
          const SizedBox(width: 6),
          Flexible(
            child: Text(label, style: Theme.of(context).textTheme.labelLarge?.copyWith(color: fg)),
          ),
        ],
      ),
    );
  }
}

/// An amber box with a warning. Warnings never block saving.
class LabWarningBox extends StatelessWidget {
  const LabWarningBox({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: AppColors.warningSoft,
      borderRadius: BorderRadius.circular(AppRadii.field),
      border: Border.all(color: AppColors.warning),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.warning_amber_rounded, color: AppColors.warning),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
        ),
      ],
    ),
  );
}

/// Waiting for report / Entered / Not done.
class CardStatusChip extends StatelessWidget {
  const CardStatusChip({super.key, required this.status});

  final LabCardStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (text, fg, bg, icon) = switch (status) {
      LabCardStatus.waiting => (
        l10n.labCardWaiting,
        AppColors.warning,
        AppColors.warningSoft,
        AppIcons.named('report_waiting'),
      ),
      LabCardStatus.entered => (l10n.labCardEntered, AppColors.good, AppColors.goodSoft, Icons.check_circle_rounded),
      LabCardStatus.notDone => (l10n.labCardNotDone, AppColors.inkSoft, AppColors.ground, AppIcons.named('not_done')),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppRadii.chip)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: fg),
          const SizedBox(width: 6),
          Text(text, style: Theme.of(context).textTheme.labelLarge?.copyWith(color: fg)),
        ],
      ),
    );
  }
}
