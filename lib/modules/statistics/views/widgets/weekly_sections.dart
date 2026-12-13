import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/constants/app_enums.dart';
import '../../../../app/core/services/unit_converter.dart';
import '../../../../app/core/utils/app_formatters.dart';
import '../../../../app/core/utils/body_format.dart';
import '../../../../app/core/utils/health_format.dart';
import '../../../../app/core/utils/nutrition_format.dart';
import '../../../../app/core/widgets/section_card.dart';
import '../../../../app/core/widgets/trend_charts.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../data/models/body_tracking.dart';
import '../../../../data/models/health.dart';
import '../../../../data/models/nutrients.dart';
import '../../../../data/models/statistics.dart';
import '../../../../data/models/weekly_report.dart';
import 'statistics_gap.dart';
import 'statistics_line.dart';
import 'statistics_note.dart';
import 'weekly_parts.dart';

abstract final class WeeklySections {
  static const List<NutrientKey> macros = [NutrientKey.protein, NutrientKey.carbs, NutrientKey.fat, NutrientKey.fiber];

  static List<Widget> build(BuildContext context, WeeklyReport report) => [
        _Overview(report: report),
        _Calories(report: report),
        _Macros(report: report),
        _Days(report: report),
        _Water(report: report),
        _Steps(report: report),
        _Weight(report: report),
        _Measurements(report: report),
        _Fasting(report: report),
        _Journal(report: report),
        _Meals(report: report),
        _TopFoods(report: report),
        _Plan(report: report),
      ];
}

class _Section extends StatelessWidget {
  const _Section({required this.sectionKey, required this.title, required this.child});

  final String sectionKey;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => StatisticsGap(
        child: SectionCard(key: ValueKey(sectionKey), title: title, child: child),
      );
}

class _Empty extends StatelessWidget {
  const _Empty(this.text, {this.textKey});

  final String text;
  final String? textKey;

  @override
  Widget build(BuildContext context) => StatisticsNote(text: text, textKey: textKey);
}

String _vsLast(String text) => 'weekly_vs_last'.trParams({'value': text});

class _Overview extends StatelessWidget {
  const _Overview({required this.report});

