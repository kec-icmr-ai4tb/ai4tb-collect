import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:two_dimensional_scrollables/two_dimensional_scrollables.dart';

import '../../core/export/dataset_exporter.dart';
import '../../core/forms/form_definition.dart';
import '../../core/forms/form_providers.dart';
import '../../core/i18n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui/app_icons.dart';
import '../../core/ui/app_scaffold.dart';
import '../../core/ui/empty_state.dart';
import '../../core/ui/illustrations.dart';
import '../../core/ui/motion.dart';
import '../export/export_providers.dart';
import '../visit/widgets/question_tile.dart';
import '../visit/widgets/visit_parts.dart';
import 'dataset_columns.dart';
import 'dataset_providers.dart';
import 'dataset_summary.dart';

/// "Dataset": the finished visits as they will be exported, as a summary with bars
/// and as a table. Read-only; identifiers are never shown.
class DatasetScreen extends ConsumerStatefulWidget {
  const DatasetScreen({super.key});

  @override
  ConsumerState<DatasetScreen> createState() => _DatasetScreenState();
}

class _DatasetScreenState extends ConsumerState<DatasetScreen> {
  bool? _test;
  bool _table = false;

  void _refresh() {
    ref.invalidate(datasetTableProvider);
    ref.invalidate(storageUseProvider);
    ref.invalidate(exportPreviewProvider);
  }

  Future<void> _open(String visitId) async {
    await context.push('/records/$visitId');
    if (mounted) _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final study = ref.watch(exportPreviewProvider(false)).value;
    final testPreview = ref.watch(exportPreviewProvider(true)).value;
    final visitForm = ref.watch(visitFormProvider).value;
    final labForm = ref.watch(labFormProvider).value;
    if (study == null || testPreview == null || visitForm == null || labForm == null) {
      return AppScaffold(
        title: Text(l10n.datasetTitle),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    final test = _test ?? (study.participants == 0 && testPreview.participants > 0);
    final table = ref.watch(datasetTableProvider(test)).value;
    final storage = ref.watch(storageUseProvider(test)).value;

    final Widget content;
    if (table == null) {
      content = const Center(child: CircularProgressIndicator());
    } else if (table.rows.isEmpty) {
      content = ListView(
        padding: const EdgeInsets.all(AppSizes.gutter),
        children: [
          EmptyState(picture: Illustrations.noRecords, message: l10n.datasetEmpty),
          if (table.unfinished > 0) Text(l10n.datasetUnfinishedNote(table.unfinished), textAlign: TextAlign.center),
        ],
      );
    } else if (_table) {
      content = _TableView(key: ValueKey(test), table: table, groups: datasetGroups(visitForm, labForm), onOpen: _open);
    } else {
      content = _SummaryView(
        table: table,
        summary: DatasetSummary.of(table, visitForm: visitForm, labForm: labForm, now: DateTime.now()),
        storage: storage,
        visitForm: visitForm,
        labForm: labForm,
      );
    }

    final chipStyle = Theme.of(context).textTheme.labelLarge?.copyWith(fontSize: 17);
    return AppScaffold(
      title: Text(l10n.datasetTitle),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSizes.gutter, 12, AppSizes.gutter, 0),
            child: SegmentedButton<bool>(
              key: const ValueKey('dataset_view'),
              showSelectedIcon: false,
              style: SegmentedButton.styleFrom(
                minimumSize: const Size.fromHeight(AppSizes.touchTarget),
                textStyle: chipStyle,
                selectedBackgroundColor: AppColors.primary,
                selectedForegroundColor: Colors.white,
              ),
              segments: [
                ButtonSegment(
                  value: false,
                  icon: const Icon(Icons.insights_rounded),
                  label: Text(l10n.datasetTabSummary),
                ),
                ButtonSegment(value: true, icon: Icon(AppIcons.named('table')), label: Text(l10n.datasetTabTable)),
              ],
              selected: {_table},
              onSelectionChanged: (s) => setState(() => _table = s.first),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSizes.gutter, 8, AppSizes.gutter, 4),
            child: Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                ChoiceChip(
                  label: Text(l10n.exportStudyData('${study.participants}'), style: const TextStyle(fontSize: 17)),
                  selected: !test,
                  onSelected: (_) => setState(() => _test = false),
                  materialTapTargetSize: MaterialTapTargetSize.padded,
                ),
                ChoiceChip(
                  label: Text(l10n.exportTestData('${testPreview.participants}'), style: const TextStyle(fontSize: 17)),
                  selected: test,
                  onSelected: (_) => setState(() => _test = true),
                  materialTapTargetSize: MaterialTapTargetSize.padded,
                ),
              ],
            ),
          ),
          Expanded(child: content),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- Summary

class _SummaryView extends StatelessWidget {
  const _SummaryView({
    required this.table,
    required this.summary,
    required this.storage,
    required this.visitForm,
    required this.labForm,
  });

