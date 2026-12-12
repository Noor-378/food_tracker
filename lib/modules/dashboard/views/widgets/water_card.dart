import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/utils/app_formatters.dart';
import '../../../../app/core/widgets/section_card.dart';
import '../../../../app/core/widgets/water_amount_dialog.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../dashboard_controller.dart';

class WaterCard extends StatelessWidget {
  const WaterCard({super.key});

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
                      onPressed: controller.isAddingWater
                          ? null
                          : () => controller.addWater(amount),
                      icon: const Icon(Icons.water_drop_outlined),
                      label: Text('+${AppFormatters.number(amount)} $unit'),
                    ),
                  OutlinedButton(
                    key: const ValueKey('water_add_custom'),
                    onPressed: controller.isAddingWater
                        ? null
                        : () => _addCustom(context, controller),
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

  static Future<void> _addCustom(
    BuildContext context,
    DashboardController controller,
  ) async {
    final amount = await showDialog<int>(
      context: context,
      builder: (_) => const WaterAmountDialog(),
    );
    if (amount != null) await controller.addWater(amount);
  }
}
