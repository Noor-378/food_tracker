import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/widgets/section_card.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../steps/steps_controller.dart';
import '../../../steps/views/widgets/steps_progress_panel.dart';

class StepsCard extends StatelessWidget {
  const StepsCard({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<StepsController>(
      autoRemove: false,
      id: StepsController.todayId,
      builder: (controller) {
        if (controller.isLoading || !controller.isEnabled) {
          return const SizedBox.shrink();
        }
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.lg),
          child: SectionCard(
            key: const ValueKey('dashboard_steps'),
            title: 'steps_title'.tr,
            trailing: TextButton(
              key: const ValueKey('dashboard_steps_open'),
              onPressed: controller.openSteps,
              child: Text('dashboard_history'.tr),
            ),
            child: StepsProgressPanel(
              progress: controller.progress,
              keyPrefix: 'dashboard_steps',
            ),
          ),
        );
      },
    );
  }
}
