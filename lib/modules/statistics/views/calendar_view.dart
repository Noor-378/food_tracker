import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/core/utils/app_formatters.dart';
import '../../../app/core/utils/nutrition_format.dart';
import '../../../app/core/widgets/section_card.dart';
import '../../../app/core/widgets/state_views.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../data/models/nutrients.dart';
import '../../../data/models/statistics.dart';
import '../calendar_controller.dart';
import 'statistics_view.dart';

class CalendarView extends StatelessWidget {
  const CalendarView({super.key});

  static Color? statusColor(BuildContext context, DayGoalStatus status) {
    final colors = AppColors.of(context);
    return switch (status) {
      DayGoalStatus.achieved => colors.success,
      DayGoalStatus.missed => colors.warning,
      DayGoalStatus.incomplete => colors.incomplete,
      DayGoalStatus.noGoal => Theme.of(context).colorScheme.primary,
      DayGoalStatus.notTracked => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<CalendarController>();
    return Scaffold(
      appBar: AppBar(
        title: Text('calendar_title'.tr),
        actions: [
          IconButton(
            key: const ValueKey('cal_today'),
            tooltip: 'diary_today'.tr,
            icon: const Icon(Icons.today_outlined),
            onPressed: controller.goToToday,
          ),
        ],
      ),
      body: ListView(
        key: const ValueKey('cal_list'),
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.xl),
        children: [
          GetBuilder<CalendarController>(
            id: CalendarController.streakId,
            builder: (controller) => StreakPanel(streak: controller.streak),
          ),
          const SizedBox(height: AppSpacing.lg),
          const _MonthCard(),
          const SizedBox(height: AppSpacing.lg),
          const _SelectedDayCard(),
        ],
      ),
    );
  }
}

class _MonthCard extends StatelessWidget {
  const _MonthCard();

  @override
  Widget build(BuildContext context) {
    return GetBuilder<CalendarController>(
      id: CalendarController.monthId,
      builder: (controller) {
        final theme = Theme.of(context);
        final cells = controller.cells;
        final today = controller.todayKey;
        return SectionCard(
          key: const ValueKey('cal_month'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  IconButton(
                    key: const ValueKey('cal_prev'),
                    tooltip: 'calendar_previous'.tr,
                    icon: const Icon(Icons.chevron_left),
                    onPressed: controller.previousMonth,
                  ),
                  Expanded(
                    child: Text(
                      AppFormatters.monthYear(controller.month),
                      key: const ValueKey('cal_month_label'),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  IconButton(
                    key: const ValueKey('cal_next'),
                    tooltip: 'calendar_next'.tr,
                    icon: const Icon(Icons.chevron_right),
                    onPressed: controller.canGoNext ? controller.nextMonth : null,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  for (final weekday in controller.weekdayOrder)
                    Expanded(
                      child: Text(
                        AppFormatters.weekdayShort(DateTime(2024, 1, weekday)),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.labelSmall,
                        maxLines: 1,
                        overflow: TextOverflow.clip,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              if (controller.isLoading)
                const SizedBox(height: 240, child: LoadingView())
              else if (controller.errorKey != null)
                ErrorStateView(message: controller.errorKey!.tr, onRetry: controller.load)
              else
                for (var row = 0; row < cells.length ~/ 7; row++)
                  Row(
                    children: [
                      for (final day in cells.sublist(row * 7, row * 7 + 7))
                        Expanded(
                          child: day == null
                              ? const SizedBox(height: 48)
                              : _DayCell(
                                  dayKey: day,
                                  status: controller.statusFor(day),
                                  isToday: day == today,
                                  isSelected: day == controller.selectedDay,
                                  onTap: () => controller.select(day),
                                ),
                        ),
                    ],
                  ),
              const SizedBox(height: AppSpacing.sm),
              const _Legend(),
            ],
          ),
        );
      },
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.dayKey,
    required this.status,
    required this.isToday,
    required this.isSelected,
    required this.onTap,
  });

  final int dayKey;
  final DayGoalStatus status;
  final bool isToday;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dot = CalendarView.statusColor(context, status);
    return Semantics(
      label: '${AppFormatters.dayKey(dayKey)}, ${status.labelKey.tr}',
      selected: isSelected,
      button: true,
      excludeSemantics: true,
      child: InkWell(
        key: ValueKey('cal_day_$dayKey'),
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Container(
          height: 48,
          margin: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: isSelected ? scheme.primaryContainer : null,
            borderRadius: BorderRadius.circular(10),
            border: isToday ? Border.all(color: scheme.primary, width: 1.5) : null,
          ),
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  AppFormatters.number(dayKey % 100),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: isSelected ? scheme.onPrimaryContainer : null,
                    fontWeight: isToday ? FontWeight.w700 : null,
                  ),
                ),
                const SizedBox(height: 3),
                Container(
                  key: ValueKey('cal_dot_${dayKey}_${status.name}'),
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.xs,
      children: [
        for (final status in [DayGoalStatus.achieved, DayGoalStatus.missed, DayGoalStatus.incomplete, DayGoalStatus.noGoal])
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: CalendarView.statusColor(context, status), shape: BoxShape.circle),
              ),
              const SizedBox(width: AppSpacing.xs),
              Flexible(child: Text(status.labelKey.tr, style: theme.textTheme.labelSmall)),
            ],
          ),
      ],
    );
  }
}

class _SelectedDayCard extends StatelessWidget {
  const _SelectedDayCard();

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
