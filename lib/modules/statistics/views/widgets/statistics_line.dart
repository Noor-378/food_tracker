import 'package:flutter/material.dart';

import '../../../../app/theme/app_spacing.dart';

class StatisticsLine extends StatelessWidget {
  const StatisticsLine({super.key, required this.label, required this.value, this.valueKey, this.emphasize = true});

  final String label;
  final String value;
  final String? valueKey;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(child: Text(label, style: theme.textTheme.bodyMedium)),
          const SizedBox(width: AppSpacing.sm),
          Flexible(
            child: Text(
              value,
              key: valueKey == null ? null : ValueKey<String>(valueKey!),
              textAlign: TextAlign.end,
              style: emphasize ? theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600) : theme.textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}
