import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/core/constants/app_enums.dart';
import '../../../app/core/utils/app_formatters.dart';
import '../../../app/core/utils/body_format.dart';
import '../../../app/core/utils/day_key.dart';
import '../../../app/core/utils/health_format.dart';
import '../../../app/core/utils/nutrition_format.dart';
import '../../../app/core/widgets/food_entry_tile.dart';
import '../../../app/core/widgets/section_card.dart';
import '../../../app/core/widgets/state_views.dart';
import '../../../app/core/widgets/water_amount_dialog.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../data/models/goal_progress.dart';
import '../../../data/models/nutrients.dart';
import '../dashboard_controller.dart';

class DashboardView extends StatelessWidget {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<DashboardController>();
    return Scaffold(
      appBar: AppBar(
        title: Text('nav_dashboard'.tr),
        actions: [
          IconButton(
            key: const ValueKey('dashboard_goals'),
            tooltip: 'goals_title'.tr,
            icon: const Icon(Icons.flag_outlined),
            onPressed: controller.openGoals,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey('dashboard_add_food'),
        heroTag: 'dashboard_add_food',
        onPressed: () => showAddFoodOptions(context, controller),
        icon: const Icon(Icons.add),
        label: Text('diary_add_food'.tr),
      ),
      body: RefreshIndicator(
        onRefresh: controller.loadAll,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, 96),
          children: const [
            _DateHeader(),
            SizedBox(height: AppSpacing.md),
            _NutritionSection(),
            SizedBox(height: AppSpacing.lg),
            _WaterCard(),
            SizedBox(height: AppSpacing.lg),
            _TodayPlanCard(),
            SizedBox(height: AppSpacing.lg),
            _WeightCard(),
            SizedBox(height: AppSpacing.lg),
            _FastingCard(),
            _MealsCard(),
            SizedBox(height: AppSpacing.lg),
            _RecentEntriesCard(),
          ],
        ),
      ),
    );
  }

  static Future<void> showAddFoodOptions(BuildContext context, DashboardController controller, {MealType? mealType}) {
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              key: const ValueKey('dashboard_add_new'),
              leading: const Icon(Icons.edit_note),
              title: Text('diary_add_new'.tr),
              onTap: () {
                Navigator.of(sheetContext).pop();
                controller.openAddFood(mealType: mealType);
              },
            ),
            ListTile(
              key: const ValueKey('dashboard_add_saved'),
              leading: const Icon(Icons.bookmarks_outlined),
              title: Text('diary_add_saved'.tr),
              subtitle: Text('diary_add_saved_hint'.tr),
              onTap: () {
                Navigator.of(sheetContext).pop();
                controller.openPicker(mealType: mealType);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _DateHeader extends StatelessWidget {
  const _DateHeader();

  @override
  Widget build(BuildContext context) {
    return GetBuilder<DashboardController>(
      id: DashboardController.headerId,
      builder: (controller) => Text(
        '${'dashboard_today'.tr} · ${AppFormatters.date(DayKey.toDate(controller.dayKey))}',
        style: Theme.of(context).textTheme.titleMedium,
      ),
    );
  }
}

class _NutritionSection extends StatelessWidget {
  const _NutritionSection();

  @override
  Widget build(BuildContext context) {
    return GetBuilder<DashboardController>(
      id: DashboardController.nutritionId,
      builder: (controller) {
        if (controller.isLoading) {
          return const SizedBox(height: 220, child: LoadingView());
        }
        final error = controller.errorKey;
        if (error != null) {
          return SectionCard(child: ErrorStateView(message: error.tr, onRetry: controller.loadAll));
        }
        return Column(
          children: [
            _CaloriesCard(controller: controller),
            const SizedBox(height: AppSpacing.lg),
            _MacrosCard(progress: controller.progress),
          ],
        );
      },
    );
  }
}

class _CaloriesCard extends StatelessWidget {
  const _CaloriesCard({required this.controller});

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
      trailing: calories.isIncomplete ? const _IncompleteBadge() : null,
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
                        backgroundColor: theme.colorScheme.surfaceContainerHighest,
                        color: calories.isOver ? colors.warning : colors.calories,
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
                              calories.consumed == null ? '—' : AppFormatters.number(calories.consumed, maxDecimals: 0),
                              key: const ValueKey('dashboard_calories_consumed'),
                              style: theme.textTheme.titleLarge,
                            ),
                            Text('unit_kcal'.tr, style: theme.textTheme.bodySmall),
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
                    _StatLine(label: 'dashboard_consumed'.tr, value: NutritionFormat.calories(calories.consumed)),
                    _StatLine(
                      label: 'dashboard_target'.tr,
                      value: hasTarget ? NutritionFormat.calories(calories.target) : 'goals_not_set'.tr,
                    ),
                    if (hasTarget) _RemainingLine(progress: calories),
                  ],
                ),
              ),
            ],
          ),
          if (calories.status == GoalStatus.unknown) ...[
            const SizedBox(height: AppSpacing.md),
            Text('dashboard_calories_unknown'.tr, style: theme.textTheme.bodySmall),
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

class _RemainingLine extends StatelessWidget {
  const _RemainingLine({required this.progress});

  final NutrientProgress progress;

  @override
  Widget build(BuildContext context) {
    final remaining = progress.remaining;
    if (remaining == null) {
      return _StatLine(label: 'dashboard_remaining'.tr, value: 'value_missing'.tr);
    }
    if (remaining < 0) {
      return _StatLine(
        label: 'dashboard_over'.tr,
        value: NutritionFormat.value(progress.nutrient, -remaining),
        color: AppColors.of(context).warning,
      );
    }
    return _StatLine(label: 'dashboard_remaining'.tr, value: NutritionFormat.value(progress.nutrient, remaining));
  }
}

class _StatLine extends StatelessWidget {
  const _StatLine({required this.label, required this.value, this.color});

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(child: Text(label, style: theme.textTheme.bodyMedium)),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600, color: color),
            ),
          ),
        ],
      ),
    );
  }
}

