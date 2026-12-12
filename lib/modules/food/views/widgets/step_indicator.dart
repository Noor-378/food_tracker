import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../food_form_controller.dart';

class StepIndicator extends StatelessWidget {
  const StepIndicator({super.key});

  static const _labels = {
    FoodFormStep.basic: 'food_step_basic',
    FoodFormStep.nutrition: 'food_step_nutrition',
    FoodFormStep.portion: 'food_step_portion',
    FoodFormStep.details: 'food_step_details',
  };

  @override
  Widget build(BuildContext context) {
    return GetBuilder<FoodFormController>(
      id: FoodFormController.stepId,
      builder: (controller) {
        final scheme = Theme.of(context).colorScheme;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.sm),
          child: Row(
            children: [
              for (final step in FoodFormStep.values)
                Expanded(
                  child: InkWell(
                    key: ValueKey('step_${step.name}'),
                    borderRadius: BorderRadius.circular(AppSpacing.radius),
                    onTap: () => controller.goToStep(step),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: 14,
                            backgroundColor:
                                step == controller.step ? scheme.primary : scheme.surfaceContainerHighest,
                            foregroundColor:
                                step == controller.step ? scheme.onPrimary : scheme.onSurfaceVariant,
                            child: Text('${step.index + 1}'),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            _labels[step]!.tr,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
