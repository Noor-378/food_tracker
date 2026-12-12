import 'package:flutter/material.dart';

import '../../../../app/theme/app_spacing.dart';

class StatisticsNote extends StatelessWidget {
  const StatisticsNote({super.key, required this.text, this.icon = Icons.info_outline, this.textKey, this.color});

  final String text;
  final IconData icon;
  final String? textKey;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: color ?? theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              text,
              key: textKey == null ? null : ValueKey<String>(textKey!),
              style: theme.textTheme.bodySmall?.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}
