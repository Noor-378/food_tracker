import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/utils/app_formatters.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../data/models/steps.dart';

class StepsProgressPanel extends StatelessWidget {
  const StepsProgressPanel({super.key, required this.progress, this.large = false, this.keyPrefix = 'steps'});

  final StepsProgress progress;
  final bool large;
  final String keyPrefix;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final unit = 'steps_unit'.tr;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Icon(Icons.directions_walk, color: colors.steps, size: large ? 32 : 24),
            const SizedBox(width: AppSpacing.sm),
            Flexible(
              child: Text(
                AppFormatters.number(progress.steps),
                key: ValueKey('${keyPrefix}_count'),
                style: (large ? theme.textTheme.displaySmall : theme.textTheme.headlineSmall)
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Flexible(
              child: Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                child: Text(
                  '/ ${AppFormatters.number(progress.goal)} $unit',
                  key: ValueKey('${keyPrefix}_goal'),
                  style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        LinearProgressIndicator(
          value: progress.fraction,
          minHeight: large ? 12 : 8,
          borderRadius: BorderRadius.circular(large ? 6 : 4),
          color: progress.isReached ? colors.success : colors.steps,
          backgroundColor: theme.colorScheme.surfaceContainerHighest,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          progress.isReached
              ? 'steps_goal_reached'.tr
              : 'steps_remaining'.trParams({
                  'count': AppFormatters.number(progress.remaining),
                  'percent': AppFormatters.number(progress.percent),
                }),
          key: ValueKey('${keyPrefix}_status'),
          style: theme.textTheme.bodySmall?.copyWith(color: progress.isReached ? colors.success : null),
        ),
      ],
    );
  }
}