  final WeeklyReport report;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final calories = report.current.average(NutrientKey.calories).average;
    final caloriesDelta = report.nutrition.delta(NutrientKey.calories);
    final daysDelta = report.nutrition.trackedDaysDelta;
    final fastingDelta = report.fastingHours - report.previousFastingHours;
    return _Section(
      sectionKey: 'weekly_overview',
      title: 'weekly_overview'.tr,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (report.isCurrentWeek)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: StatisticsNote(
                icon: Icons.schedule,
                textKey: 'weekly_in_progress',
                text: 'weekly_in_progress'.trParams({
                  'day': AppFormatters.number(report.elapsedDays),
                  'total': AppFormatters.number(report.range.lengthInDays),
                }),
              ),
            ),
          WeeklyTileGrid(
            tiles: [
              WeeklyTile(
                icon: Icons.local_fire_department_outlined,
                label: 'weekly_avg_calories'.tr,
                value: NutritionFormat.calories(calories),
                delta: caloriesDelta == null ? null : _vsLast(WeeklyFormat.signed(caloriesDelta, unit: 'unit_kcal'.tr, maxDecimals: 0)),
                color: colors.calories,
                valueKey: 'weekly_overview_calories',
              ),
              WeeklyTile(
                icon: Icons.event_available_outlined,
                label: 'weekly_days_logged'.tr,
                value: WeeklyFormat.daysOf(report.current.trackedDays, report.range.lengthInDays),
                delta: _vsLast(WeeklyFormat.signed(daysDelta)),
                valueKey: 'weekly_overview_days',
              ),
              WeeklyTile(
                icon: Icons.water_drop_outlined,
                label: 'weekly_water'.tr,
                value: WeeklyFormat.milliliters(report.waterTotal),
                delta: report.waterChange == null
                    ? null
                    : _vsLast(WeeklyFormat.signed(report.waterChange, unit: 'unit_milliliter'.tr, maxDecimals: 0)),
                color: colors.water,
                valueKey: 'weekly_overview_water',
              ),
              WeeklyTile(
                icon: Icons.directions_walk,
                label: 'steps_title'.tr,
                value: WeeklyFormat.steps(report.steps.total),
                delta: report.stepsChange == null ? null : _vsLast(WeeklyFormat.signed(report.stepsChange, maxDecimals: 0)),
                color: colors.steps,
                valueKey: 'weekly_overview_steps',
              ),
              WeeklyTile(
                icon: Icons.monitor_weight_outlined,
                label: 'weekly_weight_change'.tr,
                value: report.weight.change == null
                    ? 'value_missing'.tr
                    : BodyFormat.weightChange(report.weight.change, report.weightUnit),
                delta: report.weight.end == null
                    ? null
                    : 'weekly_now_value'.trParams({'value': BodyFormat.weight(report.weight.end, report.weightUnit)}),
                valueKey: 'weekly_overview_weight',
              ),
              WeeklyTile(
                icon: Icons.timer_outlined,
                label: 'weekly_fasting_hours'.tr,
                value: WeeklyFormat.hours(report.fastingHours),
                delta: report.fastingHours == 0 && report.previousFastingHours == 0
                    ? null
                    : _vsLast(WeeklyFormat.signed((fastingDelta * 10).roundToDouble() / 10, unit: 'weekly_hours_unit'.tr)),
                valueKey: 'weekly_overview_fasting',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Calories extends StatelessWidget {
  const _Calories({required this.report});

  final WeeklyReport report;

  @override
  Widget build(BuildContext context) {
    final current = report.current;
    final average = current.average(NutrientKey.calories);
    final goal = current.endGoal?.calories;
    final best = report.bestCalorieDay;
    final lowest = report.lowestCalorieDay;
    final delta = report.nutrition.delta(NutrientKey.calories);
    return _Section(
      sectionKey: 'weekly_calories',
      title: 'nutrient_calories'.tr,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DailyBarChart(
            key: const ValueKey('weekly_calories_chart'),
            values: current.dailyKnown(NutrientKey.calories),
            startDayKey: report.range.startDayKey,
            endDayKey: report.range.endDayKey,
            color: AppColors.of(context).calories,
            goal: goal,
          ),
          const SizedBox(height: AppSpacing.sm),
          if (!report.hasNutrition)
            _Empty('weekly_no_food'.tr, textKey: 'weekly_calories_empty')
          else ...[
            StatisticsLine(
              label: 'weekly_total'.tr,
              value: NutritionFormat.calories(report.totalCalories),
              valueKey: 'weekly_calories_total',
            ),
            StatisticsLine(
              label: 'weekly_daily_average'.tr,
              value: NutritionFormat.calories(average.average),
              valueKey: 'weekly_calories_average',
            ),
            StatisticsLine(label: 'weekly_goal'.tr, value: NutritionFormat.calories(goal), valueKey: 'weekly_calories_goal'),
            if (goal != null)
              StatisticsLine(
                label: 'weekly_days_on_target'.tr,
                value: WeeklyFormat.daysOf(current.achievedDays, current.goalEvaluatedDays),
                valueKey: 'weekly_calories_on_target',
              ),
            StatisticsLine(label: 'weekly_entries'.tr, value: AppFormatters.number(current.entryCount)),
            if (best != null)
              StatisticsLine(
                label: 'weekly_highest_day'.tr,
                value: '${NutritionFormat.calories(best.calories)} · ${WeeklyFormat.day(best.dayKey)}',
                valueKey: 'weekly_calories_highest',
              ),
            if (lowest != null && lowest.dayKey != best?.dayKey)
              StatisticsLine(
                label: 'weekly_lowest_day'.tr,
                value: '${NutritionFormat.calories(lowest.calories)} · ${WeeklyFormat.day(lowest.dayKey)}',
                valueKey: 'weekly_calories_lowest',
              ),
            StatisticsLine(
              label: 'weekly_vs_last_week'.tr,
              value: WeeklyFormat.signed(delta, unit: 'unit_kcal'.tr, maxDecimals: 0),
              valueKey: 'weekly_calories_vs_last',
            ),
            if (current.missingCalorieEntries > 0)
              StatisticsNote(
                textKey: 'weekly_calories_missing',
                text: 'weekly_missing_calories'.trParams({'count': AppFormatters.number(current.missingCalorieEntries)}),
              ),
          ],
        ],
      ),
    );
  }
}

class _Macros extends StatelessWidget {
  const _Macros({required this.report});

  final WeeklyReport report;

  double? _goal(NutrientKey key) => switch (key) {
        NutrientKey.protein => report.current.endGoal?.protein,
        NutrientKey.carbs => report.current.endGoal?.carbs,
        NutrientKey.fat => report.current.endGoal?.fat,
        NutrientKey.fiber => report.current.endGoal?.fiber,
        _ => null,
      };

  @override
  Widget build(BuildContext context) {
    final share = report.macroCaloriesShare;
    final hasShare = share.values.every((value) => value != null);
    return _Section(
      sectionKey: 'weekly_macros',
      title: 'weekly_macros'.tr,
      child: !report.hasNutrition
          ? _Empty('weekly_no_food'.tr)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final key in WeeklySections.macros)
                  StatisticsLine(
                    label: key.labelKey.tr,
                    valueKey: 'weekly_macro_${key.name}',
                    value: [
                      NutritionFormat.value(key, report.current.average(key).average),
                      if (_goal(key) case final goal?) 'weekly_of_goal'.trParams({'goal': NutritionFormat.value(key, goal)}),
                      if (report.nutrition.delta(key) case final delta?)
                        '(${WeeklyFormat.signed(delta, unit: key.unitKey.tr)})',
                    ].join(' '),
                  ),
                if (hasShare) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text('weekly_calorie_split'.tr, style: Theme.of(context).textTheme.labelLarge),
                  const SizedBox(height: AppSpacing.xs),
                  _SplitBar(share: share),
                ],
              ],
            ),
    );
  }
}

