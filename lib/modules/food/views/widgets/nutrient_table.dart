import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/utils/nutrition_format.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../data/models/nutrients.dart';

class NutrientTable extends StatelessWidget {
  const NutrientTable({super.key, required this.nutrients});

  final Nutrients nutrients;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Column(
      children: [
        for (final key in NutrientKey.values)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              children: [
                Expanded(child: Text(key.labelKey.tr)),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    NutritionFormat.value(key, nutrients[key]),
                    textAlign: TextAlign.end,
                    style: TextStyle(color: nutrients[key] == null ? colors.incomplete : null),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
