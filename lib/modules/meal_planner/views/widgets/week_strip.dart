import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/utils/app_formatters.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../data/models/meal_plan.dart';
import '../../meal_planner_controller.dart';
import 'day_chip.dart';

class WeekStrip extends StatelessWidget {
  const WeekStrip({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<MealPlannerController>(
      id: MealPlannerController.weekId,
      builder: (controller) {
        final theme = Theme.of(context);
        final week = controller.week;
        return Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.sm, AppSpacing.sm, AppSpacing.sm, AppSpacing.md),
          child: Column(
            children: [
              Row(
                children: [
                  IconButton(
                    key: const ValueKey('planner_prev_week'),
                    tooltip: 'planner_prev_week'.tr,
                    icon: const Icon(Icons.chevron_left),
                    onPressed: () => controller.changeWeek(-1),
                  ),
                  Expanded(
                    child: Text(
                      '${AppFormatters.dayKey(week.startDayKey)} – ${AppFormatters.dayKey(week.endDayKey)}',
                      key: const ValueKey('planner_week_label'),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleSmall,
                    ),
                  ),
                  IconButton(
                    key: const ValueKey('planner_next_week'),
                    tooltip: 'planner_next_week'.tr,
                    icon: const Icon(Icons.chevron_right),
                    onPressed: () => controller.changeWeek(1),
                  ),
                ],
              ),
              Row(
                children: [
                  for (final day in controller.weekDays)
                    Expanded(
                      child: DayChip(
                        dayKey: day,
                        overview: controller.weekOverview[day] ?? PlanDayOverview.empty(day),
                        isSelected: day == controller.selectedDayKey,
                        isToday: day == controller.todayKey,
                        onTap: () => controller.selectDay(day),
                      ),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
