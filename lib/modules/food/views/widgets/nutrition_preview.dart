import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/utils/nutrition_format.dart';
import '../../../../app/core/widgets/section_card.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../data/models/nutrients.dart';
import '../../food_form_controller.dart';

class NutritionPreview extends StatelessWidget {
  const NutritionPreview({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<FoodFormController>(
      id: FoodFormController.previewId,
      builder: (controller) {
        final colors = AppColors.of(context);
        if (!controller.previewUnitValid) {
          return SectionCard(
            title: 'preview_title'.tr,
            child: Text('validation_unit_incompatible'.tr, style: TextStyle(color: colors.warning)),
          );
        }
        final totals = controller.previewTotals;
        return SectionCard(
          key: const ValueKey('nutrition_preview'),
          title: 'preview_title'.tr,
          child: totals.isEmpty
              ? Text('preview_no_data'.tr, style: TextStyle(color: colors.incomplete))
              : Column(
                  children: [
                    for (final key in [NutrientKey.calories, ...NutrientKey.macros])
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          children: [
                            Expanded(child: Text(key.labelKey.tr)),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                NutritionFormat.value(key, totals[key]),
                                textAlign: TextAlign.end,
                                style: TextStyle(color: totals[key] == null ? colors.incomplete : null),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
        );
      },
    );
  }
}
