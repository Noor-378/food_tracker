import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/utils/nutrition_format.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../data/models/nutrients.dart';
import '../../../../data/models/nutrition_summary.dart';

class TotalText extends StatelessWidget {
  const TotalText({super.key, required this.total, required this.nutrient, this.large = false});

  final NutrientTotal total;
  final NutrientKey nutrient;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final style = large ? theme.textTheme.headlineSmall : theme.textTheme.bodyMedium;
    if (!total.hasData) {
      return Text('value_missing'.tr, style: style?.copyWith(color: colors.incomplete));
    }
    final text = NutritionFormat.value(nutrient, total.sum);
    if (total.isComplete) return Text(text, style: style);
    return Tooltip(
      message: 'totals_incomplete'.trParams({
        'known': '${total.knownCount}',
        'total': '${total.entryCount}',
      }),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(child: Text(text, style: style, maxLines: 1, overflow: TextOverflow.ellipsis)),
          const SizedBox(width: 2),
          Icon(Icons.info_outline, size: large ? 18 : 14, color: colors.warning),
        ],
      ),
    );
  }
}
