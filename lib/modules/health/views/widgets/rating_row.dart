import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/utils/app_formatters.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../data/models/health.dart';
import '../../journal_controller.dart';

class RatingRow extends StatelessWidget {
  const RatingRow({super.key, required this.metric, required this.controller});

  final JournalMetric metric;
  final JournalController controller;

  @override
  Widget build(BuildContext context) {
    final selected = controller.rating(metric);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(metric.labelKey.tr, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            children: [
              for (var score = JournalEntry.minRating; score <= JournalEntry.maxRating; score++)
                ChoiceChip(
                  key: ValueKey('journal_${metric.name}_$score'),
                  label: Text(AppFormatters.number(score)),
                  selected: selected == score,
                  showCheckmark: false,
                  onSelected: (_) => controller.setRating(metric, score),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
