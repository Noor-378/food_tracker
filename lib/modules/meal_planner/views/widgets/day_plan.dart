import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/utils/app_formatters.dart';
import '../../../../app/core/utils/day_key.dart';
import '../../../../app/core/widgets/state_views.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../meal_planner_controller.dart';
import 'meal_section.dart';
import 'plan_totals.dart';

class DayPlan extends StatelessWidget {
  const DayPlan({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<MealPlannerController>(
      id: MealPlannerController.dayId,
      builder: (controller) {
        if (controller.isLoading) return const LoadingView();
        final error = controller.errorKey;
        if (error != null) return ErrorStateView(message: error.tr, onRetry: controller.loadAll);
        return ListView(
          key: const ValueKey('planner_day_list'),
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.xxl),
          children: [
            Text(
              AppFormatters.date(DayKey.toDate(controller.selectedDayKey)),
              key: const ValueKey('planner_selected_date'),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            const PlanTotals(),
            const SizedBox(height: AppSpacing.lg),
            for (final group in controller.groups) ...[
              MealSection(group: group, controller: controller),
              const SizedBox(height: AppSpacing.md),
            ],
          ],
        );
      },
    );
  }
}
