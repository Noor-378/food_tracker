import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/widgets/section_card.dart';
import '../../../../app/core/widgets/state_views.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../steps_controller.dart';
import 'steps_progress_panel.dart';

class StepsTodayCard extends StatelessWidget {
  const StepsTodayCard({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<StepsController>(
      autoRemove: false,
      id: StepsController.todayId,
      builder: (controller) {
        if (controller.isLoading) return const SizedBox(height: 160, child: LoadingView());
        final error = controller.errorKey;
        if (error != null) return SectionCard(child: ErrorStateView(message: error.tr, onRetry: controller.loadAll));
        final theme = Theme.of(context);
        final colors = AppColors.of(context);
        return SectionCard(
          key: const ValueKey('steps_today'),
          title: 'dashboard_today'.tr,
          trailing: controller.progress.isReached ? Icon(Icons.emoji_events, color: colors.success, size: 22) : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              StepsProgressPanel(progress: controller.progress, large: true),
              if (!controller.isEnabled) ...[
                const SizedBox(height: AppSpacing.md),
                Text('steps_off_message'.tr, key: const ValueKey('steps_off_message'), style: theme.textTheme.bodyMedium),
                const SizedBox(height: AppSpacing.sm),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: FilledButton.icon(
                    key: const ValueKey('steps_turn_on'),
                    onPressed: controller.isBusy ? null : () => controller.setEnabled(true),
                    icon: const Icon(Icons.directions_walk),
                    label: Text('steps_turn_on'.tr),
                  ),
                ),
              ] else if (controller.needsPermission) ...[
                const SizedBox(height: AppSpacing.md),
                Text(
                  'steps_permission_needed'.tr,
                  key: const ValueKey('steps_permission_needed'),
                  style: theme.textTheme.bodyMedium?.copyWith(color: colors.warning),
                ),
                const SizedBox(height: AppSpacing.sm),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: OutlinedButton(
                    key: const ValueKey('steps_grant_permission'),
                    onPressed: controller.isBusy ? null : controller.requestPermission,
                    child: Text('steps_grant_permission'.tr),
                  ),
                ),
              ] else if (!controller.status.serviceRunning) ...[
                const SizedBox(height: AppSpacing.sm),
                Text('steps_background_hint'.tr, key: const ValueKey('steps_background_hint'), style: theme.textTheme.bodySmall),
              ],
            ],
          ),
        );
      },
    );
  }
}
