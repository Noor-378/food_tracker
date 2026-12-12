import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/utils/app_formatters.dart';
import '../../../../app/core/widgets/section_card.dart';
import '../../../../app/core/widgets/trend_charts.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../water_controller.dart';

class WaterHistoryCard extends StatelessWidget {
  const WaterHistoryCard({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<WaterController>(
      id: WaterController.historyId,
      builder: (controller) {
        final theme = Theme.of(context);
        final stats = controller.stats;
        final average = stats.averageMl;
        final unit = 'unit_milliliter'.tr;
        return SectionCard(
          key: const ValueKey('water_history'),
          title: 'water_history'.tr,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              RangeSelector(
                ranges: WaterController.ranges,
                selected: controller.range,
                onSelected: controller.setRange,
              ),
              const SizedBox(height: AppSpacing.md),
              DailyBarChart(
                key: const ValueKey('water_chart'),
                values: stats.totals,
                startDayKey: controller.rangeStart,
                endDayKey: controller.dayKey,
                color: AppColors.of(context).water,
                goal: stats.goalMl?.toDouble(),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                average == null
                    ? 'water_average_none'.tr
                    : 'water_average'.trParams({'amount': '${AppFormatters.number(average, maxDecimals: 0)} $unit'}),
                key: const ValueKey('water_average'),
                style: theme.textTheme.bodyMedium,
              ),
              Text(
                'water_days_summary'.trParams({
                  'tracked': AppFormatters.number(stats.trackedDays),
                  'reached': AppFormatters.number(stats.daysReached),
                  'days': AppFormatters.number(stats.rangeDays),
                }),
                key: const ValueKey('water_days_summary'),
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        );
      },
    );
  }
}
