import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/constants/app_enums.dart';
import '../../../../app/core/utils/app_formatters.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../food_form_controller.dart';
import '../food_form_steps.dart';

class ReferenceBasisField extends StatelessWidget {
  const ReferenceBasisField({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<FoodFormController>(
      id: FoodFormController.portionId,
      builder: (controller) {
        final unit = controller.referenceUnit;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<NutritionUnit?>(
              key: const ValueKey('reference_unit_field'),
              initialValue: unit,
              isExpanded: true,
              decoration: InputDecoration(labelText: 'reference_basis_label'.tr),
              items: [
                DropdownMenuItem<NutritionUnit?>(child: Text('reference_whole_portion'.tr)),
                for (final option in NutritionUnit.values)
                  DropdownMenuItem<NutritionUnit?>(
                    value: option,
                    child: Text('reference_per_unit_${option.name}'.tr),
                  ),
              ],
              onChanged: controller.setReferenceUnit,
            ),
            if (unit != null) ...[
              const SizedBox(height: AppSpacing.md),
              AppNumberField(
                key: const ValueKey('reference_amount_field'),
                controller: controller.referenceAmountController,
                label: 'reference_amount_label'.tr,
                suffix: unit.labelKey.tr,
                hint: AppFormatters.number(unit == NutritionUnit.serving ? 1 : 100),
                validator: (value) => controller.validatePositive(value)?.tr,
              ),
            ],
          ],
        );
      },
    );
  }
}
