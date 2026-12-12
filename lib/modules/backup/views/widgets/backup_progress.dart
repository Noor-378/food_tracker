import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/theme/app_spacing.dart';

class BackupProgress extends StatelessWidget {
  const BackupProgress({super.key, required this.visible});

  final bool visible;

  @override
  Widget build(BuildContext context) {
    if (!visible) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const LinearProgressIndicator(key: ValueKey('backup_progress')),
          const SizedBox(height: AppSpacing.xs),
          Text('backup_working'.tr, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}
