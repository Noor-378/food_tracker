import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/utils/app_formatters.dart';
import '../../../../app/core/utils/nutrition_format.dart';
import '../../../../app/core/widgets/section_card.dart';
import '../../statistics_controller.dart';
import '../statistics_view.dart';
import 'statistics_gap.dart';
import 'statistics_line.dart';
import 'statistics_note.dart';

class StatisticsMacrosCard extends StatelessWidget {
  const StatisticsMacrosCard({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<StatisticsController>(
      id: StatisticsController.summaryId,
      builder: (controller) {
        final stats = controller.current;
        if (controller.isLoading || controller.errorKey != null || stats == null || stats.isEmpty) {
          return const SizedBox.shrink();
        }
        final theme = Theme.of(context);
        return StatisticsGap(
          child: SectionCard(
            key: const ValueKey('stats_macros'),
            title: 'stats_daily_averages'.tr,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final key in StatisticsView.macroKeys) ...[
                  StatisticsLine(
                    label: key.labelKey.tr,
                    value: NutritionFormat.value(key, stats.average(key).average),
                    valueKey: 'stats_avg_${key.name}',
                  ),
                  if (stats.average(key).incompleteDays > 0)
                    Text(
                      'stats_days_missing'.trParams({'days': AppFormatters.number(stats.average(key).incompleteDays)}),
                      style: theme.textTheme.labelSmall,
                    ),
                ],
                StatisticsNote(text: 'stats_average_note'.tr),
              ],
            ),
          ),
        );
      },
    );
  }
}
