import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/utils/health_format.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../fasting_controller.dart';

class TimerDisplay extends StatelessWidget {
  const TimerDisplay({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<FastingController>(
      id: FastingController.timerId,
      builder: (controller) {
        final session = controller.active;
        if (session == null) return const SizedBox.shrink();
        final theme = Theme.of(context);
        final colors = AppColors.of(context);
        final now = controller.now;
        final reached = session.reachedTarget(now);
        return Column(
          children: [
            Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                HealthFormat.clock(session.elapsed(now)),
                key: const ValueKey('fasting_elapsed'),
                style: theme.textTheme.displaySmall?.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            LinearProgressIndicator(
              key: const ValueKey('fasting_progress'),
              value: session.progress(now),
              minHeight: 8,
              borderRadius: BorderRadius.circular(4),
              color: reached ? colors.success : theme.colorScheme.primary,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              reached
                  ? 'fasting_reached'.tr
                  : 'fasting_remaining'.trParams({'time': HealthFormat.duration(session.remaining(now))}),
              key: const ValueKey('fasting_remaining'),
              style: theme.textTheme.bodyMedium?.copyWith(color: reached ? colors.success : null),
            ),
          ],
        );
      },
    );
  }
}
