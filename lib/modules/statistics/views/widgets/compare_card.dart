import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/utils/app_formatters.dart';
import '../../../../app/core/utils/nutrition_format.dart';
import '../../../../app/core/widgets/section_card.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../data/models/nutrients.dart';
import '../../statistics_controller.dart';
import '../statistics_view.dart';
import 'statistics_gap.dart';
import 'statistics_note.dart';

class CompareCard extends StatelessWidget {
  const CompareCard({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<StatisticsController>(
      id: StatisticsController.compareId,
      builder: (controller) {
        final comparison = controller.comparison;
        if (controller.isLoading || controller.errorKey != null || comparison == null) return const SizedBox.shrink();
        final theme = Theme.of(context);
        final previous = comparison.previous;
        final current = comparison.current;
        final dayDelta = comparison.trackedDaysDelta;
        Widget row(String label, String now, String before, String change, String key) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                children: [
                  Expanded(flex: 3, child: Text(label, style: theme.textTheme.bodyMedium)),
                  Expanded(flex: 3, child: Text(now, textAlign: TextAlign.end, style: theme.textTheme.bodyMedium)),
                  Expanded(flex: 3, child: Text(before, textAlign: TextAlign.end, style: theme.textTheme.bodySmall)),
                  Expanded(
                    flex: 3,
                    child: Text(
                      change,
                      key: ValueKey('stats_compare_$key'),
                      textAlign: TextAlign.end,
                      style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            );
        return StatisticsGap(
          child: SectionCard(
            key: const ValueKey('stats_compare'),
            title: 'stats_compare'.trParams({'days': AppFormatters.number(current.totalDays)}),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                row('', 'stats_now'.tr, 'stats_before'.tr, 'stats_change'.tr, 'header'),
                const Divider(height: AppSpacing.md),
                row(
                  'stats_tracked_days'.tr,
                  AppFormatters.number(current.trackedDays),
                  AppFormatters.number(previous.trackedDays),
                  '${dayDelta > 0 ? '+' : ''}${AppFormatters.number(dayDelta)}',
                  'days',
                ),
                for (final key in [NutrientKey.calories, NutrientKey.protein])
                  row(
                    key.labelKey.tr,
                    NutritionFormat.value(key, current.average(key).average),
                    NutritionFormat.value(key, previous.average(key).average),
                    StatisticsView.signed(comparison.delta(key), key),
                    key.name,
                  ),
                StatisticsNote(text: 'stats_compare_note'.tr),
              ],
            ),
          ),
        );
      },
    );
  }
}
