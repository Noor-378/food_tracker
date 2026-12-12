import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/widgets/state_views.dart';
import '../../food_diary_controller.dart';
import 'day_totals.dart';
import 'diary_entry_tile.dart';
import 'meal_header.dart';
import 'search_results.dart';

class DiaryBody extends StatelessWidget {
  const DiaryBody({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<FoodDiaryController>(
      id: FoodDiaryController.listId,
      builder: (controller) {
        if (controller.isLoading) return const LoadingView();
        final error = controller.errorKey;
        if (error != null) {
          return ErrorStateView(message: error.tr, onRetry: controller.loadDay);
        }
        if (controller.isSearchMode) return const SearchResults();
        if (controller.dayEntries.isEmpty) {
          return EmptyStateView(
            icon: Icons.restaurant_menu,
            title: 'diary_empty_title'.tr,
            message: 'diary_empty_message'.tr,
          );
        }
        final rows = controller.rows;
        return ListView.builder(
          key: const ValueKey('diary_list'),
          padding: const EdgeInsets.only(bottom: 96),
          itemCount: rows.length + 1,
          itemBuilder: (context, index) {
            if (index == 0) return const DayTotals();
            return switch (rows[index - 1]) {
              DiaryHeaderRow(:final group) => MealHeader(group: group),
              DiaryEntryRow(:final entry) => DiaryEntryTile(entry: entry),
            };
          },
        );
      },
    );
  }
}
