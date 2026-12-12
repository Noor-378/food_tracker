import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/widgets/section_card.dart';
import '../../../../app/core/widgets/trend_charts.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../data/models/nutrients.dart';
import '../../statistics_controller.dart';
import 'statistics_gap.dart';
import 'statistics_note.dart';

class StatisticsCaloriesCard extends StatelessWidget {
  const StatisticsCaloriesCard({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<StatisticsController>(
      id: StatisticsController.summaryId,
      builder: (controller) {
        final stats = controller.current;
        if (controller.isLoading || controller.errorKey != null || stats == null || stats.isEmpty) {
          return const SizedBox.shrink();
        }
        return StatisticsGap(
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
                StatisticsNote(text: 'stats_chart_note'.tr),
              ],
            ),
          ),
        );
      },
    );
  }
}
