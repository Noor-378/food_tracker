import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../shopping_list_controller.dart';

class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.row});

  final ShoppingRow row;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final label = row.purchasedSection ? 'shopping_purchased'.tr : (row.label ?? 'shopping_other'.tr);
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.xs),
      child: Text(label, style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.primary)),
    );
  }
}
