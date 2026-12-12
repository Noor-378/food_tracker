import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/utils/app_formatters.dart';
import '../../../../app/core/widgets/section_card.dart';
import '../../statistics_controller.dart';
import 'statistics_gap.dart';
import 'statistics_line.dart';

class TopFoodsCard extends StatelessWidget {
  const TopFoodsCard({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<StatisticsController>(
      id: StatisticsController.breakdownId,
      builder: (controller) {
        final foods = controller.topFoods;
        if (controller.isLoading || controller.errorKey != null || foods.isEmpty) return const SizedBox.shrink();
        return StatisticsGap(
          child: SectionCard(
            key: const ValueKey('stats_top_foods'),
            title: 'stats_top_foods'.tr,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var index = 0; index < foods.length; index++)
                  StatisticsLine(
                    label: '${AppFormatters.number(index + 1)}. ${foods[index].title}',
                    value: 'stats_times'.trParams({'count': AppFormatters.number(foods[index].count)}),
                    valueKey: 'stats_top_$index',
                    emphasize: false,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
