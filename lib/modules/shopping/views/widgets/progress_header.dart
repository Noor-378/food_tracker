import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/utils/app_formatters.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../shopping_list_controller.dart';

class ProgressHeader extends StatelessWidget {
  const ProgressHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ShoppingListController>(
      id: ShoppingListController.headerId,
      builder: (controller) {
        if (controller.isLoading || controller.items.isEmpty) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'shopping_progress'.trParams({
                  'done': AppFormatters.number(controller.purchasedCount),
                  'total': AppFormatters.number(controller.items.length),
                }),
                key: const ValueKey('shopping_progress'),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.xs),
              LinearProgressIndicator(
                value: controller.progress,
                minHeight: 6,
                borderRadius: BorderRadius.circular(3),
              ),
            ],
          ),
        );
      },
    );
  }
}
