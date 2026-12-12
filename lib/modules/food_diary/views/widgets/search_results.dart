import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/widgets/state_views.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../food_diary_controller.dart';
import 'diary_entry_tile.dart';

class SearchResults extends StatelessWidget {
  const SearchResults({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<FoodDiaryController>(
      id: FoodDiaryController.listId,
      builder: (controller) => _buildResults(controller),
    );
  }

  Widget _buildResults(FoodDiaryController controller) {
    final results = controller.searchResults;
    if (results.isEmpty) {
      return EmptyStateView(icon: Icons.search_off, message: 'search_no_results'.tr);
    }
    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification.metrics.extentAfter < 300) controller.loadMoreSearchResults();
        return false;
      },
      child: ListView.builder(
        key: const ValueKey('diary_search_results'),
        padding: const EdgeInsets.only(bottom: 96),
        itemCount: results.length + (controller.hasMoreSearchResults ? 1 : 0),
        itemBuilder: (context, index) {
          if (index >= results.length) {
            return const Padding(
              padding: EdgeInsets.all(AppSpacing.lg),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          return DiaryEntryTile(entry: results[index]);
        },
      ),
    );
  }
}
