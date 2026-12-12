import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/widgets/food_entry_tile.dart';
import '../../../../app/core/widgets/section_card.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../dashboard_controller.dart';

class RecentEntriesCard extends StatelessWidget {
  const RecentEntriesCard({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<DashboardController>(
      id: DashboardController.entriesId,
      builder: (controller) {
        if (controller.isLoading || controller.errorKey != null) {
          return const SizedBox.shrink();
        }
        final recent = controller.recentEntries;
        return SectionCard(
          key: const ValueKey('dashboard_entries'),
          title: 'dashboard_recent'.tr,
          trailing: controller.entries.isEmpty
              ? null
              : TextButton(
                  key: const ValueKey('dashboard_see_all'),
                  onPressed: controller.openDiary,
                  child: Text('dashboard_see_all'.tr),
                ),
          // padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          child: recent.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Text(
                    'dashboard_no_entries'.tr,
                    textAlign: TextAlign.center,
                  ),
                )
              : Column(
                  children: [
                    for (final entry in recent)
                      FoodEntryTile(
                        key: ValueKey('dashboard_entry_${entry.id}'),
                        entry: entry,
                        onTap: () => controller.openEntry(entry.id!),
                      ),
                  ],
                ),
        );
      },
    );
  }
}
