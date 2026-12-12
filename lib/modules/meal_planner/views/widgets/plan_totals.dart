import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/utils/nutrition_format.dart';
import '../../../../app/core/widgets/section_card.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../data/models/goal_progress.dart';
import '../../../../data/models/nutrients.dart';
import '../../meal_planner_controller.dart';

class PlanTotals extends StatelessWidget {
  const PlanTotals({super.key});

  static const List<NutrientKey> _macros = [NutrientKey.protein, NutrientKey.carbs, NutrientKey.fat];

  @override
  Widget build(BuildContext context) {
    return GetBuilder<MealPlannerController>(
      id: MealPlannerController.totalsId,
      builder: (controller) {
        final theme = Theme.of(context);
        final colors = AppColors.of(context);
        final calories = controller.progress[NutrientKey.calories];
        final planned = calories.consumed;
        final consumedCount = controller.items.length - controller.plannedCount;
        return SectionCard(
          key: const ValueKey('planner_totals'),
          title: 'planner_planned_totals'.tr,
          trailing: Text(
            'planner_status_counts'.trParams({
              'logged': '$consumedCount',
              'planned': '${controller.plannedCount}',
            }),
            style: theme.textTheme.labelSmall,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                calories.target == null
                    ? NutritionFormat.calories(planned)
                    : '${NutritionFormat.calories(planned)} / ${NutritionFormat.calories(calories.target)}',
                key: const ValueKey('planner_calories'),
                style: theme.textTheme.titleMedium,
              ),
              if (calories.target != null) ...[
                const SizedBox(height: AppSpacing.xs),
                LinearProgressIndicator(
                  value: calories.progressFraction,
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(3),
                  backgroundColor: theme.colorScheme.surfaceContainerHighest,
                  color: calories.isOver ? colors.warning : colors.calories,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(_goalComparison(calories), key: const ValueKey('planner_goal_comparison'), style: theme.textTheme.bodySmall),
              ],
              if (calories.isIncomplete) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'planner_incomplete'.tr,
                  style: theme.textTheme.bodySmall?.copyWith(color: colors.incomplete),
                ),
              ],
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.lg,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final key in _macros) Text(_macroText(controller.progress[key]), style: theme.textTheme.bodySmall),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Text('planner_not_consumed_note'.tr, style: theme.textTheme.labelSmall),
            ],
          ),
        );
      },
    );
  }

  String _goalComparison(NutrientProgress calories) {
    final remaining = calories.remaining;
    if (remaining == null) return 'value_missing'.tr;
    if (remaining < 0) {
      return 'planner_over_goal'.trParams({'amount': NutritionFormat.calories(-remaining)});
    }
    return 'planner_under_goal'.trParams({'amount': NutritionFormat.calories(remaining)});
  }

  String _macroText(NutrientProgress progress) {
    final key = progress.nutrient;
    final value = NutritionFormat.value(key, progress.consumed);
    final target = progress.target;
    return target == null ? '${key.labelKey.tr}: $value' : '${key.labelKey.tr}: $value / ${NutritionFormat.value(key, target)}';
  }
}
