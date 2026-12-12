import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/constants/app_enums.dart';
import '../../../../app/core/utils/nutrition_format.dart';
import '../../../../app/core/widgets/section_card.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../data/models/nutrients.dart';
import '../../dashboard_controller.dart';
import '../dashboard_view.dart';

class MealsCard extends StatelessWidget {
  const MealsCard({super.key});

  static const Map<MealType, IconData> _icons = {
    MealType.breakfast: Icons.free_breakfast_outlined,
    MealType.lunch: Icons.lunch_dining_outlined,
    MealType.dinner: Icons.dinner_dining_outlined,
    MealType.snack: Icons.cookie_outlined,
  };

  @override
  Widget build(BuildContext context) {
    return GetBuilder<DashboardController>(
      id: DashboardController.mealsId,
      builder: (controller) {
        if (controller.isLoading || controller.errorKey != null) {
          return const SizedBox.shrink();
        }
        return SectionCard(
          key: const ValueKey('dashboard_meals'),
          title: 'dashboard_meals'.tr,
          // padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          child: Column(
            children: [
              for (final meal in controller.meals)
                ListTile(
                  key: ValueKey('meal_${meal.mealType.name}'),
                  leading: Icon(_icons[meal.mealType]),
                  title: Text(meal.mealType.labelKey.tr),
                  subtitle: Text(
                    meal.entryCount == 0
                        ? 'dashboard_meal_empty'.tr
                        : 'dashboard_meal_items'.trParams({
                            'count': '${meal.entryCount}',
                          }),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (meal.entryCount > 0)
                        Text(
                          NutritionFormat.calories(
                            meal.summary[NutrientKey.calories].value,
                          ),
                        ),
                      IconButton(
                        key: ValueKey('meal_add_${meal.mealType.name}'),
                        tooltip: 'action_add'.tr,
                        icon: const Icon(Icons.add_circle_outline),
                        onPressed: () => DashboardView.showAddFoodOptions(
                          context,
                          controller,
                          mealType: meal.mealType,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
