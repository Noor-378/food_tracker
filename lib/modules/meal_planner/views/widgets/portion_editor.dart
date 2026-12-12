import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/constants/app_enums.dart';
import '../../../../app/core/utils/nutrition_format.dart';
import '../../../../app/core/widgets/section_card.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../food/views/food_form_steps.dart';
import '../../plan_item_controller.dart';
import 'plan_item_preview.dart';

class PortionEditor extends StatelessWidget {
  const PortionEditor({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<PlanItemController>();
    final draft = controller.draft!;
    final units = controller.availableUnits;
    return Form(
      autovalidateMode: controller.showErrors ? AutovalidateMode.always : AutovalidateMode.onUserInteraction,
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          SectionCard(
            title: draft.title,
            trailing: controller.args.isEdit
                ? null
                : TextButton(
                    key: const ValueKey('plan_item_change'),
                    onPressed: controller.clearSelection,
                    child: Text('planner_change_food'.tr),
                  ),
            child: Text(NutritionFormat.referenceBasis(draft.reference)),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text('food_meal_type_label'.tr, style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: AppSpacing.sm),
          MealTypeChips(
            selected: controller.mealType,
            allowNone: false,
            onSelected: (value) {
              if (value != null) controller.setMealType(value);
            },
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: AppNumberField(
                  key: const ValueKey('plan_item_quantity'),
                  controller: controller.quantityController,
                  label: 'planner_quantity_label'.tr,
                  hint: 'planner_quantity_hint'.tr,
                  validator: (value) => controller.validateQuantity(value)?.tr,
                ),
              ),
              if (units.isNotEmpty) ...[
                const SizedBox(width: AppSpacing.md),
                SizedBox(
                  width: 130,
                  child: DropdownButtonFormField<NutritionUnit>(
                    key: const ValueKey('plan_item_unit'),
                    initialValue: units.contains(controller.unit) ? controller.unit : units.first,
                    decoration: InputDecoration(labelText: 'portion_unit_label'.tr),
                    items: [
                      for (final unit in units) DropdownMenuItem(value: unit, child: Text(unit.labelKey.tr)),
                    ],
                    onChanged: controller.setUnit,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          const PlanItemPreview(),
          const SizedBox(height: AppSpacing.xl),
          GetBuilder<PlanItemController>(
            id: PlanItemController.savingId,
            builder: (controller) => FilledButton(
              key: const ValueKey('plan_item_save'),
              onPressed: controller.isSaving ? null : controller.saveAndClose,
              child: Text('action_save'.tr),
            ),
          ),
        ],
      ),
    );
  }
}