  final DatasetTable table;
  final DatasetSummary summary;
  final StorageUse? storage;
  final FormDefinition visitForm;
  final FormDefinition labForm;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final s = summary;
    final total = s.inDataset;

    String Function(TallyItem) labeller(Question? q, {String? unit}) =>
        (item) => switch (item.key) {
          TallyKeys.notAnswered => l10n.notAnsweredValue,
          TallyKeys.pending => l10n.valueLabPending,
          _ => switch (q?.choices.where((c) => c.value == item.key).firstOrNull) {
            final c? => choiceLabel(l10n, c, lang),
            null => unit == null ? item.key : '${item.key} $unit',
          },
        };

    final cohortQ = visitForm.questionWithRole(QuestionRoles.cohort);
    final sexQ = visitForm.questionWithRole(QuestionRoles.sex);
    final ageQ = visitForm.questionWithRole(QuestionRoles.age);
    final classQ = labForm.questionWithRole(QuestionRoles.finalClassification);

    final cards = <Widget>[
      _StatGrid(
        tiles: [
          _Stat(l10n.statParticipants, total, null, AppIcons.named('people')),
          _Stat(l10n.statCough, s.coughUsable, total, AppIcons.named('mic')),
          _Stat(l10n.statXray, s.xray, total, AppIcons.named('step_xray')),
          _Stat(l10n.statClassified, s.classified, total, AppIcons.named('verified')),
        ],
      ),
      _ChartCard(
        title: l10n.datasetComplete,
        icon: AppIcons.named('step_review'),
        children: [
          _Bar(label: l10n.completeCough, count: s.coughUsable, total: total),
          if (s.coughFlagged > 0) _Note(l10n.completeCoughFlagged(s.coughFlagged)),
          if (s.noAudioConsent > 0) _Note(l10n.completeNoAudioConsent(s.noAudioConsent)),
          _Bar(label: l10n.completeXray, count: s.xray, total: total),
          _Bar(label: l10n.completeLabTest, count: s.labTested, total: total),
          _Bar(label: l10n.completeClassified, count: s.classified, total: total),
        ],
      ),
      if (cohortQ != null && s.cohort.isNotEmpty)
        _TallyCard(
          title: cohortQ.label.of(lang),
          icon: AppIcons.named('group'),
          items: s.cohort,
          total: total,
          label: labeller(cohortQ),
        ),
      if (sexQ != null && s.sex.isNotEmpty)
        _TallyCard(
          title: sexQ.label.of(lang),
          icon: AppIcons.named('sex'),
          items: s.sex,
          total: total,
          label: labeller(sexQ),
        ),
      if (ageQ != null && s.age.isNotEmpty)
        _TallyCard(
          title: ageQ.label.of(lang),
          icon: AppIcons.named('age'),
          items: s.age,
          total: total,
          label: labeller(null, unit: ageQ.unit?.of(lang)),
        ),
      if (classQ != null && s.classification.isNotEmpty)
        _TallyCard(
          title: classQ.label.of(lang),
          icon: AppIcons.named('labs'),
          items: s.classification,
          total: total,
          label: labeller(classQ),
        ),
      _ChartCard(
        title: l10n.datasetPerWeek,
        icon: AppIcons.named('calendar'),
        children: [_WeekColumns(weeks: s.weeks)],
      ),
      if (storage case final st?) _StorageCard(storage: st, participants: s.finished),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSizes.gutter, 8, AppSizes.gutter, 24),
      children: [
        Text(l10n.datasetIntro, style: theme.textTheme.bodySmall),
        if (s.excluded > 0 || table.unfinished > 0) ...[
          const SizedBox(height: 8),
          InfoBox(
            children: [
              if (s.excluded > 0) Text(l10n.datasetExcludedNote(s.excluded), style: theme.textTheme.bodyMedium),
              if (table.unfinished > 0)
                Text(l10n.datasetUnfinishedNote(table.unfinished), style: theme.textTheme.bodyMedium),
            ],
          ),
        ],
        const SizedBox(height: 12),
        for (final (i, card) in cards.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Rise(index: i, child: card),
          ),
      ],
    );
  }
}