class _IncompleteBadge extends StatelessWidget {
  const _IncompleteBadge();

  @override
  Widget build(BuildContext context) {
    final color = AppColors.of(context).incomplete;
    return Tooltip(
      message: 'dashboard_incomplete_hint'.tr,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.info_outline, size: 16, color: color),
          const SizedBox(width: AppSpacing.xs),
          Text('dashboard_incomplete'.tr, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: color)),
        ],
      ),
    );
  }
}

class _MacrosCard extends StatelessWidget {
  const _MacrosCard({required this.progress});

  final DailyGoalProgress progress;

  static const List<NutrientKey> _macros = [
    NutrientKey.protein,
    NutrientKey.carbs,
    NutrientKey.fat,
    NutrientKey.fiber,
  ];

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      key: const ValueKey('dashboard_macros'),
      title: 'dashboard_macros'.tr,
      child: Column(
        children: [
          for (final key in _macros) _MacroRow(progress: progress[key]),
        ],
      ),
    );
  }
}

class _MacroRow extends StatelessWidget {
  const _MacroRow({required this.progress});

  final NutrientProgress progress;

  Color _color(AppColors colors) => switch (progress.nutrient) {
        NutrientKey.protein => colors.protein,
        NutrientKey.carbs => colors.carbs,
        NutrientKey.fat => colors.fat,
        _ => colors.fiber,
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final key = progress.nutrient;
    final consumed = progress.consumed == null ? 'value_missing'.tr : NutritionFormat.value(key, progress.consumed);
    final amount = progress.target == null ? consumed : '$consumed / ${NutritionFormat.value(key, progress.target)}';
    return Padding(
      key: ValueKey('macro_${key.name}'),
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(key.labelKey.tr, style: theme.textTheme.bodyMedium)),
              if (progress.isIncomplete) ...[
                Tooltip(
                  message: 'dashboard_incomplete_hint'.tr,
                  child: Icon(Icons.info_outline, size: 16, color: colors.incomplete, key: ValueKey('incomplete_${key.name}')),
                ),
                const SizedBox(width: AppSpacing.xs),
              ],
              Flexible(child: Text(amount, textAlign: TextAlign.end, style: theme.textTheme.bodySmall)),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          LinearProgressIndicator(
            value: progress.target == null ? 0 : progress.progressFraction,
            minHeight: 6,
            borderRadius: BorderRadius.circular(3),
            backgroundColor: theme.colorScheme.surfaceContainerHighest,
            color: progress.isOver ? colors.warning : _color(colors),
          ),
        ],
      ),
    );
  }
}

