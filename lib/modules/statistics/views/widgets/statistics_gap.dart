import 'package:flutter/material.dart';

import '../../../../app/theme/app_spacing.dart';

class StatisticsGap extends StatelessWidget {
  const StatisticsGap({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Padding(padding: const EdgeInsets.only(bottom: AppSpacing.lg), child: child);
}
