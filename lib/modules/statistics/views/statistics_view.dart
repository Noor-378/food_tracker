import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/core/utils/app_formatters.dart';
import '../../../app/core/utils/nutrition_format.dart';
import '../../../app/core/widgets/section_card.dart';
import '../../../app/core/widgets/state_views.dart';
import '../../../app/core/widgets/trend_charts.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../data/models/nutrients.dart';
import '../../../data/models/statistics.dart';
import '../statistics_controller.dart';

class StatisticsView extends StatelessWidget {
  const StatisticsView({super.key});

  static const List<NutrientKey> macroKeys = [NutrientKey.protein, NutrientKey.carbs, NutrientKey.fat, NutrientKey.fiber];

  static String signed(double? value, NutrientKey key) {
    if (value == null) return 'value_missing'.tr;
    final sign = value > 0 ? '+' : '';
    return '$sign${NutritionFormat.value(key, value)}';
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<StatisticsController>();
    return Scaffold(
      appBar: AppBar(
        title: Text('nav_statistics'.tr),
        actions: [
          IconButton(
            key: const ValueKey('stats_open_calendar'),
            tooltip: 'calendar_title'.tr,
            icon: const Icon(Icons.calendar_month_outlined),
            onPressed: controller.openCalendar,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: controller.load,
        child: ListView(
          key: const ValueKey('stats_list'),
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.xl),
          children: const [
            _RangeBar(),
            SizedBox(height: AppSpacing.md),
            _SummaryCard(),
            _CaloriesCard(),
            _MacrosCard(),
            _CompareCard(),
            _MealsCard(),
            _TopFoodsCard(),
            _StreakCard(),
          ],
        ),
      ),
    );
  }
}

class _RangeBar extends StatelessWidget {
  const _RangeBar();

