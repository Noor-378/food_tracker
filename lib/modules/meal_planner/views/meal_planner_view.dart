import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/core/utils/app_formatters.dart';
import '../../../app/core/utils/day_key.dart';
import '../../../app/core/utils/nutrition_format.dart';
import '../../../app/core/widgets/app_feedback.dart';
import '../../../app/core/widgets/section_card.dart';
import '../../../app/core/widgets/state_views.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../data/models/goal_progress.dart';
import '../../../data/models/meal_plan.dart';
import '../../../data/models/nutrients.dart';
import '../meal_planner_controller.dart';

enum PlanItemAction { log, edit, revert, delete }

class MealPlannerView extends StatelessWidget {
  const MealPlannerView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<MealPlannerController>();
    return Scaffold(
      appBar: AppBar(
        title: Text('planner_title'.tr),
        actions: [
          IconButton(
            key: const ValueKey('planner_today'),
            tooltip: 'diary_today'.tr,
            icon: const Icon(Icons.today_outlined),
            onPressed: controller.goToToday,
          ),
          IconButton(
            key: const ValueKey('planner_shopping'),
            tooltip: 'shopping_from_week'.tr,
            icon: const Icon(Icons.shopping_cart_outlined),
            onPressed: controller.openShopping,
          ),
          IconButton(
            key: const ValueKey('planner_copy_day'),
            tooltip: 'planner_copy_day'.tr,
            icon: const Icon(Icons.copy_all_outlined),
            onPressed: () => _copyDay(context, controller),
          ),
        ],
      ),
      body: const Column(
        children: [
          _WeekStrip(),
          Divider(height: 1),
          Expanded(child: _DayPlan()),
        ],
      ),
    );
  }

  static Future<void> _copyDay(BuildContext context, MealPlannerController controller) async {
    if (controller.items.isEmpty) {
      AppFeedback.error('planner_copy_empty'.tr);
      return;
    }
    final source = DayKey.toDate(controller.selectedDayKey);
    final picked = await showDatePicker(
      context: context,
      initialDate: source.add(const Duration(days: 1)),
      firstDate: DateTime(source.year - 1),
      lastDate: DateTime(source.year + 2),
      helpText: 'planner_copy_to'.tr,
    );
    if (picked != null) await controller.copyDayTo(DayKey.fromDate(picked));
  }
}

class _WeekStrip extends StatelessWidget {
  const _WeekStrip();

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
                      child: _DayChip(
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

class _DayChip extends StatelessWidget {
  const _DayChip({
    required this.dayKey,
    required this.overview,
    required this.isSelected,
    required this.isToday,
    required this.onTap,
  });

  final int dayKey;
  final PlanDayOverview overview;
  final bool isSelected;
  final bool isToday;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final date = DayKey.toDate(dayKey);
    final foreground = isSelected ? scheme.onPrimary : scheme.onSurface;
    final calories = overview.calories.value;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Material(
        color: isSelected ? scheme.primary : scheme.surfaceContainerHighest.withValues(alpha: 0.5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radius),
          side: isToday && !isSelected ? BorderSide(color: scheme.primary) : BorderSide.none,
        ),
        child: InkWell(
          key: ValueKey('planner_day_$dayKey'),
          borderRadius: BorderRadius.circular(AppSpacing.radius),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Column(
              children: [
                Text(
                  AppFormatters.weekdayShort(date),
                  maxLines: 1,
                  overflow: TextOverflow.clip,
                  style: theme.textTheme.labelSmall?.copyWith(color: foreground),
                ),
                Text(
                  AppFormatters.number(date.day),
                  style: theme.textTheme.titleSmall?.copyWith(color: foreground, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                FittedBox(
                  child: Text(
                    overview.isEmpty ? '·' : (calories == null ? '?' : AppFormatters.number(calories, maxDecimals: 0)),
                    style: theme.textTheme.labelSmall?.copyWith(color: foreground),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DayPlan extends StatelessWidget {
  const _DayPlan();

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
            const _PlanTotals(),
            const SizedBox(height: AppSpacing.lg),
            for (final group in controller.groups) ...[
              _MealSection(group: group, controller: controller),
              const SizedBox(height: AppSpacing.md),
            ],
          ],
        );
      },
    );
  }
}

class _PlanTotals extends StatelessWidget {
  const _PlanTotals();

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

class _MealSection extends StatelessWidget {
  const _MealSection({required this.group, required this.controller});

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
                for (final item in group.items) _PlanItemTile(item: item, controller: controller),
              ],
            ),
    );
  }
}

class _PlanItemTile extends StatelessWidget {
  const _PlanItemTile({required this.item, required this.controller});

  final MealPlanItem item;
  final MealPlannerController controller;

  String _portion() {
    final quantity = item.plannedQuantity;
    final unit = item.plannedUnit;
    if (quantity != null && unit != null) return NutritionFormat.quantity(quantity, unit);
    return NutritionFormat.referenceBasis(item.reference);
  }

  void _onAction(PlanItemAction action) {
    switch (action) {
      case PlanItemAction.log:
        controller.logItem(item);
      case PlanItemAction.edit:
        controller.openEditItem(item);
      case PlanItemAction.revert:
        controller.revertItem(item);
      case PlanItemAction.delete:
        controller.deleteItem(item);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final id = item.id!;
    final isBusy = controller.busyItems.contains(id);
    final canLog = item.isPlanned && !controller.isFutureDay;
    return ListTile(
      key: ValueKey('plan_item_$id'),
      onTap: item.isPlanned ? () => controller.openEditItem(item) : null,
      title: Text(
        item.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: item.isConsumed ? theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant) : null,
      ),
      subtitle: Text(
        [
          _portion(),
          NutritionFormat.calories(item.totals.calories),
          if (item.isConsumed) (item.isEntryMissing ? 'planner_entry_missing' : 'planner_status_logged').tr,
        ].join(' · '),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      leading: item.isConsumed
          ? Icon(Icons.check_circle, color: item.isEntryMissing ? colors.warning : colors.success, key: ValueKey('plan_item_logged_$id'))
          : IconButton(
              key: ValueKey('plan_item_log_$id'),
              tooltip: 'planner_log'.tr,
              icon: isBusy
                  ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.radio_button_unchecked),
              onPressed: canLog && !isBusy ? () => controller.logItem(item) : null,
            ),
      trailing: PopupMenuButton<PlanItemAction>(
        key: ValueKey('plan_item_menu_$id'),
        tooltip: 'action_more'.tr,
        onSelected: _onAction,
        itemBuilder: (_) => [
          if (canLog) PopupMenuItem(value: PlanItemAction.log, child: Text('planner_log'.tr)),
          if (item.isPlanned) PopupMenuItem(value: PlanItemAction.edit, child: Text('action_edit'.tr)),
          if (item.isConsumed) PopupMenuItem(value: PlanItemAction.revert, child: Text('planner_revert'.tr)),
          PopupMenuItem(value: PlanItemAction.delete, child: Text('action_delete'.tr)),
        ],
      ),
    );
  }
}
