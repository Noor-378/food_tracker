import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/utils/app_formatters.dart';
import '../../../../app/core/widgets/section_card.dart';
import '../../../../app/core/widgets/state_views.dart';
import '../../../../app/core/widgets/water_amount_dialog.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../water_controller.dart';

class WaterTodayCard extends StatelessWidget {
  const WaterTodayCard({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<WaterController>(
      id: WaterController.todayId,
      builder: (controller) {
        if (controller.isLoading) return const SizedBox(height: 200, child: LoadingView());
        final error = controller.errorKey;
        if (error != null) return SectionCard(child: ErrorStateView(message: error.tr, onRetry: controller.loadAll));
        final theme = Theme.of(context);
        final colors = AppColors.of(context);
        final progress = controller.progress;
        final unit = 'unit_milliliter'.tr;
        final goal = progress.goalMl;
        return SectionCard(
          key: const ValueKey('water_today'),
          title: 'dashboard_today'.tr,
          trailing: progress.isReached ? Icon(Icons.check_circle, color: colors.success, size: 20) : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                goal == null
                    ? '${AppFormatters.number(progress.totalMl)} $unit'
                    : '${AppFormatters.number(progress.totalMl)} / ${AppFormatters.number(goal)} $unit',
                key: const ValueKey('water_today_total'),
                style: theme.textTheme.headlineSmall,
              ),
              const SizedBox(height: AppSpacing.sm),
              LinearProgressIndicator(
                value: progress.progressFraction,
                minHeight: 10,
                borderRadius: BorderRadius.circular(5),
                color: colors.water,
                backgroundColor: theme.colorScheme.surfaceContainerHighest,
              ),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  for (final amount in const [150, 250, 500])
                    FilledButton.tonal(
                      key: ValueKey('water_screen_add_$amount'),
                      onPressed: controller.isAdding ? null : () => controller.addWater(amount),
                      child: Text('+${AppFormatters.number(amount)} $unit'),
                    ),
                  OutlinedButton(
                    key: const ValueKey('water_screen_custom'),
                    onPressed: controller.isAdding ? null : () => _addCustom(context, controller),
                    child: Text('dashboard_water_custom'.tr),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              if (controller.logs.isEmpty)
                Text('water_no_logs'.tr, style: theme.textTheme.bodySmall)
              else
                for (final log in controller.logs)
                  ListTile(
                    key: ValueKey('water_log_${log.id}'),
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    leading: Icon(Icons.water_drop_outlined, color: colors.water),
                    title: Text('${AppFormatters.number(log.amountMl)} $unit'),
                    subtitle: Text(AppFormatters.time(log.loggedAt)),
                    trailing: IconButton(
                      key: ValueKey('water_log_delete_${log.id}'),
                      tooltip: 'action_delete'.tr,
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => controller.deleteLog(log),
                    ),
                  ),
            ],
          ),
        );
      },
    );
  }

  static Future<void> _addCustom(BuildContext context, WaterController controller) async {
    final amount = await showDialog<int>(context: context, builder: (_) => const WaterAmountDialog());
    if (amount != null) await controller.addWater(amount);
  }
}
