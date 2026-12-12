import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/constants/app_enums.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../food_diary_controller.dart';

class FilterBar extends StatelessWidget {
  const FilterBar({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<FoodDiaryController>(
      id: FoodDiaryController.filtersId,
      builder: (controller) {
        if (controller.isSearchMode) return const SizedBox(height: AppSpacing.sm);
        final languageCode = Get.locale?.languageCode ?? 'en';
        return SizedBox(
          height: 56,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
            children: [
              for (final mealType in MealType.values)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
                  child: FilterChip(
                    key: ValueKey('filter_meal_${mealType.name}'),
                    label: Text(mealType.labelKey.tr),
                    selected: controller.mealFilter == mealType,
                    onSelected: (_) => controller.setMealFilter(mealType),
                  ),
                ),
              for (final category in controller.categories)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
                  child: FilterChip(
                    key: ValueKey('filter_category_${category.id}'),
                    label: Text(category.localizedName(languageCode)),
                    selected: controller.categoryFilter == category.id,
                    onSelected: (_) => controller.setCategoryFilter(category.id),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