class _SplitBar extends StatelessWidget {
  const _SplitBar({required this.share});

  final Map<NutrientKey, double?> share;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final theme = Theme.of(context);
    final palette = {NutrientKey.protein: colors.protein, NutrientKey.carbs: colors.carbs, NutrientKey.fat: colors.fat};
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: SizedBox(
            height: 12,
            child: Row(
              children: [
                for (final entry in share.entries)
                  Expanded(
                    flex: ((entry.value ?? 0) * 1000).round().clamp(1, 1000),
                    child: ColoredBox(color: palette[entry.key]!),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.md,
          children: [
            for (final entry in share.entries)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.circle, size: 10, color: palette[entry.key]),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    '${entry.key.labelKey.tr} ${WeeklyFormat.percent(entry.value)}',
                    key: ValueKey('weekly_split_${entry.key.name}'),
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }
}

class _Days extends StatelessWidget {
  const _Days({required this.report});

  final WeeklyReport report;

  Color _statusColor(BuildContext context, DayGoalStatus status) {
    final colors = AppColors.of(context);
    return switch (status) {
      DayGoalStatus.achieved => colors.success,
      DayGoalStatus.missed => colors.warning,
      DayGoalStatus.incomplete => colors.incomplete,
      _ => Theme.of(context).colorScheme.outlineVariant,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    return _Section(
      sectionKey: 'weekly_days',
      title: 'weekly_day_by_day'.tr,
      child: Column(
        children: [
          for (final row in report.dayRows)
            Padding(
              key: ValueKey('weekly_day_${row.dayKey}'),
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 5),
                    child: Icon(Icons.circle, size: 10, color: _statusColor(context, row.status)),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  SizedBox(
                    width: 64,
                    child: Text(
                      WeeklyFormat.day(row.dayKey),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: row.dayKey == report.todayKey ? FontWeight.w700 : null,
                      ),
                    ),
                  ),
                  Expanded(
                    child: row.dayKey > report.todayKey
                        ? Text('weekly_upcoming'.tr, style: theme.textTheme.bodySmall)
                        : row.isEmpty
                            ? Text('weekly_nothing_logged'.tr, style: theme.textTheme.bodySmall)
                            : Wrap(
                                spacing: AppSpacing.md,
                                runSpacing: 2,
                                children: [
                                  if (row.calories != null)
                                    _Chip(Icons.local_fire_department_outlined, NutritionFormat.calories(row.calories), colors.calories),
                                  if (row.waterMl > 0) _Chip(Icons.water_drop_outlined, WeeklyFormat.milliliters(row.waterMl), colors.water),
                                  if (row.steps > 0) _Chip(Icons.directions_walk, AppFormatters.number(row.steps), colors.steps),
                                  if (row.weightKg != null)
                                    _Chip(
                                      Icons.monitor_weight_outlined,
                                      BodyFormat.weight(row.weightKg, report.weightUnit),
                                      theme.colorScheme.primary,
                                    ),
                                  if (row.fastingHours > 0)
                                    _Chip(Icons.timer_outlined, WeeklyFormat.hours(row.fastingHours), theme.colorScheme.tertiary),
                                ],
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

class _Chip extends StatelessWidget {
  const _Chip(this.icon, this.text, this.color);

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 2),
          Text(text, style: Theme.of(context).textTheme.bodySmall),
        ],
      );
}

class _Water extends StatelessWidget {
  const _Water({required this.report});

  final WeeklyReport report;

  @override
  Widget build(BuildContext context) {
    final water = report.water;
    final best = water.totals.where((day) => day.value > 0).fold<DailyValue?>(
          null,
          (top, day) => top == null || day.value > top.value ? day : top,
        );
    return _Section(
      sectionKey: 'weekly_water',
      title: 'weekly_water'.tr,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DailyBarChart(
            key: const ValueKey('weekly_water_chart'),
            values: water.totals,
            startDayKey: report.range.startDayKey,
            endDayKey: report.range.endDayKey,
            color: AppColors.of(context).water,
            goal: water.goalMl?.toDouble(),
          ),
          const SizedBox(height: AppSpacing.sm),
          if (water.trackedDays == 0)
            _Empty('weekly_no_water'.tr, textKey: 'weekly_water_empty')
          else ...[
            StatisticsLine(label: 'weekly_total'.tr, value: WeeklyFormat.milliliters(report.waterTotal), valueKey: 'weekly_water_total'),
            StatisticsLine(
              label: 'weekly_daily_average'.tr,
              value: WeeklyFormat.milliliters(water.averageMl),
              valueKey: 'weekly_water_average',
            ),
            StatisticsLine(label: 'weekly_goal'.tr, value: WeeklyFormat.milliliters(water.goalMl)),
            StatisticsLine(
              label: 'weekly_goal_days'.tr,
              value: WeeklyFormat.daysOf(water.daysReached, report.range.lengthInDays),
              valueKey: 'weekly_water_goal_days',
            ),
            if (best != null)
              StatisticsLine(
                label: 'weekly_best_day'.tr,
                value: '${WeeklyFormat.milliliters(best.value)} · ${WeeklyFormat.day(best.dayKey)}',
              ),
            StatisticsLine(
              label: 'weekly_vs_last_week'.tr,
              value: WeeklyFormat.signed(report.waterChange, unit: 'unit_milliliter'.tr, maxDecimals: 0),
              valueKey: 'weekly_water_vs_last',
            ),
          ],
        ],
      ),
    );
  }
}

class _Steps extends StatelessWidget {
  const _Steps({required this.report});

  final WeeklyReport report;

  @override
  Widget build(BuildContext context) {
    final steps = report.steps;
    final best = steps.best;
    return _Section(
      sectionKey: 'weekly_steps',
      title: 'steps_title'.tr,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DailyBarChart(
            key: const ValueKey('weekly_steps_chart'),
            values: steps.totals,
            startDayKey: report.range.startDayKey,
            endDayKey: report.range.endDayKey,
            color: AppColors.of(context).steps,
            goal: steps.goal.toDouble(),
          ),
          const SizedBox(height: AppSpacing.sm),
          if (!steps.hasData)
            _Empty('weekly_no_steps'.tr, textKey: 'weekly_steps_empty')
          else ...[
            StatisticsLine(label: 'weekly_total'.tr, value: WeeklyFormat.steps(steps.total), valueKey: 'weekly_steps_total'),
            StatisticsLine(
              label: 'weekly_daily_average'.tr,
              value: WeeklyFormat.steps(steps.average),
              valueKey: 'weekly_steps_average',
            ),
            StatisticsLine(label: 'weekly_goal'.tr, value: WeeklyFormat.steps(steps.goal)),
            StatisticsLine(
              label: 'weekly_goal_days'.tr,
              value: WeeklyFormat.daysOf(steps.daysReached, report.range.lengthInDays),
              valueKey: 'weekly_steps_goal_days',
            ),
            if (best != null)
              StatisticsLine(
                label: 'weekly_best_day'.tr,
                value: '${WeeklyFormat.steps(best.value)} · ${WeeklyFormat.day(best.dayKey)}',
              ),
            StatisticsLine(
              label: 'weekly_vs_last_week'.tr,
              value: WeeklyFormat.signed(report.stepsChange, unit: 'steps_unit'.tr, maxDecimals: 0),
              valueKey: 'weekly_steps_vs_last',
            ),
          ],
        ],
      ),
    );
  }
}

class _Weight extends StatelessWidget {
  const _Weight({required this.report});

  final WeeklyReport report;

  @override
  Widget build(BuildContext context) {
    final weight = report.weight;
    final unit = report.weightUnit;
    return _Section(
      sectionKey: 'weekly_weight',
      title: 'weight_title'.tr,
      child: !weight.hasData
          ? _Empty('weekly_no_weight'.tr, textKey: 'weekly_weight_empty')
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TrendLineChart(
                  key: const ValueKey('weekly_weight_chart'),
                  points: weight.points,
                  color: Theme.of(context).colorScheme.primary,
                  startDayKey: report.range.startDayKey,
                  endDayKey: report.range.endDayKey,
                  transform: (value) => UnitConverter.kilogramsTo(value, unit),
                  target: weight.targetKg,
                ),
                const SizedBox(height: AppSpacing.sm),
                StatisticsLine(label: 'weekly_weight_start'.tr, value: BodyFormat.weight(weight.start, unit)),
                StatisticsLine(
                  label: 'weekly_weight_end'.tr,
                  value: BodyFormat.weight(weight.end, unit),
                  valueKey: 'weekly_weight_end',
                ),
                StatisticsLine(
                  label: 'weekly_weight_change'.tr,
                  value: BodyFormat.weightChange(weight.change, unit),
                  valueKey: 'weekly_weight_change',
                ),
                StatisticsLine(label: 'weekly_lowest'.tr, value: BodyFormat.weight(weight.lowest, unit)),
                StatisticsLine(label: 'weekly_highest'.tr, value: BodyFormat.weight(weight.highest, unit)),
                StatisticsLine(
                  label: 'weekly_weigh_ins'.tr,
                  value: AppFormatters.number(weight.entries),
                  valueKey: 'weekly_weight_entries',
                ),
                if (weight.toTarget != null)
                  StatisticsLine(
                    label: 'weight_to_target'.tr,
                    value: BodyFormat.weightChange(weight.toTarget, unit),
                    valueKey: 'weekly_weight_to_target',
                  ),
              ],
            ),
    );
  }
}

class _Measurements extends StatelessWidget {
  const _Measurements({required this.report});