  @override
  Widget build(BuildContext context) {
    return GetBuilder<StatisticsController>(
      id: StatisticsController.rangeId,
      builder: (controller) => RangeSelector(
        ranges: StatisticsController.ranges,
        selected: controller.range,
        onSelected: controller.setRange,
      ),
    );
  }
}

class _Gap extends StatelessWidget {
  const _Gap({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Padding(padding: const EdgeInsets.only(bottom: AppSpacing.lg), child: child);
}

class _Line extends StatelessWidget {
  const _Line({required this.label, required this.value, this.valueKey, this.emphasize = true});

  final String label;
  final String value;
  final String? valueKey;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(child: Text(label, style: theme.textTheme.bodyMedium)),
          const SizedBox(width: AppSpacing.sm),
          Flexible(
            child: Text(
              value,
              key: valueKey == null ? null : ValueKey<String>(valueKey!),
              textAlign: TextAlign.end,
              style: emphasize ? theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600) : theme.textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.text, this.icon = Icons.info_outline, this.textKey, this.color});

  final String text;
  final IconData icon;
  final String? textKey;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: color ?? theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              text,
              key: textKey == null ? null : ValueKey<String>(textKey!),
              style: theme.textTheme.bodySmall?.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard();

  @override
  Widget build(BuildContext context) {
    return GetBuilder<StatisticsController>(
      id: StatisticsController.summaryId,
      builder: (controller) {
        if (controller.isLoading) return const SizedBox(height: 200, child: LoadingView());
        final error = controller.errorKey;
        if (error != null) return ErrorStateView(message: error.tr, onRetry: controller.load);
        final stats = controller.current;
        if (stats == null) return const SizedBox.shrink();
        final colors = AppColors.of(context);
        final calories = stats.average(NutrientKey.calories);
        return _Gap(
          child: SectionCard(
            key: const ValueKey('stats_summary'),
            title: 'stats_summary'.tr,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Line(
                  label: 'stats_tracked_days'.tr,
                  value: 'stats_days_of'.trParams({
                    'count': AppFormatters.number(stats.trackedDays),
                    'total': AppFormatters.number(stats.totalDays),
                  }),
                  valueKey: 'stats_tracked_days',
                ),
                if (stats.isEmpty)
                  _Note(text: 'stats_empty'.tr, textKey: 'stats_empty')
                else ...[
                  _Line(label: 'stats_entries'.tr, value: AppFormatters.number(stats.entryCount), valueKey: 'stats_entries'),
                  _Line(
                    label: 'stats_avg_calories'.tr,
                    value: NutritionFormat.calories(calories.average),
                    valueKey: 'stats_avg_calories',
                  ),
                  if (stats.incompleteCalorieDays > 0)
                    _Note(
                      icon: Icons.warning_amber_rounded,
                      color: colors.incomplete,
                      textKey: 'stats_incomplete',
                      text: 'stats_incomplete'.trParams({
                        'days': AppFormatters.number(stats.incompleteCalorieDays),
                        'entries': AppFormatters.number(stats.missingCalorieEntries),
                      }),
                    ),
                  if (stats.hasCalorieGoal)
                    _Line(
                      label: 'stats_goal_days'.tr,
                      value: 'stats_days_of'.trParams({
                        'count': AppFormatters.number(stats.achievedDays),
                        'total': AppFormatters.number(stats.goalEvaluatedDays),
                      }),
                      valueKey: 'stats_goal_days',
                    )
                  else
                    _Note(text: 'stats_no_goal'.tr, textKey: 'stats_no_goal'),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _CaloriesCard extends StatelessWidget {
  const _CaloriesCard();

  @override
  Widget build(BuildContext context) {
    return GetBuilder<StatisticsController>(
      id: StatisticsController.summaryId,
      builder: (controller) {
        final stats = controller.current;
        if (controller.isLoading || controller.errorKey != null || stats == null || stats.isEmpty) {
          return const SizedBox.shrink();
        }
        return _Gap(
          child: SectionCard(
            key: const ValueKey('stats_calories_card'),
            title: 'stats_daily_calories'.tr,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DailyBarChart(
                  key: const ValueKey('stats_calories_chart'),
                  values: stats.dailyKnown(NutrientKey.calories),
                  startDayKey: stats.range.startDayKey,
                  endDayKey: stats.range.endDayKey,
                  color: AppColors.of(context).calories,
                  goal: stats.endGoal?.calories,
                ),
                _Note(text: 'stats_chart_note'.tr),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _MacrosCard extends StatelessWidget {
  const _MacrosCard();

  @override
  Widget build(BuildContext context) {
    return GetBuilder<StatisticsController>(
      id: StatisticsController.summaryId,
      builder: (controller) {
        final stats = controller.current;
        if (controller.isLoading || controller.errorKey != null || stats == null || stats.isEmpty) {
          return const SizedBox.shrink();
        }
        final theme = Theme.of(context);
        return _Gap(
          child: SectionCard(
            key: const ValueKey('stats_macros'),
            title: 'stats_daily_averages'.tr,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final key in StatisticsView.macroKeys) ...[
                  _Line(
                    label: key.labelKey.tr,
                    value: NutritionFormat.value(key, stats.average(key).average),
                    valueKey: 'stats_avg_${key.name}',
                  ),
                  if (stats.average(key).incompleteDays > 0)
                    Text(
                      'stats_days_missing'.trParams({'days': AppFormatters.number(stats.average(key).incompleteDays)}),
                      style: theme.textTheme.labelSmall,
                    ),
                ],
                _Note(text: 'stats_average_note'.tr),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _CompareCard extends StatelessWidget {
  const _CompareCard();

  @override
  Widget build(BuildContext context) {
    return GetBuilder<StatisticsController>(
      id: StatisticsController.compareId,
      builder: (controller) {
        final comparison = controller.comparison;
        if (controller.isLoading || controller.errorKey != null || comparison == null) return const SizedBox.shrink();
        final theme = Theme.of(context);
        final previous = comparison.previous;
        final current = comparison.current;
        final dayDelta = comparison.trackedDaysDelta;
        Widget row(String label, String now, String before, String change, String key) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                children: [
                  Expanded(flex: 3, child: Text(label, style: theme.textTheme.bodyMedium)),
                  Expanded(flex: 3, child: Text(now, textAlign: TextAlign.end, style: theme.textTheme.bodyMedium)),
                  Expanded(flex: 3, child: Text(before, textAlign: TextAlign.end, style: theme.textTheme.bodySmall)),
                  Expanded(
                    flex: 3,
                    child: Text(
                      change,
                      key: ValueKey('stats_compare_$key'),
                      textAlign: TextAlign.end,
                      style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            );
        return _Gap(
          child: SectionCard(
            key: const ValueKey('stats_compare'),
            title: 'stats_compare'.trParams({'days': AppFormatters.number(current.totalDays)}),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                row('', 'stats_now'.tr, 'stats_before'.tr, 'stats_change'.tr, 'header'),
                const Divider(height: AppSpacing.md),
                row(
                  'stats_tracked_days'.tr,
                  AppFormatters.number(current.trackedDays),
                  AppFormatters.number(previous.trackedDays),
                  '${dayDelta > 0 ? '+' : ''}${AppFormatters.number(dayDelta)}',
                  'days',
                ),
                for (final key in [NutrientKey.calories, NutrientKey.protein])
                  row(
                    key.labelKey.tr,
                    NutritionFormat.value(key, current.average(key).average),
                    NutritionFormat.value(key, previous.average(key).average),
                    StatisticsView.signed(comparison.delta(key), key),
                    key.name,
                  ),
                _Note(text: 'stats_compare_note'.tr),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _MealsCard extends StatelessWidget {
  const _MealsCard();

  @override
  Widget build(BuildContext context) {
    return GetBuilder<StatisticsController>(
      id: StatisticsController.breakdownId,
      builder: (controller) {
        final summary = controller.meals;
        if (controller.isLoading || controller.errorKey != null || summary.meals.isEmpty) return const SizedBox.shrink();
        return _Gap(
          child: SectionCard(
            key: const ValueKey('stats_meals'),
            title: 'stats_by_meal'.tr,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final meal in summary.meals) ...[
                  _Line(
                    label: NutritionFormat.mealTypeLabel(meal.mealType),
                    value: () {
                      final share = summary.share(meal);
                      final calories = NutritionFormat.calories(meal.calories.value);
                      return share == null ? calories : '$calories · ${AppFormatters.number(share * 100, maxDecimals: 0)}%';
                    }(),
                    valueKey: 'stats_meal_${meal.mealType?.name ?? 'none'}',
                  ),
                  LinearProgressIndicator(
                    value: summary.share(meal) ?? 0,
                    minHeight: 4,
                    borderRadius: BorderRadius.circular(2),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                ],
                if (summary.hasMissing) _Note(text: 'stats_meals_missing'.tr),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _TopFoodsCard extends StatelessWidget {
  const _TopFoodsCard();

  @override
  Widget build(BuildContext context) {
    return GetBuilder<StatisticsController>(
      id: StatisticsController.breakdownId,
      builder: (controller) {
        final foods = controller.topFoods;
        if (controller.isLoading || controller.errorKey != null || foods.isEmpty) return const SizedBox.shrink();
        return _Gap(
          child: SectionCard(
            key: const ValueKey('stats_top_foods'),
            title: 'stats_top_foods'.tr,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var index = 0; index < foods.length; index++)
                  _Line(
                    label: '${AppFormatters.number(index + 1)}. ${foods[index].title}',
                    value: 'stats_times'.trParams({'count': AppFormatters.number(foods[index].count)}),
                    valueKey: 'stats_top_$index',
                    emphasize: false,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _StreakCard extends StatelessWidget {
  const _StreakCard();

  @override
  Widget build(BuildContext context) {
    return GetBuilder<StatisticsController>(
      id: StatisticsController.streakId,
      builder: (controller) {
        if (controller.isLoading || controller.errorKey != null) return const SizedBox.shrink();
        return StreakPanel(
          streak: controller.streak,
          trailing: TextButton(
            key: const ValueKey('stats_streak_calendar'),
            onPressed: controller.openCalendar,
            child: Text('calendar_title'.tr),
          ),
        );
      },
    );
  }
}

class StreakPanel extends StatelessWidget {
  const StreakPanel({super.key, required this.streak, this.trailing});

  final StreakSummary streak;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Widget value(String label, int days, String key) => Expanded(
          child: Column(
            children: [
              Text(
                'stats_days_count'.trParams({'count': AppFormatters.number(days)}),
                key: ValueKey(key),
                style: theme.textTheme.titleLarge,
              ),
              Text(label, style: theme.textTheme.bodySmall, textAlign: TextAlign.center),
            ],
          ),
        );
    return SectionCard(
      key: const ValueKey('streak_panel'),
      title: 'stats_streaks'.tr,
      trailing: trailing,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              value('stats_current_streak'.tr, streak.current, 'streak_current'),
              value('stats_longest_streak'.tr, streak.longest, 'streak_longest'),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text('stats_streak_rule'.tr, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}
