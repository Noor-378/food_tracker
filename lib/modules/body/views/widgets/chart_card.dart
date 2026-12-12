import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/services/unit_converter.dart';
import '../../../../app/core/widgets/section_card.dart';
import '../../../../app/core/widgets/trend_charts.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../weight_controller.dart';

class ChartCard extends StatelessWidget {
  const ChartCard({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<WeightController>(
      id: WeightController.chartId,
      builder: (controller) {
        final unit = controller.unit;
        return SectionCard(
          key: const ValueKey('weight_chart_card'),
          title: 'weight_trend'.tr,
          child: Column(
            children: [
              RangeSelector(ranges: WeightController.ranges, selected: controller.range, onSelected: controller.setRange),
              const SizedBox(height: AppSpacing.md),
              TrendLineChart(
                key: const ValueKey('weight_chart'),
                points: controller.chartPoints,
                startDayKey: controller.rangeStart,
                endDayKey: controller.todayKey,
                color: AppColors.of(context).protein,
                target: controller.profile.targetWeightKg,
                transform: (kilograms) => UnitConverter.round(UnitConverter.kilogramsTo(kilograms, unit)),
              ),
            ],
          ),
        );
      },
    );
  }
}
