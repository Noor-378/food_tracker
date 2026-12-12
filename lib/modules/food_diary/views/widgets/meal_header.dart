import 'package:flutter/material.dart';

import '../../../../app/core/utils/nutrition_format.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../data/models/nutrients.dart';
import '../../food_diary_controller.dart';
import 'total_text.dart';

class MealHeader extends StatelessWidget {
  const MealHeader({super.key, required this.group});

  final DiaryMealGroup group;

  @override
  Widget build(BuildContext context) {
    final calories = group.summary[NutrientKey.calories];
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.xs),
      child: Row(
        children: [
          Expanded(
            child: Text(
              NutritionFormat.mealTypeLabel(group.mealType),
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          const SizedBox(width: 8),
          Flexible(child: TotalText(total: calories, nutrient: NutrientKey.calories)),
        ],
      ),
    );
  }
}
