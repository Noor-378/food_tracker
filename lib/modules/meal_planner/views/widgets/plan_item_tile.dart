import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/utils/nutrition_format.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../data/models/meal_plan.dart';
import '../../meal_planner_controller.dart';
import '../meal_planner_view.dart';

class PlanItemTile extends StatelessWidget {
  const PlanItemTile({super.key, required this.item, required this.controller});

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
