import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/utils/health_format.dart';
import '../../../../data/models/health.dart';

class AverageLine extends StatelessWidget {
  const AverageLine({super.key, required this.metric, required this.average});

  final JournalMetric metric;
  final JournalMetricAverage average;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final value = metric.isRating ? HealthFormat.rating(average.average) : HealthFormat.sleep(average.average);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(child: Text(metric.labelKey.tr, style: theme.textTheme.bodyMedium)),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              value,
              key: ValueKey('journal_avg_${metric.name}'),
              textAlign: TextAlign.end,
              style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
