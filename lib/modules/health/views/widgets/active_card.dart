import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/widgets/section_card.dart';
import '../../../../app/core/widgets/state_views.dart';
import '../../fasting_controller.dart';
import 'running_panel.dart';
import 'start_panel.dart';

class ActiveCard extends StatelessWidget {
  const ActiveCard({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<FastingController>(
      id: FastingController.activeId,
      builder: (controller) {
        if (controller.isLoading) return const SizedBox(height: 200, child: LoadingView());
        final error = controller.errorKey;
        if (error != null) return ErrorStateView(message: error.tr, onRetry: controller.loadActive);
        final session = controller.active;
        return SectionCard(
          key: const ValueKey('fasting_active_card'),
          title: session == null ? 'fasting_new'.tr : 'fasting_in_progress'.tr,
          child: session == null ? StartPanel(controller: controller) : RunningPanel(session: session, controller: controller),
        );
      },
    );
  }
}
