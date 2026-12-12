import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/utils/app_formatters.dart';
import '../../../../app/core/utils/nutrition_format.dart';
import '../../../../app/core/widgets/section_card.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../data/models/nutrients.dart';
import '../../calendar_controller.dart';
import '../calendar_view.dart';

class SelectedDayCard extends StatelessWidget {
  const SelectedDayCard({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<CalendarController>(
      id: CalendarController.selectionId,
      builder: (controller) {
        if (controller.isLoading || controller.errorKey != null) return const SizedBox.shrink();
        final theme = Theme.of(context);
        final day = controller.selectedDay;
        final nutrition = controller.selectedNutrition;
        final status = controller.selectedStatus;
        final water = controller.selectedWater;
        final goal = controller.selectedGoal?.calories;
        final calories = nutrition?[NutrientKey.calories];
        Widget line(String label, String value, String key) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                children: [
                  Expanded(child: Text(label, style: theme.textTheme.bodyMedium)),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      value,
                      key: ValueKey(key),
                      textAlign: TextAlign.end,
                      style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            );
        return SectionCard(
          key: const ValueKey('cal_selected'),
          title: day == controller.todayKey ? 'diary_today'.tr : AppFormatters.dayKey(day),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: CalendarView.statusColor(context, status) ?? theme.colorScheme.outlineVariant,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(status.labelKey.tr, key: const ValueKey('cal_status'), style: theme.textTheme.titleSmall),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              if (nutrition == null)
                Text('calendar_nothing_logged'.tr, key: const ValueKey('cal_nothing'), style: theme.textTheme.bodyMedium)
              else ...[
                line('stats_entries'.tr, AppFormatters.number(nutrition.entryCount), 'cal_entries'),
                line('nutrient_calories'.tr, NutritionFormat.calories(calories?.value), 'cal_calories'),
                if (calories != null && calories.missingCount > 0)
                  Text(
                    'calendar_missing_calories'.trParams({'count': AppFormatters.number(calories.missingCount)}),
                    key: const ValueKey('cal_missing'),
                    style: theme.textTheme.bodySmall?.copyWith(color: AppColors.of(context).incomplete),
                  ),
              ],
              if (goal != null) line('calendar_goal'.tr, NutritionFormat.calories(goal), 'cal_goal'),
              if (water != null && water > 0)
                line('water_title'.tr, '${AppFormatters.number(water)} ${'unit_milliliter'.tr}', 'cal_water'),
              const SizedBox(height: AppSpacing.md),
              OutlinedButton.icon(
                key: const ValueKey('cal_open_diary'),
                onPressed: controller.openDiary,
                icon: const Icon(Icons.menu_book_outlined),
                label: Text('calendar_open_diary'.tr),
              ),
            ],
          ),
        );
      },
    );
  }
}
