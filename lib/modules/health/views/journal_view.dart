import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/core/utils/app_formatters.dart';
import '../../../app/core/utils/day_key.dart';
import '../../../app/core/utils/health_format.dart';
import '../../../app/core/widgets/confirm_dialog.dart';
import '../../../app/core/widgets/section_card.dart';
import '../../../app/core/widgets/state_views.dart';
import '../../../app/core/widgets/trend_charts.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../data/models/health.dart';
import '../journal_controller.dart';

class JournalView extends StatelessWidget {
  const JournalView({super.key});

  @override
  Widget build(BuildContext context) {
    Get.find<JournalController>();
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text('journal_title'.tr),
          bottom: TabBar(
            tabs: [
              Tab(key: const ValueKey('journal_tab_entry'), text: 'journal_tab_entry'.tr),
              Tab(key: const ValueKey('journal_tab_trends'), text: 'journal_tab_trends'.tr),
            ],
          ),
        ),
        body: const TabBarView(children: [_EntryTab(), _TrendsTab()]),
      ),
    );
  }

  static String metricValue(JournalEntry entry, JournalMetric metric) =>
      metric.isRating ? HealthFormat.rating(entry[metric]) : HealthFormat.sleep(entry[metric]);
}

class _EntryTab extends StatelessWidget {
  const _EntryTab();

  @override
  Widget build(BuildContext context) {
    return ListView(
      key: const ValueKey('journal_entry_list'),
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.xl),
      children: const [_DateBar(), SizedBox(height: AppSpacing.md), _EntryForm()],
    );
  }
}

class _DateBar extends StatelessWidget {
  const _DateBar();

  Future<void> _pickDate(BuildContext context, JournalController controller) async {
    final today = DayKey.toDate(controller.todayKey);
    final picked = await showDatePicker(
      context: context,
      initialDate: DayKey.toDate(controller.dayKey),
      firstDate: DateTime(today.year - 5),
      lastDate: today,
    );
    if (picked != null) controller.setDay(DayKey.fromDate(picked));
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<JournalController>(
      id: JournalController.dateId,
      builder: (controller) {
        final isToday = controller.dayKey == controller.todayKey;
        return Row(
          children: [
            IconButton(
              key: const ValueKey('journal_prev_day'),
              tooltip: 'diary_previous_day'.tr,
              icon: const Icon(Icons.chevron_left),
              onPressed: controller.previousDay,
            ),
            Expanded(
              child: TextButton(
                key: const ValueKey('journal_pick_date'),
                onPressed: () => _pickDate(context, controller),
                child: Text(
                  isToday ? 'diary_today'.tr : AppFormatters.dayKey(controller.dayKey),
                  key: const ValueKey('journal_date_label'),
                ),
              ),
            ),
            IconButton(
              key: const ValueKey('journal_next_day'),
              tooltip: 'diary_next_day'.tr,
              icon: const Icon(Icons.chevron_right),
              onPressed: controller.canGoNext ? controller.nextDay : null,
            ),
          ],
        );
      },
    );
  }
}

class _EntryForm extends StatelessWidget {
  const _EntryForm();