class _Stat {
  const _Stat(this.label, this.value, this.total, this.icon);

  final String label;
  final int value;

  /// Null: no "of …" line.
  final int? total;
  final IconData icon;
}

class _StatGrid extends StatelessWidget {
  const _StatGrid({required this.tiles});

  final List<_Stat> tiles;

  @override
  Widget build(BuildContext context) {
    final rows = [for (var i = 0; i < tiles.length; i += 2) tiles.skip(i).take(2).toList()];
    return Column(
      children: [
        for (final (i, row) in rows.indexed) ...[
          if (i > 0) const SizedBox(height: 10),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (j, tile) in row.indexed) ...[
                  if (j > 0) const SizedBox(width: 10),
                  Expanded(child: _StatTile(stat: tile)),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.stat});

  final _Stat stat;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final total = stat.total;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.button),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: CountUp(value: stat.value, style: theme.textTheme.headlineMedium?.copyWith(fontSize: 30)),
              ),
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(color: AppColors.primarySoft, borderRadius: BorderRadius.circular(12)),
                child: Icon(stat.icon, color: AppColors.primary, size: 22),
              ),
            ],
          ),
          Text(
            stat.label,
            style: theme.textTheme.bodySmall?.copyWith(color: AppColors.ink, fontWeight: FontWeight.w600),
          ),
          if (total != null)
            Text(l10n.statOfTotal(total, _percent(stat.value, total)), style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}

int _percent(int count, int total) => total == 0 ? 0 : (100 * count / total).round();

class _ChartCard extends StatelessWidget {
  const _ChartCard({required this.title, required this.icon, required this.children});

  final String title;
  final IconData icon;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(icon, color: AppColors.primary, size: 22),
                const SizedBox(width: 8),
                Expanded(child: Text(title, style: theme.textTheme.titleSmall)),
              ],
            ),
            const SizedBox(height: 6),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _TallyCard extends StatelessWidget {
  const _TallyCard({
    required this.title,
    required this.icon,
    required this.items,
    required this.total,
    required this.label,
  });

  final String title;
  final IconData icon;
  final List<TallyItem> items;
  final int total;
  final String Function(TallyItem) label;

  @override
  Widget build(BuildContext context) => _ChartCard(
    title: title,
    icon: icon,
    children: [
      for (final item in items)
        _Bar(
          label: label(item),
          count: item.count,
          total: total,
          muted: item.key == TallyKeys.notAnswered || item.key == TallyKeys.pending,
        ),
    ],
  );
}

/// One labelled bar: the name and "count · percent" above, the bar below (share of [total]).
class _Bar extends StatelessWidget {
  const _Bar({required this.label, required this.count, required this.total, this.muted = false});

  final String label;
  final int count;
  final int total;

