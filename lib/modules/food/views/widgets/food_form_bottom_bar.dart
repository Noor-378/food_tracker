import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../food_form_controller.dart';

class FoodFormBottomBar extends StatelessWidget {
  const FoodFormBottomBar({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<FoodFormController>(
      id: FoodFormController.stepId,
      builder: (controller) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                if (!controller.isFirstStep)
                  Expanded(
                    child: OutlinedButton(
                      key: const ValueKey('food_form_back'),
                      onPressed: controller.back,
                      child: Text('action_back'.tr),
                    ),
                  ),
                if (!controller.isFirstStep) const SizedBox(width: AppSpacing.md),
                if (!controller.isLastStep)
                  Expanded(
                    child: OutlinedButton(
                      key: const ValueKey('food_form_next'),
                      onPressed: controller.next,
                      child: Text('action_next'.tr),
                    ),
                  ),
                if (!controller.isLastStep) const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: GetBuilder<FoodFormController>(
                    id: FoodFormController.savingId,
                    builder: (controller) => FilledButton(
                      key: const ValueKey('food_form_save'),
                      onPressed: controller.isSaving ? null : controller.saveAndClose,
                      child: controller.isSaving
                          ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
                          : Text('action_save'.tr),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
