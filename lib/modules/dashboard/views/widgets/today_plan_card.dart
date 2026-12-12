import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/utils/nutrition_format.dart';
import '../../../../app/core/widgets/section_card.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../dashboard_controller.dart';

class TodayPlanCard extends StatelessWidget {
  const TodayPlanCard({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<DashboardController>(
      id: DashboardController.planId,
      builder: (controller) {
        final items = controller.plannedItems;
        return SectionCard(
          key: const ValueKey('dashboard_plan'),
          title: 'dashboard_plan'.tr,
          // padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          trailing: TextButton(
            key: const ValueKey('dashboard_open_planner'),
            onPressed: controller.openPlanner,
            child: Text('dashboard_open_planner'.tr),
          ),
          child: items.isEmpty
              ? Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.sm,
                  ),
                  child: Text(
                    'dashboard_plan_empty'.tr,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                )
              : Column(
                  children: [
                    for (final item in items)
                      ListTile(
                        key: ValueKey('dashboard_plan_item_${item.id}'),
                        dense: true,
                        title: Text(
                          item.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(
                          '${item.mealType.labelKey.tr} · ${NutritionFormat.calories(item.totals.calories)}',
                        ),
                        trailing: controller.loggingPlanItems.contains(item.id)
                            ? const SizedBox.square(
                                dimension: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : FilledButton.tonal(
                                key: ValueKey('dashboard_plan_log_${item.id}'),
                                onPressed: () =>
                                    controller.logPlanItem(item.id!),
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
