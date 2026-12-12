import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/utils/app_formatters.dart';
import '../../../../app/core/utils/nutrition_format.dart';
import '../../../../app/core/widgets/section_card.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../statistics_controller.dart';
import 'statistics_gap.dart';
import 'statistics_line.dart';
import 'statistics_note.dart';

class StatisticsMealsCard extends StatelessWidget {
  const StatisticsMealsCard({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<StatisticsController>(
      id: StatisticsController.breakdownId,
      builder: (controller) {
        final summary = controller.meals;
        if (controller.isLoading || controller.errorKey != null || summary.meals.isEmpty) return const SizedBox.shrink();
        return StatisticsGap(
          child: SectionCard(
            key: const ValueKey('stats_meals'),
            title: 'stats_by_meal'.tr,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final meal in summary.meals) ...[
                  StatisticsLine(
                    label: NutritionFormat.mealTypeLabel(meal.mealType),
                    value: () {
                      final share = summary.share(meal);
                      final calories = NutritionFormat.calories(meal.calories.value);
                      return share == null ? calories : '$calories · ${AppFormatters.number(share * 100, maxDecimals: 0)}%';
                    }(),
                    valueKey: 'stats_meal_${meal.mealType?.name ?? 'none'}',
                  ),
                  LinearProgressIndicator(
                    value: summary.share(meal) ?? 0,
                    minHeight: 4,
                    borderRadius: BorderRadius.circular(2),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                ],
                if (summary.hasMissing) StatisticsNote(text: 'stats_meals_missing'.tr),
              ],
            ),
          ),
        );
      },
    );
  }
}