  Future<void> _delete(JournalController controller) async {
    if (await ConfirmDialog.confirmDelete()) await controller.deleteDay(controller.dayKey);
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<JournalController>(
      id: JournalController.entryId,
      builder: (controller) {
        if (controller.isLoading) {
          return const Padding(padding: EdgeInsets.all(AppSpacing.xl), child: LoadingView());
        }
        final error = controller.errorKey;
        if (error != null) return ErrorStateView(message: error.tr, onRetry: controller.loadEntry);
        final theme = Theme.of(context);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('journal_rating_hint'.tr, style: theme.textTheme.bodySmall),
            const SizedBox(height: AppSpacing.sm),
            for (final metric in JournalController.ratingMetrics) _RatingRow(metric: metric, controller: controller),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              key: const ValueKey('journal_sleep_field'),
              controller: controller.sleepController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              autovalidateMode: AutovalidateMode.onUserInteraction,
              validator: (value) => controller.validateSleep(value)?.tr,
              decoration: InputDecoration(
                labelText: 'journal_sleepHours'.tr,
                suffixText: 'unit_hours'.tr,
                prefixIcon: const Icon(Icons.bedtime_outlined),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              key: const ValueKey('journal_notes_field'),
              controller: controller.notesController,
              minLines: 2,
              maxLines: 5,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              validator: (value) => controller.validateNotes(value)?.tr,
              decoration: InputDecoration(labelText: 'food_notes_label'.tr, alignLabelWithHint: true),
            ),
            const SizedBox(height: AppSpacing.lg),
            FilledButton.icon(
              key: const ValueKey('journal_save'),
              onPressed: controller.isSaving ? null : controller.save,
              icon: const Icon(Icons.check),
              label: Text('action_save'.tr),
            ),
            if (controller.saved != null) ...[
              const SizedBox(height: AppSpacing.sm),
              TextButton.icon(
                key: const ValueKey('journal_delete'),
                onPressed: () => _delete(controller),
                icon: const Icon(Icons.delete_outline),
                label: Text('journal_delete_day'.tr),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _RatingRow extends StatelessWidget {
  const _RatingRow({required this.metric, required this.controller});

  final JournalMetric metric;
  final JournalController controller;

  @override
  Widget build(BuildContext context) {
    final selected = controller.rating(metric);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(metric.labelKey.tr, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            children: [
              for (var score = JournalEntry.minRating; score <= JournalEntry.maxRating; score++)
                ChoiceChip(
                  key: ValueKey('journal_${metric.name}_$score'),
                  label: Text(AppFormatters.number(score)),
                  selected: selected == score,
                  showCheckmark: false,
                  onSelected: (_) => controller.setRating(metric, score),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TrendsTab extends StatelessWidget {
  const _TrendsTab();

  @override
  Widget build(BuildContext context) {
    return GetBuilder<JournalController>(
      id: JournalController.historyId,
      builder: (controller) {
        final history = controller.history;
        return ListView.builder(
          key: const ValueKey('journal_history_list'),
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.xl),
          itemCount: history.length + 3,
          itemBuilder: (context, index) {
            if (index == 0) return const _TrendsCard();
            if (index == 1) {
              return Padding(
                padding: const EdgeInsets.only(top: AppSpacing.lg, bottom: AppSpacing.sm),
                child: Text('journal_history'.tr, style: Theme.of(context).textTheme.titleMedium),
              );
            }
            if (index == history.length + 2) {
              if (controller.historyLoading) return const LoadingView();
              if (history.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Text('journal_empty'.tr, key: const ValueKey('journal_empty'), textAlign: TextAlign.center),
                );
              }
              if (!controller.hasMore) return const SizedBox.shrink();
              return Center(
                child: TextButton(
                  key: const ValueKey('journal_load_more'),
                  onPressed: controller.isLoadingMore ? null : controller.loadMore,
                  child: Text('action_load_more'.tr),
                ),
              );
            }
            return _HistoryTile(entry: history[index - 2], controller: controller);
          },
        );
      },
    );
  }
}

class _TrendsCard extends StatelessWidget {
  const _TrendsCard();

  @override
  Widget build(BuildContext context) {
    return GetBuilder<JournalController>(
      id: JournalController.trendsId,
      builder: (controller) {
        final theme = Theme.of(context);
        final trends = controller.trends;
        return SectionCard(
          key: const ValueKey('journal_trends'),
          title: 'journal_trends'.tr,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              RangeSelector(ranges: JournalController.ranges, selected: controller.range, onSelected: controller.setRange),
              const SizedBox(height: AppSpacing.md),
              Text(
                'journal_logged_days'.trParams({
                  'count': AppFormatters.number(trends.loggedDays),
                  'total': AppFormatters.number(trends.rangeDays),
                }),
                key: const ValueKey('journal_logged_days'),
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: AppSpacing.sm),
              for (final metric in JournalMetric.values) _AverageLine(metric: metric, average: trends.average(metric)),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final metric in JournalMetric.values)
                    ChoiceChip(
                      key: ValueKey('journal_metric_${metric.name}'),
                      label: Text(metric.labelKey.tr),
                      selected: controller.metric == metric,
                      showCheckmark: false,
                      onSelected: (_) => controller.setMetric(metric),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              TrendLineChart(
                key: const ValueKey('journal_chart'),
                points: controller.chartPoints,
                startDayKey: controller.rangeStart,
                endDayKey: controller.todayKey,
                color: AppColors.of(context).protein,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _AverageLine extends StatelessWidget {
  const _AverageLine({required this.metric, required this.average});

  final JournalMetric metric;
  final JournalMetricAverage average;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final value = metric.isRating ? HealthFormat.rating(average.average) : HealthFormat.sleep(average.average);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(child: Text(metric.labelKey.tr, style: theme.textTheme.bodyMedium)),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              value,
              key: ValueKey('journal_avg_${metric.name}'),
              textAlign: TextAlign.end,
              style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  const _HistoryTile({required this.entry, required this.controller});

  final JournalEntry entry;
  final JournalController controller;

  String _summary() {
    final parts = [
      for (final metric in JournalMetric.values)
        if (entry[metric] != null) '${metric.labelKey.tr}: ${JournalView.metricValue(entry, metric)}',
    ];
    final notes = entry.notes;
    if (notes != null) parts.add(notes);
    return parts.join(' · ');
  }

  Future<void> _delete() async {
    if (await ConfirmDialog.confirmDelete()) await controller.deleteDay(entry.dayKey);
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      key: ValueKey('journal_day_${entry.dayKey}'),
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.event_note_outlined),
      title: Text(AppFormatters.dayKey(entry.dayKey)),
      subtitle: Text(_summary(), maxLines: 3, overflow: TextOverflow.ellipsis),
      onTap: () {
        controller.setDay(entry.dayKey);
        DefaultTabController.of(context).animateTo(0);
      },
      trailing: IconButton(
        key: ValueKey('journal_day_delete_${entry.dayKey}'),
        tooltip: 'action_delete'.tr,
        icon: const Icon(Icons.delete_outline),
        onPressed: _delete,
      ),
    );
  }
}
