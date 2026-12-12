import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/utils/nutrition_format.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../data/models/goal_progress.dart';
import 'stat_line.dart';

class RemainingLine extends StatelessWidget {
  const RemainingLine({super.key, required this.progress});

  final NutrientProgress progress;

  @override
  Widget build(BuildContext context) {
    final remaining = progress.remaining;
    if (remaining == null) {
      return StatLine(
        label: 'dashboard_remaining'.tr,
        value: 'value_missing'.tr,
      );
    }
    if (remaining < 0) {
      return StatLine(
        label: 'dashboard_over'.tr,
        value: NutritionFormat.value(progress.nutrient, -remaining),
        color: AppColors.of(context).warning,
      );
    }
    return StatLine(
      label: 'dashboard_remaining'.tr,
      value: NutritionFormat.value(progress.nutrient, remaining),
    );
  }
}
