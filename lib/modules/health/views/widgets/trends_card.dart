import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/utils/app_formatters.dart';
import '../../../../app/core/widgets/section_card.dart';
import '../../../../app/core/widgets/trend_charts.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../data/models/health.dart';
import '../../journal_controller.dart';
import 'average_line.dart';

class TrendsCard extends StatelessWidget {
  const TrendsCard({super.key});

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
              for (final metric in JournalMetric.values) AverageLine(metric: metric, average: trends.average(metric)),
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
