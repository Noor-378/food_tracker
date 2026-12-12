import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/utils/nutrition_format.dart';
import '../../../../app/core/widgets/section_card.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../data/models/nutrients.dart';
import '../../meal_planner_controller.dart';
import 'plan_item_tile.dart';

class MealSection extends StatelessWidget {
  const MealSection({super.key, required this.group, required this.controller});

  final PlanMealGroup group;
  final MealPlannerController controller;

  @override
  Widget build(BuildContext context) {
    final calories = group.summary[NutrientKey.calories];
    return SectionCard(
      key: ValueKey('planner_meal_${group.mealType.name}'),
      title: group.mealType.labelKey.tr,
      padding: const EdgeInsets.only(top: AppSpacing.sm, bottom: AppSpacing.xs),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (group.items.isNotEmpty) Text(NutritionFormat.calories(calories.value)),
          IconButton(
            key: ValueKey('planner_add_${group.mealType.name}'),
            tooltip: 'planner_add_item'.tr,
            icon: const Icon(Icons.add_circle_outline),
            onPressed: () => controller.openAddItem(group.mealType),
          ),
        ],
      ),
      child: group.items.isEmpty
          ? Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
              child: Text('planner_meal_empty'.tr, style: Theme.of(context).textTheme.bodySmall),
            )
          : Column(
              children: [
                for (final item in group.items) PlanItemTile(item: item, controller: controller),
              ],
            ),
    );
  }
}
