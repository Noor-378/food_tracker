import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/widgets/section_card.dart';
import '../../../../app/core/widgets/state_views.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../dashboard_controller.dart';
import 'calories_card.dart';
import 'macros_card.dart';

class NutritionSection extends StatelessWidget {
  const NutritionSection({super.key});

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
          return SectionCard(
            child: ErrorStateView(
              message: error.tr,
              onRetry: controller.loadAll,
            ),
          );
        }
        return Column(
          children: [
            CaloriesCard(controller: controller),
            const SizedBox(height: AppSpacing.lg),
            MacrosCard(progress: controller.progress),
          ],
        );
      },
    );
  }
}
