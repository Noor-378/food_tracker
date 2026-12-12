import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/widgets/state_views.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../journal_controller.dart';
import 'history_tile.dart';
import 'trends_card.dart';

class TrendsTab extends StatelessWidget {
  const TrendsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<JournalController>(
      id: JournalController.historyId,
      builder: (controller) {
        final history = controller.history;
        return ListView.builder(
          key: const ValueKey('journal_history_list'),
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.xl),
          itemCount: history.length + 3,
          itemBuilder: (context, index) {
            if (index == 0) return const TrendsCard();
            if (index == 1) {
              return Padding(
                padding: const EdgeInsets.only(top: AppSpacing.lg, bottom: AppSpacing.sm),
                child: Text('journal_history'.tr, style: Theme.of(context).textTheme.titleMedium),
              );
            }
            if (index == history.length + 2) {
              if (controller.historyLoading) return const LoadingView();
              if (history.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Text('journal_empty'.tr, key: const ValueKey('journal_empty'), textAlign: TextAlign.center),
                );
              }
              if (!controller.hasMore) return const SizedBox.shrink();
              return Center(
                child: TextButton(
                  key: const ValueKey('journal_load_more'),
                  onPressed: controller.isLoadingMore ? null : controller.loadMore,
                  child: Text('action_load_more'.tr),
                ),
              );
            }
            return HistoryTile(entry: history[index - 2], controller: controller);
          },
        );
      },
    );
  }
}
