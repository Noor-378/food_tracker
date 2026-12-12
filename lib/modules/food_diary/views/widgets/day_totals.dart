import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../data/models/nutrients.dart';
import '../../food_diary_controller.dart';
import 'total_text.dart';

class DayTotals extends StatelessWidget {
  const DayTotals({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<FoodDiaryController>(
      id: FoodDiaryController.totalsId,
      builder: (controller) {
        final summary = controller.daySummary;
        final calories = summary[NutrientKey.calories];
        final theme = Theme.of(context);
        return Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, 0),
          child: Card(
            key: const ValueKey('diary_day_totals'),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('diary_day_total'.tr, style: theme.textTheme.labelLarge),
                  const SizedBox(height: AppSpacing.xs),
                  TotalText(total: calories, nutrient: NutrientKey.calories, large: true),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      for (final key in NutrientKey.macros)
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(key.labelKey.tr, style: theme.textTheme.labelSmall),
                              TotalText(total: summary[key], nutrient: key),
                            ],
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
