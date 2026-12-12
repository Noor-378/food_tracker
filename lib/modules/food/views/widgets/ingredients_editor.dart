import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/utils/app_formatters.dart';
import '../../../../app/core/widgets/section_card.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../food_form_controller.dart';
import '../food_form_steps.dart';

class IngredientsEditor extends StatelessWidget {
  const IngredientsEditor({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<FoodFormController>(
      id: FoodFormController.ingredientsId,
      builder: (controller) {
        return SectionCard(
          title: 'ingredients_title'.tr,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (controller.ingredients.isEmpty)
                Text('ingredients_empty'.tr, style: Theme.of(context).textTheme.bodySmall),
              for (var index = 0; index < controller.ingredients.length; index++)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  title: Text(controller.ingredients[index].name),
                  subtitle: controller.ingredients[index].quantity == null
                      ? null
                      : Text(
                          '${AppFormatters.number(controller.ingredients[index].quantity)} '
                          '${controller.ingredients[index].unit ?? ''}',
                        ),
                  trailing: IconButton(
                    tooltip: 'action_delete'.tr,
                    icon: const Icon(Icons.close),
                    onPressed: () => controller.removeIngredient(index),
                  ),
                ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                key: const ValueKey('ingredient_name_field'),
                controller: controller.ingredientNameController,
                decoration: InputDecoration(labelText: 'ingredient_name_label'.tr),
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: AppNumberField(
                      controller: controller.ingredientQuantityController,
                      label: 'ingredient_quantity_label'.tr,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: TextField(
                      controller: controller.ingredientUnitController,
                      decoration: InputDecoration(labelText: 'ingredient_unit_label'.tr),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton.icon(
                  key: const ValueKey('add_ingredient_button'),
                  onPressed: () {
                    final error = controller.addIngredient();
                    if (error != null) {
                      ScaffoldMessenger.of(context)
                          .showSnackBar(SnackBar(content: Text(error.tr)));
                    }
                  },
                  icon: const Icon(Icons.add),
                  label: Text('ingredient_add'.tr),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
