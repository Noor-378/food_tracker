import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/core/widgets/state_views.dart';
import '../../../app/theme/app_spacing.dart';
import '../food_form_controller.dart';
import 'food_form_steps.dart';

class FoodFormView extends StatelessWidget {
  const FoodFormView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<FoodFormController>();
    final titleKey = controller.isEntry
        ? (controller.isEdit ? 'food_form_edit_title' : 'food_form_add_title')
        : (controller.isEdit ? 'template_form_edit_title' : 'template_form_add_title');
    return Scaffold(
      appBar: AppBar(title: Text(titleKey.tr)),
      body: GetBuilder<FoodFormController>(
        id: FoodFormController.bodyId,
        builder: (controller) {
          if (controller.isLoading) return const LoadingView();
          final loadError = controller.loadErrorKey;
          if (loadError != null) {
            return ErrorStateView(message: loadError.tr, onRetry: controller.load);
          }
          return const Column(
            children: [
              _StepIndicator(),
              Divider(height: 1),
              Expanded(child: _StepContent()),
              _BottomBar(),
            ],
          );
        },
      ),
    );
  }
}

class _StepIndicator extends StatelessWidget {
  const _StepIndicator();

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

class _StepContent extends StatelessWidget {
  const _StepContent();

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

class _BottomBar extends StatelessWidget {
  const _BottomBar();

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
