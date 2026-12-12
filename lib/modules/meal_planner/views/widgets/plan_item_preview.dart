import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/utils/nutrition_format.dart';
import '../../../../app/core/widgets/section_card.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../data/models/nutrients.dart';
import '../../plan_item_controller.dart';

class PlanItemPreview extends StatelessWidget {
  const PlanItemPreview({super.key});

  static const List<NutrientKey> _shown = [
    NutrientKey.calories,
    NutrientKey.protein,
    NutrientKey.carbs,
    NutrientKey.fat,
  ];

  @override
  Widget build(BuildContext context) {
    return GetBuilder<PlanItemController>(
      id: PlanItemController.previewId,
      builder: (controller) {
        final item = controller.preview;
        if (item == null) return const SizedBox.shrink();
        final theme = Theme.of(context);
        return SectionCard(
          key: const ValueKey('plan_item_preview'),
          title: 'planner_preview'.tr,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final key in _shown)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    children: [
                      Expanded(child: Text(key.labelKey.tr)),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          NutritionFormat.value(key, item.totals[key]),
                          key: ValueKey('plan_preview_${key.name}'),
                          textAlign: TextAlign.end,
                          style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
              if (item.plannedQuantity == null && item.reference.unit != null) ...[
                const SizedBox(height: AppSpacing.sm),
                Text('planner_whole_reference'.tr, style: theme.textTheme.bodySmall),
              ],
            ],
          ),
        );
      },
    );
  }
}
