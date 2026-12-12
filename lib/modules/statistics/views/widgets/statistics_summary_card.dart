import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/utils/app_formatters.dart';
import '../../../../app/core/utils/nutrition_format.dart';
import '../../../../app/core/widgets/section_card.dart';
import '../../../../app/core/widgets/state_views.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../data/models/nutrients.dart';
import '../../statistics_controller.dart';
import 'statistics_gap.dart';
import 'statistics_line.dart';
import 'statistics_note.dart';

class StatisticsSummaryCard extends StatelessWidget {
  const StatisticsSummaryCard({super.key});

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
        return StatisticsGap(
          child: SectionCard(
            key: const ValueKey('stats_summary'),
            title: 'stats_summary'.tr,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                StatisticsLine(
                  label: 'stats_tracked_days'.tr,
                  value: 'stats_days_of'.trParams({
                    'count': AppFormatters.number(stats.trackedDays),
                    'total': AppFormatters.number(stats.totalDays),
                  }),
                  valueKey: 'stats_tracked_days',
                ),
                if (stats.isEmpty)
                  StatisticsNote(text: 'stats_empty'.tr, textKey: 'stats_empty')
                else ...[
                  StatisticsLine(label: 'stats_entries'.tr, value: AppFormatters.number(stats.entryCount), valueKey: 'stats_entries'),
                  StatisticsLine(
                    label: 'stats_avg_calories'.tr,
                    value: NutritionFormat.calories(calories.average),
                    valueKey: 'stats_avg_calories',
                  ),
                  if (stats.incompleteCalorieDays > 0)
                    StatisticsNote(
                      icon: Icons.warning_amber_rounded,
                      color: colors.incomplete,
                      textKey: 'stats_incomplete',
                      text: 'stats_incomplete'.trParams({
                        'days': AppFormatters.number(stats.incompleteCalorieDays),
                        'entries': AppFormatters.number(stats.missingCalorieEntries),
                      }),
                    ),
                  if (stats.hasCalorieGoal)
                    StatisticsLine(
                      label: 'stats_goal_days'.tr,
                      value: 'stats_days_of'.trParams({
                        'count': AppFormatters.number(stats.achievedDays),
                        'total': AppFormatters.number(stats.goalEvaluatedDays),
                      }),
                      valueKey: 'stats_goal_days',
                    )
                  else
                    StatisticsNote(text: 'stats_no_goal'.tr, textKey: 'stats_no_goal'),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
