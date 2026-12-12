import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/widgets/section_card.dart';
import '../../../../data/models/goal_progress.dart';
import '../../../../data/models/nutrients.dart';
import 'macro_row.dart';

class MacrosCard extends StatelessWidget {
  const MacrosCard({super.key, required this.progress});

  final DailyGoalProgress progress;

  static const List<NutrientKey> _macros = [
    NutrientKey.protein,
    NutrientKey.carbs,
    NutrientKey.fat,
    NutrientKey.fiber,
  ];

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      key: const ValueKey('dashboard_macros'),
      title: 'dashboard_macros'.tr,
      child: Column(
        children: [
          for (final key in _macros) MacroRow(progress: progress[key]),
        ],
      ),
    );
  }
}