class _WaterCard extends StatelessWidget {
  const _WaterCard();

  @override
  Widget build(BuildContext context) {
    return GetBuilder<DashboardController>(
      id: DashboardController.waterId,
      builder: (controller) {
        final theme = Theme.of(context);
        final colors = AppColors.of(context);
        final water = controller.water;
        final goal = water.goalMl;
        final unit = 'unit_milliliter'.tr;
        return SectionCard(
          key: const ValueKey('dashboard_water'),
          title: 'dashboard_water'.tr,
          trailing: TextButton(
            key: const ValueKey('dashboard_water_history'),
            onPressed: controller.openWater,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (water.isReached) ...[
                  Icon(Icons.check_circle, color: colors.success, size: 18),
                  const SizedBox(width: AppSpacing.xs),
                ],
                Text('dashboard_history'.tr),
              ],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                goal == null
                    ? '${AppFormatters.number(water.totalMl)} $unit'
                    : '${AppFormatters.number(water.totalMl)} / ${AppFormatters.number(goal)} $unit',
                key: const ValueKey('dashboard_water_total'),
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.sm),
              LinearProgressIndicator(
                value: water.progressFraction,
                minHeight: 8,
                borderRadius: BorderRadius.circular(4),
                backgroundColor: theme.colorScheme.surfaceContainerHighest,
                color: colors.water,
              ),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  for (final amount in DashboardController.quickWaterAmounts)
                    FilledButton.tonalIcon(
                      key: ValueKey('water_add_$amount'),
                      onPressed: controller.isAddingWater ? null : () => controller.addWater(amount),
                      icon: const Icon(Icons.water_drop_outlined),
                      label: Text('+${AppFormatters.number(amount)} $unit'),
                    ),
                  OutlinedButton(
                    key: const ValueKey('water_add_custom'),
                    onPressed: controller.isAddingWater ? null : () => _addCustom(context, controller),
                    child: Text('dashboard_water_custom'.tr),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  static Future<void> _addCustom(BuildContext context, DashboardController controller) async {
    final amount = await showDialog<int>(context: context, builder: (_) => const WaterAmountDialog());
    if (amount != null) await controller.addWater(amount);
  }
}

class _TodayPlanCard extends StatelessWidget {
  const _TodayPlanCard();

  @override
  Widget build(BuildContext context) {
    return GetBuilder<DashboardController>(
      id: DashboardController.planId,
      builder: (controller) {
        final items = controller.plannedItems;
        return SectionCard(
          key: const ValueKey('dashboard_plan'),
          title: 'dashboard_plan'.tr,
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          trailing: TextButton(
            key: const ValueKey('dashboard_open_planner'),
            onPressed: controller.openPlanner,
            child: Text('dashboard_open_planner'.tr),
          ),
          child: items.isEmpty
              ? Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
                  child: Text('dashboard_plan_empty'.tr, style: Theme.of(context).textTheme.bodySmall),
                )
              : Column(
                  children: [
                    for (final item in items)
                      ListTile(
                        key: ValueKey('dashboard_plan_item_${item.id}'),
                        dense: true,
                        title: Text(item.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                        subtitle: Text(
                          '${item.mealType.labelKey.tr} · ${NutritionFormat.calories(item.totals.calories)}',
                        ),
                        trailing: controller.loggingPlanItems.contains(item.id)
                            ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
                            : FilledButton.tonal(
                                key: ValueKey('dashboard_plan_log_${item.id}'),
                                onPressed: () => controller.logPlanItem(item.id!),
                                child: Text('planner_log'.tr),
                              ),
                      ),
                  ],
                ),
        );
      },
    );
  }
}

class _WeightCard extends StatelessWidget {
  const _WeightCard();

  @override
  Widget build(BuildContext context) {
    return GetBuilder<DashboardController>(
      id: DashboardController.weightId,
      builder: (controller) {
        final theme = Theme.of(context);
        final summary = controller.weightSummary;
        final latest = summary.latest;
        return SectionCard(
          key: const ValueKey('dashboard_weight'),
          title: 'weight_title'.tr,
          trailing: TextButton(
            key: const ValueKey('dashboard_open_weight'),
            onPressed: controller.openWeight,
            child: Text(latest == null ? 'weight_add'.tr : 'dashboard_history'.tr),
          ),
          child: latest == null
              ? Text('weight_none'.tr, style: theme.textTheme.bodySmall)
              : Row(
                  children: [
                    Expanded(
                      child: Text(
                        BodyFormat.weight(latest.weightKg, controller.weightUnit),
                        key: const ValueKey('dashboard_weight_latest'),
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                    if (summary.changeFromPrevious != null)
                      Text(
                        BodyFormat.weightChange(summary.changeFromPrevious, controller.weightUnit),
                        key: const ValueKey('dashboard_weight_change'),
                        style: theme.textTheme.bodyMedium,
                      ),
                  ],
                ),
        );
      },
    );
  }
}

class _FastingCard extends StatelessWidget {
  const _FastingCard();

  @override
  Widget build(BuildContext context) {
    return GetBuilder<DashboardController>(
      id: DashboardController.fastingId,
      builder: (controller) {
        final session = controller.activeFast;
        if (session == null) return const SizedBox.shrink();
        final theme = Theme.of(context);
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.lg),
          child: SectionCard(
            key: const ValueKey('dashboard_fasting'),
            title: 'fasting_in_progress'.tr,
            trailing: TextButton(
              key: const ValueKey('dashboard_open_fasting'),
              onPressed: controller.openFasting,
              child: Text('dashboard_open'.tr),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'fasting_since'.trParams({'time': AppFormatters.dateTime(session.start)}),
                  key: const ValueKey('dashboard_fasting_start'),
                  style: theme.textTheme.bodyMedium,
                ),
                Text(
                  'fasting_until'.trParams({
                    'time': AppFormatters.dateTime(session.targetEnd),
                    'target': HealthFormat.targetHours(session.targetMinutes),
                  }),
                  key: const ValueKey('dashboard_fasting_target'),
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _MealsCard extends StatelessWidget {
  const _MealsCard();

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
        if (controller.isLoading || controller.errorKey != null) return const SizedBox.shrink();
        return SectionCard(
          key: const ValueKey('dashboard_meals'),
          title: 'dashboard_meals'.tr,
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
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
                        : 'dashboard_meal_items'.trParams({'count': '${meal.entryCount}'}),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (meal.entryCount > 0) Text(NutritionFormat.calories(meal.summary[NutrientKey.calories].value)),
                      IconButton(
                        key: ValueKey('meal_add_${meal.mealType.name}'),
                        tooltip: 'action_add'.tr,
                        icon: const Icon(Icons.add_circle_outline),
                        onPressed: () => DashboardView.showAddFoodOptions(context, controller, mealType: meal.mealType),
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

class _RecentEntriesCard extends StatelessWidget {
  const _RecentEntriesCard();

  @override
  Widget build(BuildContext context) {
    return GetBuilder<DashboardController>(
      id: DashboardController.entriesId,
      builder: (controller) {
        if (controller.isLoading || controller.errorKey != null) return const SizedBox.shrink();
        final recent = controller.recentEntries;
        return SectionCard(
          key: const ValueKey('dashboard_entries'),
          title: 'dashboard_recent'.tr,
          trailing: controller.entries.isEmpty
              ? null
              : TextButton(
                  key: const ValueKey('dashboard_see_all'),
                  onPressed: controller.openDiary,
                  child: Text('dashboard_see_all'.tr),
                ),
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          child: recent.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Text('dashboard_no_entries'.tr, textAlign: TextAlign.center),
                )
              : Column(
                  children: [
                    for (final entry in recent)
                      FoodEntryTile(
                        key: ValueKey('dashboard_entry_${entry.id}'),
                        entry: entry,
                        onTap: () => controller.openEntry(entry.id!),
                      ),
                  ],
                ),
        );
      },
    );
  }
}