  final WeeklyReport report;

  @override
  Widget build(BuildContext context) {
    final changed = report.changedMeasurements;
    return _Section(
      sectionKey: 'weekly_measurements',
      title: 'weekly_measurements'.tr,
      child: changed.isEmpty
          ? _Empty('weekly_no_measurements'.tr, textKey: 'weekly_measurements_empty')
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final item in changed)
                  StatisticsLine(
                    label: item.series.type == MeasurementType.custom
                        ? (item.series.customName ?? '')
                        : item.series.type.labelKey.tr,
                    valueKey: 'weekly_measurement_${item.series.id}',
                    value: [
                      BodyFormat.length(item.second!.valueCm, report.lengthUnit),
                      if (item.difference case final difference?)
                        '(${BodyFormat.lengthChange(difference, report.lengthUnit)})',
                    ].join(' '),
                  ),
              ],
            ),
    );
  }
}

class _Fasting extends StatelessWidget {
  const _Fasting({required this.report});

  final WeeklyReport report;

  @override
  Widget build(BuildContext context) {
    final fasting = report.fasting;
    final active = report.activeFast;
    final delta = ((report.fastingHours - report.previousFastingHours) * 10).roundToDouble() / 10;
    return _Section(
      sectionKey: 'weekly_fasting',
      title: 'fasting_title'.tr,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (active != null)
            StatisticsNote(
              icon: Icons.timer_outlined,
              textKey: 'weekly_fasting_active',
              text: 'fasting_since'.trParams({'time': AppFormatters.dateTime(active.start)}),
            ),
          if (fasting.count == 0)
            _Empty('weekly_no_fasting'.tr, textKey: 'weekly_fasting_empty')
          else ...[
            StatisticsLine(
              label: 'fasting_completed_count'.tr,
              value: AppFormatters.number(fasting.count),
              valueKey: 'weekly_fasting_count',
            ),
            StatisticsLine(
              label: 'fasting_reached_count'.tr,
              value: 'weekly_of_count'.trParams({
                'count': AppFormatters.number(fasting.reachedCount),
                'total': AppFormatters.number(fasting.count),
              }),
              valueKey: 'weekly_fasting_reached',
            ),
            StatisticsLine(
              label: 'weekly_fasting_hours'.tr,
              value: WeeklyFormat.hours(report.fastingHours),
              valueKey: 'weekly_fasting_hours',
            ),
            StatisticsLine(label: 'fasting_average'.tr, value: HealthFormat.duration(fasting.average)),
            StatisticsLine(label: 'fasting_longest'.tr, value: HealthFormat.duration(fasting.longest)),
            StatisticsLine(
              label: 'weekly_vs_last_week'.tr,
              value: WeeklyFormat.signed(delta, unit: 'weekly_hours_unit'.tr),
              valueKey: 'weekly_fasting_vs_last',
            ),
          ],
        ],
      ),
    );
  }
}

