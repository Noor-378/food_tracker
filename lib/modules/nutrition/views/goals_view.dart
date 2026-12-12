import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/core/utils/app_formatters.dart';
import '../../../app/core/utils/nutrition_format.dart';
import '../../../app/core/widgets/section_card.dart';
import '../../../app/core/widgets/state_views.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../data/models/nutrition_goal.dart';
import '../../food/views/food_form_steps.dart';
import '../goals_controller.dart';

class GoalsView extends StatelessWidget {
  const GoalsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('goals_title'.tr)),
      body: GetBuilder<GoalsController>(
        id: GoalsController.bodyId,
        builder: (controller) {
          if (controller.isLoading) return const LoadingView();
          final error = controller.errorKey;
          if (error != null) return ErrorStateView(message: error.tr, onRetry: controller.load);
          return Form(
            autovalidateMode:
                controller.showErrors ? AutovalidateMode.always : AutovalidateMode.onUserInteraction,
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                Text('goals_hint'.tr, style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: AppSpacing.lg),
                SectionCard(
                  title: 'goals_nutrition_section'.tr,
                  child: Column(
                    children: [
                      for (final key in NutritionGoal.trackedNutrients) ...[
                        AppNumberField(
                          key: ValueKey('goal_${key.name}'),
                          controller: controller.targetControllers[key]!,
                          label: key.labelKey.tr,
                          suffix: key.unitKey.tr,
                          hint: 'goals_not_set'.tr,
                          validator: (value) => controller.validateTarget(key, value)?.tr,
                        ),
                        const SizedBox(height: AppSpacing.md),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                SectionCard(
                  title: 'goals_water_section'.tr,
                  child: AppNumberField(
                    key: const ValueKey('goal_water'),
                    controller: controller.waterController,
                    label: 'goals_water_label'.tr,
                    suffix: 'unit_milliliter'.tr,
                    validator: (value) => controller.validateWater(value)?.tr,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                GetBuilder<GoalsController>(
                  id: GoalsController.savingId,
                  builder: (controller) => FilledButton(
                    key: const ValueKey('goals_save'),
                    onPressed: controller.isSaving ? null : controller.save,
                    child: Text('action_save'.tr),
                  ),
                ),
                if (controller.history.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xl),
                  SectionCard(
                    title: 'goals_history'.tr,
                    child: Column(
                      children: [
                        for (final goal in controller.history)
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            dense: true,
                            title: Text('goals_from'.trParams({'date': AppFormatters.dayKey(goal.effectiveFromDayKey)})),
                            subtitle: Text(NutritionFormat.calories(goal.calories)),
                          ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
