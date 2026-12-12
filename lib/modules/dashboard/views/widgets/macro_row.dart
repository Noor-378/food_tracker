import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/utils/nutrition_format.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../data/models/goal_progress.dart';
import '../../../../data/models/nutrients.dart';

class MacroRow extends StatelessWidget {
  const MacroRow({super.key, required this.progress});

  final NutrientProgress progress;

  Color _color(AppColors colors) => switch (progress.nutrient) {
    NutrientKey.protein => colors.protein,
    NutrientKey.carbs => colors.carbs,
    NutrientKey.fat => colors.fat,
    _ => colors.fiber,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final key = progress.nutrient;
    final consumed = progress.consumed == null
        ? 'value_missing'.tr
        : NutritionFormat.value(key, progress.consumed);
    final amount = progress.target == null
        ? consumed
        : '$consumed / ${NutritionFormat.value(key, progress.target)}';
    return Padding(
      key: ValueKey('macro_${key.name}'),
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(key.labelKey.tr, style: theme.textTheme.bodyMedium),
              ),
              if (progress.isIncomplete) ...[
                Tooltip(
                  message: 'dashboard_incomplete_hint'.tr,
                  child: Icon(
                    Icons.info_outline,
                    size: 16,
                    color: colors.incomplete,
                    key: ValueKey('incomplete_${key.name}'),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
              ],
              Text(
                amount,
                textAlign: TextAlign.end,
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          LinearProgressIndicator(
            value: progress.target == null ? 0 : progress.progressFraction,
            minHeight: 6,
            borderRadius: BorderRadius.circular(3),
            backgroundColor: theme.colorScheme.surfaceContainerHighest,
            color: progress.isOver ? colors.warning : _color(colors),
          ),
        ],
      ),
    );
  }
}
