import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/core/utils/app_formatters.dart';
import '../../../app/core/utils/nutrition_format.dart';
import '../../../app/core/widgets/section_card.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../data/models/nutrients.dart';
import '../../../data/models/statistics.dart';
import '../statistics_controller.dart';
import 'widgets/compare_card.dart';
import 'widgets/range_bar.dart';
import 'widgets/statistics_calories_card.dart';
import 'widgets/statistics_macros_card.dart';
import 'widgets/statistics_meals_card.dart';
import 'widgets/statistics_steps_card.dart';
import 'widgets/statistics_summary_card.dart';
import 'widgets/streak_card.dart';
import 'widgets/top_foods_card.dart';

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
            RangeBar(),
            SizedBox(height: AppSpacing.md),
            StatisticsSummaryCard(),
            StatisticsCaloriesCard(),
            StatisticsMacrosCard(),
            CompareCard(),
            StatisticsStepsCard(),
            StatisticsMealsCard(),
            TopFoodsCard(),
            StreakCard(),
          ],
        ),
      ),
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
