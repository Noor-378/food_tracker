import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/utils/app_formatters.dart';
import '../../../../app/core/utils/body_format.dart';
import '../../../../app/core/utils/nutrition_format.dart';
import '../../../../app/core/widgets/section_card.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../data/models/nutrients.dart';
import '../../weekly_summary_controller.dart';
import 'weekly_parts.dart';

class WeeklyReportCard extends StatelessWidget {
  const WeeklyReportCard({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<WeeklySummaryController>()) return const SizedBox.shrink();
    return GetBuilder<WeeklySummaryController>(
      id: WeeklySummaryController.cardId,
      builder: (controller) {
        final report = controller.report;
        if (controller.isLoading || controller.errorKey != null || report == null) return const SizedBox.shrink();
        final theme = Theme.of(context);
        final colors = AppColors.of(context);
        final calories = report.current.average(NutrientKey.calories).average;
        return Padding(
          padding: const EdgeInsets.only(top: AppSpacing.lg),
          child: SectionCard(
            key: const ValueKey('weekly_card'),
            title: 'weekly_title'.tr,
            trailing: TextButton(
              key: const ValueKey('weekly_open_current'),
              onPressed: controller.openCurrent,
              child: Text('weekly_view_report'.tr),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '${'weekly_this_week'.tr} · ${WeeklyFormat.shortRange(report.range)}',
                  key: const ValueKey('weekly_card_range'),
                  style: theme.textTheme.bodyMedium,
                ),
                Text(
                  'weekly_day_of'.trParams({
                    'day': AppFormatters.number(report.elapsedDays),
                    'total': AppFormatters.number(report.range.lengthInDays),
                  }),
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: AppSpacing.md),
                WeeklyTileGrid(
                  columns: 3,
                  tiles: [
                    WeeklyTile(
                      icon: Icons.local_fire_department_outlined,
                      label: 'weekly_avg_calories'.tr,
                      value: NutritionFormat.calories(calories),
                      color: colors.calories,
                      valueKey: 'weekly_card_calories',
                    ),
                    WeeklyTile(
                      icon: Icons.water_drop_outlined,
                      label: 'weekly_water'.tr,
                      value: WeeklyFormat.milliliters(report.waterTotal),
                      color: colors.water,
                      valueKey: 'weekly_card_water',
                    ),
                    WeeklyTile(
                      icon: Icons.directions_walk,
                      label: 'steps_title'.tr,
                      value: AppFormatters.number(report.steps.total),
                      color: colors.steps,
                      valueKey: 'weekly_card_steps',
                    ),
                    WeeklyTile(
                      icon: Icons.event_available_outlined,
                      label: 'weekly_days_logged'.tr,
                      value: WeeklyFormat.daysOf(report.current.trackedDays, report.range.lengthInDays),
                      valueKey: 'weekly_card_days',
                    ),
                    WeeklyTile(
                      icon: Icons.monitor_weight_outlined,
                      label: 'weekly_weight_change'.tr,
                      value: report.weight.change == null
                          ? 'value_missing'.tr
                          : BodyFormat.weightChange(report.weight.change, report.weightUnit),
                      valueKey: 'weekly_card_weight',
                    ),
                    WeeklyTile(
                      icon: Icons.timer_outlined,
                      label: 'weekly_fasts'.tr,
                      value: AppFormatters.number(report.fasting.count),
                      valueKey: 'weekly_card_fasts',
                    ),
                  ],
                ),
                if (controller.recent.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.md),
                  Text('weekly_previous_weeks'.tr, style: theme.textTheme.labelLarge),
                  for (final week in controller.recent)
                    ListTile(
                      key: ValueKey('weekly_recent_${week.range.startDayKey}'),
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      onTap: () => controller.openWeek(week.range.startDayKey),
                      title: Text(WeeklyFormat.shortRange(week.range)),
                      subtitle: Text(
                        week.trackedDays == 0
                            ? 'weekly_nothing_logged'.tr
                            : '${'weekly_days_logged_value'.trParams({'count': AppFormatters.number(week.trackedDays)})}'
                                ' · ${'weekly_avg_value'.trParams({'value': NutritionFormat.calories(week.averageCalories)})}',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                    ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
