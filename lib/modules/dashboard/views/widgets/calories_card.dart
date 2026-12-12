import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/utils/app_formatters.dart';
import '../../../../app/core/utils/nutrition_format.dart';
import '../../../../app/core/widgets/section_card.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../data/models/goal_progress.dart';
import '../../../../data/models/nutrients.dart';
import '../../dashboard_controller.dart';
import 'incomplete_badge.dart';
import 'remaining_line.dart';
import 'stat_line.dart';

class CaloriesCard extends StatelessWidget {
  const CaloriesCard({super.key, required this.controller});

  final DashboardController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final calories = controller.progress[NutrientKey.calories];
    final hasTarget = calories.target != null;
    return SectionCard(
      key: const ValueKey('dashboard_calories'),
      title: 'nutrient_calories'.tr,
      trailing: calories.isIncomplete ? const IncompleteBadge() : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              SizedBox.square(
                dimension: 104,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox.expand(
                      child: CircularProgressIndicator(
                        value: hasTarget ? calories.progressFraction : 0,
                        strokeWidth: 10,
                        backgroundColor:
                            theme.colorScheme.surfaceContainerHighest,
                        color: calories.isOver
                            ? colors.warning
                            : colors.calories,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              calories.consumed == null
                                  ? '—'
                                  : AppFormatters.number(
                                      calories.consumed,
                                      maxDecimals: 0,
                                    ),
                              key: const ValueKey(
                                'dashboard_calories_consumed',
                              ),
                              style: theme.textTheme.titleLarge,
                            ),
                            Text(
                              'unit_kcal'.tr,
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    StatLine(
                      label: 'dashboard_consumed'.tr,
                      value: NutritionFormat.calories(calories.consumed),
                    ),
                    StatLine(
                      label: 'dashboard_target'.tr,
                      value: hasTarget
                          ? NutritionFormat.calories(calories.target)
                          : 'goals_not_set'.tr,
                    ),
                    if (hasTarget) RemainingLine(progress: calories),
                  ],
                ),
              ),
            ],
          ),
          if (calories.status == GoalStatus.unknown) ...[
            const SizedBox(height: AppSpacing.md),
            Text(
              'dashboard_calories_unknown'.tr,
              style: theme.textTheme.bodySmall,
            ),
          ],
          if (!controller.progress.hasGoal) ...[
            const SizedBox(height: AppSpacing.md),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                key: const ValueKey('dashboard_set_goals'),
                onPressed: controller.openGoals,
                icon: const Icon(Icons.flag_outlined),
                label: Text('dashboard_set_goals'.tr),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
