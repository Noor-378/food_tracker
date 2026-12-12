import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/utils/app_formatters.dart';
import '../../../../app/core/utils/health_format.dart';
import '../../../../app/core/widgets/section_card.dart';
import '../../../../app/core/widgets/trend_charts.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../fasting_controller.dart';
import 'fasting_line.dart';

class FastingSummaryCard extends StatelessWidget {
  const FastingSummaryCard({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<FastingController>(
      id: FastingController.summaryId,
      builder: (controller) {
        final summary = controller.summary;
        return SectionCard(
          key: const ValueKey('fasting_summary'),
          title: 'fasting_summary'.tr,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FastingLine(
                label: 'fasting_completed_count'.tr,
                value: AppFormatters.number(summary.count),
                valueKey: 'fasting_summary_count',
              ),
              FastingLine(
                label: 'fasting_reached_count'.tr,
                value: AppFormatters.number(summary.reachedCount),
                valueKey: 'fasting_summary_reached',
              ),
              FastingLine(
                label: 'fasting_average'.tr,
                value: HealthFormat.duration(summary.average),
                valueKey: 'fasting_summary_average',
              ),
              FastingLine(
                label: 'fasting_longest'.tr,
                value: HealthFormat.duration(summary.longest),
                valueKey: 'fasting_summary_longest',
              ),
              const SizedBox(height: AppSpacing.md),
              Text('fasting_hours_chart'.tr, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: AppSpacing.sm),
              DailyBarChart(
                key: const ValueKey('fasting_chart'),
                values: summary.dailyHours(),
                startDayKey: controller.summaryStart,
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
