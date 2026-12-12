import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/utils/app_formatters.dart';
import '../../../../app/core/utils/day_key.dart';
import '../../../../app/core/widgets/section_card.dart';
import '../../../../app/core/widgets/trend_charts.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../statistics_controller.dart';
import 'statistics_gap.dart';
import 'statistics_line.dart';
import 'statistics_note.dart';

class StatisticsStepsCard extends StatelessWidget {
  const StatisticsStepsCard({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<StatisticsController>(
      id: StatisticsController.stepsId,
      builder: (controller) {
        final steps = controller.steps;
        if (controller.isLoading || controller.errorKey != null) return const SizedBox.shrink();
        if (!controller.stepsEnabled && !steps.hasData && controller.previousStepsTotal == 0) {
          return const SizedBox.shrink();
        }
        final unit = 'steps_unit'.tr;
        final average = steps.average;
        final best = steps.best;
        final change = steps.total - controller.previousStepsTotal;
        final range = controller.currentRange;
        return StatisticsGap(
          child: SectionCard(
            key: const ValueKey('stats_steps'),
            title: 'steps_title'.tr,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DailyBarChart(
                  key: const ValueKey('stats_steps_chart'),
                  values: steps.totals,
                  startDayKey: range.startDayKey,
                  endDayKey: range.endDayKey,
                  color: AppColors.of(context).steps,
                  goal: steps.goal.toDouble(),
                ),
                const SizedBox(height: AppSpacing.sm),
                if (!steps.hasData)
                  StatisticsNote(text: 'steps_average_none'.tr, textKey: 'stats_steps_empty')
                else ...[
                  StatisticsLine(
                    label: 'stats_steps_total'.tr,
                    value: '${AppFormatters.number(steps.total)} $unit',
                    valueKey: 'stats_steps_total',
                  ),
                  StatisticsLine(
                    label: 'stats_steps_average'.tr,
                    value: '${AppFormatters.number(average, maxDecimals: 0)} $unit',
                    valueKey: 'stats_steps_average',
                  ),
                  StatisticsLine(
                    label: 'stats_steps_goal_days'.tr,
                    value: 'stats_days_of'.trParams({
                      'count': AppFormatters.number(steps.daysReached),
                      'total': AppFormatters.number(steps.rangeDays),
                    }),
                    valueKey: 'stats_steps_goal_days',
                  ),
                  if (best != null)
                    StatisticsLine(
                      label: 'stats_steps_best'.tr,
                      value: '${AppFormatters.number(best.value, maxDecimals: 0)} · ${AppFormatters.date(DayKey.toDate(best.dayKey))}',
                      valueKey: 'stats_steps_best',
                    ),
                  StatisticsLine(
                    label: 'stats_steps_vs_previous'.tr,
                    value: '${change > 0 ? '+' : ''}${AppFormatters.number(change)} $unit',
                    valueKey: 'stats_steps_vs_previous',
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