  /// "Not answered" and "pending" bars are grey, so the answers stand out.
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final fraction = total == 0 ? 0.0 : (count / total).clamp(0.0, 1.0);
    final value = l10n.countPercent(count, _percent(count, total));
    return Semantics(
      label: '$label: $value',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.only(top: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(child: Text(label, style: theme.textTheme.bodyMedium)),
                const SizedBox(width: 8),
                Text(value, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
              ],
            ),
            const SizedBox(height: 4),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: fraction),
              duration: Motion.off(context) ? Duration.zero : Motion.rise,
              curve: Curves.easeOutCubic,
              builder: (context, f, _) => LayoutBuilder(
                builder: (context, box) => Container(
                  height: 12,
                  decoration: BoxDecoration(color: AppColors.primarySoft, borderRadius: BorderRadius.circular(4)),
                  alignment: Alignment.centerLeft,
                  child: Container(
                    width: box.maxWidth * f,
                    decoration: BoxDecoration(
                      color: muted ? AppColors.inkSoft.withValues(alpha: 0.45) : AppColors.primary,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 4),
    child: Text(text, style: Theme.of(context).textTheme.bodySmall),
  );
}

/// Finished visits per week as columns, the count on top of each.
class _WeekColumns extends StatelessWidget {
  const _WeekColumns({required this.weeks});

  final List<({DateTime start, int count})> weeks;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final most = weeks.fold(0, (m, w) => w.count > m ? w.count : m);
    const height = 110.0;
    final day = DateFormat('d', 'en');
    final month = DateFormat('MMM', 'en');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.datasetPerWeekHint, style: theme.textTheme.bodySmall),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (final (i, w) in weeks.indexed)
              Expanded(
                child: Semantics(
                  label: '${DateFormat('d MMM', 'en').format(w.start)}: ${w.count}',
                  excludeSemantics: true,
                  child: Column(
                    children: [
                      Text(
                        '${w.count}',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: w.count == 0 ? AppColors.inkSoft : AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Container(
                        width: 22,
                        height: most == 0 ? 2 : (2 + (height - 2) * w.count / most),
                        decoration: BoxDecoration(
                          color: w.count == 0 ? AppColors.line : AppColors.primary,
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                        ),
                      ),
                      Container(height: 1, color: AppColors.lineStrong),
                      const SizedBox(height: 4),
                      Text(
                        i == weeks.length - 1
                            ? l10n.datasetThisWeek
                            : '${day.format(w.start)}\n${month.format(w.start)}',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: i == weeks.length - 1 ? AppColors.primary : AppColors.inkSoft,
                          height: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _StorageCard extends StatelessWidget {
  const _StorageCard({required this.storage, required this.participants});

  final StorageUse storage;
  final int participants;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    Widget line(String label, int bytes, {bool bold = false}) {
      final style = theme.textTheme.bodyMedium?.copyWith(fontWeight: bold ? FontWeight.w700 : null);
      return Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Row(
          children: [
            Expanded(child: Text(label, style: style)),
            const SizedBox(width: 8),
            Text(formatBytes(bytes), style: style),
          ],
        ),
      );
    }

    return _ChartCard(
      title: l10n.datasetStorage,
      icon: AppIcons.named('file'),
      children: [
        line(l10n.storageRecordings(storage.recordingCount), storage.recordingBytes),
        line(l10n.storageXrays(storage.xrayCount), storage.xrayBytes),
        line(l10n.storageExports(storage.exportCount), storage.exportBytes),
        const Divider(height: 20),
        line(l10n.storageTotal, storage.totalBytes, bold: true),
        if (participants > 0) _Note(l10n.storagePerParticipant(formatBytes(storage.mediaBytes ~/ participants))),
      ],
    );
  }
}

// ---------------------------------------------------------------- Table

class _TableView extends StatefulWidget {
  const _TableView({super.key, required this.table, required this.groups, required this.onOpen});

  final DatasetTable table;
  final List<ColumnGroup> groups;
  final ValueChanged<String> onOpen;

  @override
  State<_TableView> createState() => _TableViewState();
}

class _TableViewState extends State<_TableView> {
  int _group = 0;
  String? _sortKey;
  bool _ascending = true;

  void _sort(DatasetColumn column) => setState(() {
    if (_sortKey == column.key) {
      _ascending = !_ascending;
    } else {
      _sortKey = column.key;
      _ascending = true;
    }
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final scale = MediaQuery.textScalerOf(context).scale(10) / 10;
    final group = widget.groups[_group.clamp(0, widget.groups.length - 1)];
    final columns = group.columns;

    final rows = [...widget.table.rows];
    final sortColumn = columns.where((c) => c.key == _sortKey).firstOrNull;
    if (sortColumn != null) {
      rows.sort((a, b) => compareCells(sortColumn, a[sortColumn.key], b[sortColumn.key], ascending: _ascending));
    }

    final headerStyle = theme.textTheme.labelMedium?.copyWith(
      color: AppColors.primaryDark,
      fontWeight: FontWeight.w700,
    );
    final cellStyle = theme.textTheme.bodyMedium?.copyWith(fontSize: 17);

    Widget headerCell(String text, {DatasetColumn? column}) {
      final sorted = column != null && column.key == _sortKey;
      return Semantics(
        button: column != null,
        child: InkWell(
          onTap: column == null ? null : () => _sort(column),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: Row(
              children: [
                Expanded(
                  child: Text(text, maxLines: 3, overflow: TextOverflow.ellipsis, style: headerStyle),
                ),
                if (sorted)
                  Icon(
                    _ascending ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
                    size: 18,
                    color: AppColors.primaryDark,
                  ),
              ],
            ),
          ),
        ),
      );
    }

    Widget dataCell(Map<String, String?> row, DatasetColumn column) {
      final cell = cellText(l10n, lang, column, row[column.key]);
      final style = switch (cell.tone) {
        CellTone.normal => cellStyle,
        CellTone.notAsked => cellStyle?.copyWith(color: AppColors.lineStrong, fontWeight: FontWeight.w700),
        CellTone.notAnswered => cellStyle?.copyWith(color: AppColors.inkSoft, fontStyle: FontStyle.italic),
      };
      final iconColour = switch (row[column.key]) {
        AnswerCodes.yes => AppColors.primary,
        AnswerCodes.dontKnow => AppColors.warning,
        _ => AppColors.inkSoft,
      };
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Row(
          children: [
            if (cell.icon != null) ...[Icon(cell.icon, size: 18, color: iconColour), const SizedBox(width: 4)],
            Flexible(
              child: Text(
                cell.text,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: column.numeric ? TextAlign.end : TextAlign.start,
                style: style,
              ),
            ),
          ],
        ),
      );
    }

    Widget idCell(Map<String, String?> row) {
      final excluded = row[ManifestColumns.excluded] == AnswerCodes.yes;
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              row[ManifestColumns.studyId] ?? '',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: cellStyle?.copyWith(fontWeight: FontWeight.w700, color: AppColors.primary),
            ),
            if (excluded)
              Row(
                children: [
                  const Icon(Icons.block, size: 14, color: AppColors.bad),
                  const SizedBox(width: 3),
                  Flexible(
                    child: Text(
                      l10n.recordStatusExcluded,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(color: AppColors.bad),
                    ),
                  ),
                ],
              ),
          ],
        ),
      );
    }

    const line = BorderSide(color: AppColors.line);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: AppSizes.touchTarget * scale.clamp(1.0, 1.6),
          child: ListView.separated(
            key: const ValueKey('dataset_groups'),
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.gutter),
            itemCount: widget.groups.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, i) {
              final g = widget.groups[i];
              return Center(
                child: ChoiceChip(
                  key: ValueKey('group_${g.id}'),
                  avatar: Icon(g.icon, size: 20),
                  label: Text(g.label(l10n, lang), style: const TextStyle(fontSize: 17)),
                  selected: i == _group,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _group = i),
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSizes.gutter, 2, AppSizes.gutter, 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.tableRows(rows.length), style: theme.textTheme.bodySmall?.copyWith(color: AppColors.ink)),
              Text(l10n.tableKey, style: theme.textTheme.bodySmall),
            ],
          ),
        ),
        Expanded(
          child: DecoratedBox(
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.lineStrong)),
            ),
            child: TableView.builder(
              key: ValueKey(group.id),
              pinnedRowCount: 1,
              pinnedColumnCount: 1,
              rowCount: rows.length + 1,
              columnCount: columns.length + 1,
              columnBuilder: (i) => TableSpan(
                extent: FixedTableSpanExtent((i == 0 ? 130 : columns[i - 1].width) * scale),
                foregroundDecoration: TableSpanDecoration(
                  border: TableSpanBorder(
                    trailing: i == 0 ? const BorderSide(color: AppColors.lineStrong, width: 2) : line,
                  ),
                ),
              ),
              rowBuilder: (i) {
                final excluded = i > 0 && rows[i - 1][ManifestColumns.excluded] == AnswerCodes.yes;
                return TableSpan(
                  extent: FixedTableSpanExtent((i == 0 ? 76 : 62) * scale),
                  backgroundDecoration: TableSpanDecoration(
                    color: i == 0
                        ? AppColors.primarySoft
                        : excluded
                        ? AppColors.badSoft
                        : (i.isEven ? AppColors.ground : AppColors.surface),
                    border: const TableSpanBorder(trailing: line),
                  ),
                );
              },
              cellBuilder: (context, v) {
                if (v.row == 0) {
                  return TableViewCell(
                    child: v.column == 0
                        ? headerCell(l10n.tableStudyId)
                        : headerCell(columns[v.column - 1].label(l10n, lang), column: columns[v.column - 1]),
                  );
                }
                final row = rows[v.row - 1];
                final child = v.column == 0 ? idCell(row) : dataCell(row, columns[v.column - 1]);
                return TableViewCell(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: row[ManifestColumns.visitId] == null
                        ? null
                        : () => widget.onOpen(row[ManifestColumns.visitId]!),
                    child: Align(alignment: AlignmentDirectional.centerStart, child: child),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
