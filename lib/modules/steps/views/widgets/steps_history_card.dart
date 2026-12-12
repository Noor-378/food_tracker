import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/utils/app_formatters.dart';
import '../../../../app/core/utils/day_key.dart';
import '../../../../app/core/widgets/section_card.dart';
import '../../../../app/core/widgets/trend_charts.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../steps_controller.dart';

class StepsHistoryCard extends StatelessWidget {
  const StepsHistoryCard({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<StepsController>(
      autoRemove: false,
      id: StepsController.historyId,
      builder: (controller) {
        final theme = Theme.of(context);
        final stats = controller.stats;
        final average = stats.average;
        final best = stats.best;
        final unit = 'steps_unit'.tr;
        return SectionCard(
          key: const ValueKey('steps_history'),
          title: 'steps_history'.tr,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              RangeSelector(ranges: StepsController.ranges, selected: controller.range, onSelected: controller.setRange),
              const SizedBox(height: AppSpacing.md),
              DailyBarChart(
                key: const ValueKey('steps_chart'),
                values: stats.totals,
                startDayKey: controller.rangeStart,
                endDayKey: controller.dayKey,
                color: AppColors.of(context).steps,
                goal: stats.goal.toDouble(),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                average == null
                    ? 'steps_average_none'.tr
                    : 'steps_average'.trParams({'count': '${AppFormatters.number(average, maxDecimals: 0)} $unit'}),
                key: const ValueKey('steps_average'),
                style: theme.textTheme.bodyMedium,
              ),
              Text(
                'steps_total'.trParams({'count': '${AppFormatters.number(stats.total)} $unit'}),
                key: const ValueKey('steps_total'),
                style: theme.textTheme.bodySmall,
              ),
              Text(
                'steps_days_summary'.trParams({
                  'tracked': AppFormatters.number(stats.trackedDays),
                  'reached': AppFormatters.number(stats.daysReached),
                  'days': AppFormatters.number(stats.rangeDays),
                }),
                key: const ValueKey('steps_days_summary'),
                style: theme.textTheme.bodySmall,
              ),
              if (best != null)
                Text(
                  'steps_best_day'.trParams({
                    'count': '${AppFormatters.number(best.value, maxDecimals: 0)} $unit',
                    'date': AppFormatters.date(DayKey.toDate(best.dayKey)),
                  }),
                  key: const ValueKey('steps_best_day'),
                  style: theme.textTheme.bodySmall,
                ),
            ],
          ),
        );
      },
    );
  }
}