class _Journal extends StatelessWidget {
  const _Journal({required this.report});

  final WeeklyReport report;

  @override
  Widget build(BuildContext context) {
    final journal = report.journal;
    return _Section(
      sectionKey: 'weekly_journal',
      title: 'weekly_journal'.tr,
      child: journal.loggedDays == 0
          ? _Empty('weekly_no_journal'.tr, textKey: 'weekly_journal_empty')
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                StatisticsLine(
                  label: 'weekly_days_logged'.tr,
                  value: WeeklyFormat.daysOf(journal.loggedDays, report.range.lengthInDays),
                  valueKey: 'weekly_journal_days',
                ),
                for (final metric in JournalMetric.values)
                  StatisticsLine(
                    label: metric.labelKey.tr,
                    valueKey: 'weekly_journal_${metric.name}',
                    value: metric.isRating
                        ? HealthFormat.rating(journal.average(metric).average)
                        : HealthFormat.sleep(journal.average(metric).average),
                  ),
              ],
            ),
    );
  }
}

class _Meals extends StatelessWidget {
  const _Meals({required this.report});

  final WeeklyReport report;

  @override
  Widget build(BuildContext context) {
    final meals = report.meals.meals.where((meal) => meal.entryCount > 0).toList();
    return _Section(
      sectionKey: 'weekly_meals',
      title: 'weekly_meals'.tr,
      child: meals.isEmpty
          ? _Empty('weekly_no_food'.tr)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final meal in meals)
                  StatisticsLine(
                    label: NutritionFormat.mealTypeLabel(meal.mealType),
                    valueKey: 'weekly_meal_${meal.mealType?.name ?? 'none'}',
                    value: [
                      'weekly_entries_count'.trParams({'count': AppFormatters.number(meal.entryCount)}),
                      if (meal.calories.hasData) NutritionFormat.calories(meal.calories.sum),
                      if (report.meals.share(meal) case final share?) '(${WeeklyFormat.percent(share)})',
                    ].join(' · '),
                  ),
              ],
            ),
    );
  }
}

