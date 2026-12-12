import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/widgets/state_views.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../weight_controller.dart';
import 'chart_card.dart';
import 'weight_summary_card.dart';
import 'weight_tile.dart';

class WeightBody extends StatelessWidget {
  const WeightBody({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<WeightController>(
      id: WeightController.listId,
      builder: (controller) {
        if (controller.isLoading) return const LoadingView();
        final error = controller.errorKey;
        if (error != null) return ErrorStateView(message: error.tr, onRetry: controller.load);
        final logs = controller.logs;
        return ListView.builder(
          key: const ValueKey('weight_list'),
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, 96),
          itemCount: logs.length + 3,
          itemBuilder: (context, index) {
            if (index == 0) return const WeightSummaryCard();
            if (index == 1) {
              return const Padding(padding: EdgeInsets.symmetric(vertical: AppSpacing.lg), child: ChartCard());
            }
            if (index == logs.length + 2) {
              if (logs.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Text('weight_empty'.tr, textAlign: TextAlign.center),
                );
              }
              if (!controller.hasMore) return const SizedBox.shrink();
              return Center(
                child: TextButton(
                  key: const ValueKey('weight_load_more'),
                  onPressed: controller.isLoadingMore ? null : controller.loadMore,
                  child: Text('action_load_more'.tr),
                ),
              );
            }
            return WeightTile(log: logs[index - 2], controller: controller);
          },
        );
      },
    );
  }
}
