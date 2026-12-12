import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../food_form_controller.dart';
import '../food_form_steps.dart';

class StepContent extends StatelessWidget {
  const StepContent({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<FoodFormController>(
      id: FoodFormController.stepId,
      builder: (controller) {
        final child = switch (controller.step) {
          FoodFormStep.basic => const BasicStep(),
          FoodFormStep.nutrition => const NutritionStep(),
          FoodFormStep.portion => const PortionStep(),
          FoodFormStep.details => const DetailsStep(),
        };
        return Form(
          key: ValueKey(controller.step),
          autovalidateMode:
              controller.showErrors ? AutovalidateMode.always : AutovalidateMode.onUserInteraction,
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [child],
          ),
        );
      },
    );
  }
}