class _TopFoods extends StatelessWidget {
  const _TopFoods({required this.report});

  final WeeklyReport report;

  @override
  Widget build(BuildContext context) {
    return _Section(
      sectionKey: 'weekly_top_foods',
      title: 'weekly_top_foods'.tr,
      child: report.topFoods.isEmpty
          ? _Empty('weekly_no_food'.tr)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (index, food) in report.topFoods.indexed)
                  StatisticsLine(
                    label: '${AppFormatters.number(index + 1)}. ${food.title}',
                    valueKey: 'weekly_top_food_$index',
                    value: [
                      '×${AppFormatters.number(food.count)}',
                      if (food.calories.hasData) NutritionFormat.calories(food.calories.sum),
                    ].join(' · '),
                  ),
              ],
            ),
    );
  }
}

class _Plan extends StatelessWidget {
  const _Plan({required this.report});

  final WeeklyReport report;

  @override
  Widget build(BuildContext context) {
    final plan = report.plan;
    final adherence = plan.adherencePercent;
    return _Section(
      sectionKey: 'weekly_plan',
      title: 'weekly_plan'.tr,
      child: !plan.hasData
          ? _Empty('weekly_no_plan'.tr, textKey: 'weekly_plan_empty')
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                StatisticsLine(
                  label: 'weekly_planned_items'.tr,
                  value: AppFormatters.number(plan.itemCount),
                  valueKey: 'weekly_plan_items',
                ),
                StatisticsLine(
                  label: 'weekly_eaten_from_plan'.tr,
                  value: AppFormatters.number(plan.consumedCount),
                  valueKey: 'weekly_plan_eaten',
                ),
                StatisticsLine(
                  label: 'weekly_plan_adherence'.tr,
                  value: adherence == null ? 'value_missing'.tr : '${AppFormatters.number(adherence)}%',
                  valueKey: 'weekly_plan_adherence',
                ),
                StatisticsLine(
                  label: 'weekly_planned_days'.tr,
                  value: WeeklyFormat.daysOf(plan.plannedDays, report.range.lengthInDays),
                ),
              ],
            ),
    );
  }
}
