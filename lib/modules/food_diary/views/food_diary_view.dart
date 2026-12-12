import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/core/constants/app_enums.dart';
import '../../../app/core/utils/app_formatters.dart';
import '../../../app/core/utils/day_key.dart';
import '../../../app/core/utils/nutrition_format.dart';
import '../../../app/core/widgets/food_entry_tile.dart';
import '../../../app/core/widgets/state_views.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../data/models/food_entry.dart';
import '../../../data/models/nutrients.dart';
import '../../../data/models/nutrition_summary.dart';
import '../food_diary_controller.dart';

class FoodDiaryView extends StatelessWidget {
  const FoodDiaryView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<FoodDiaryController>();
    return Scaffold(
      appBar: AppBar(title: Text('nav_diary'.tr)),
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey('diary_add_food'),
        heroTag: 'diary_add_food',
        onPressed: () => _showAddOptions(context, controller),
        icon: const Icon(Icons.add),
        label: Text('diary_add_food'.tr),
      ),
      body: Column(
        children: [
          const _DateBar(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: TextField(
              key: const ValueKey('diary_search_field'),
              controller: controller.searchController,
              onChanged: controller.onQueryChanged,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: 'diary_search_hint'.tr,
                suffixIcon: IconButton(
                  tooltip: 'action_clear'.tr,
                  icon: const Icon(Icons.close),
                  onPressed: controller.clearSearch,
                ),
              ),
            ),
          ),
          const _FilterBar(),
          const Expanded(child: _DiaryBody()),
        ],
      ),
    );
  }

  static Future<void> _showAddOptions(BuildContext context, FoodDiaryController controller) {
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              key: const ValueKey('add_option_new'),
              leading: const Icon(Icons.edit_note),
              title: Text('diary_add_new'.tr),
              onTap: () {
                Navigator.of(sheetContext).pop();
                controller.openAddFood();
              },
            ),
            ListTile(
              key: const ValueKey('add_option_saved'),
              leading: const Icon(Icons.bookmarks_outlined),
              title: Text('diary_add_saved'.tr),
              subtitle: Text('diary_add_saved_hint'.tr),
              onTap: () {
                Navigator.of(sheetContext).pop();
                controller.openPicker();
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _DateBar extends StatelessWidget {
  const _DateBar();

  @override
  Widget build(BuildContext context) {
    return GetBuilder<FoodDiaryController>(
      id: FoodDiaryController.dateId,
      builder: (controller) {
        final date = DayKey.toDate(controller.selectedDayKey);
        final isRtl = Directionality.of(context) == TextDirection.rtl;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          child: Row(
            children: [
              IconButton(
                key: const ValueKey('diary_previous_day'),
                tooltip: 'diary_previous_day'.tr,
                onPressed: () => controller.changeDay(-1),
                icon: Icon(isRtl ? Icons.chevron_right : Icons.chevron_left),
              ),
              Expanded(
                child: TextButton(
                  key: const ValueKey('diary_date_label'),
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: date,
                      firstDate: DateTime(2000),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (picked != null) controller.selectDate(picked);
                  },
                  child: Text(
                    controller.isToday ? 'diary_today'.tr : AppFormatters.date(date),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ),
              if (!controller.isToday)
                TextButton(
                  key: const ValueKey('diary_go_today'),
                  onPressed: controller.goToToday,
                  child: Text('diary_today'.tr),
                ),
              IconButton(
                key: const ValueKey('diary_next_day'),
                tooltip: 'diary_next_day'.tr,
                onPressed: () => controller.changeDay(1),
                icon: Icon(isRtl ? Icons.chevron_left : Icons.chevron_right),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar();

  @override
  Widget build(BuildContext context) {
    return GetBuilder<FoodDiaryController>(
      id: FoodDiaryController.filtersId,
      builder: (controller) {
        if (controller.isSearchMode) return const SizedBox(height: AppSpacing.sm);
        final languageCode = Get.locale?.languageCode ?? 'en';
        return SizedBox(
          height: 56,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
            children: [
              for (final mealType in MealType.values)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
                  child: FilterChip(
                    key: ValueKey('filter_meal_${mealType.name}'),
                    label: Text(mealType.labelKey.tr),
                    selected: controller.mealFilter == mealType,
                    onSelected: (_) => controller.setMealFilter(mealType),
                  ),
                ),
              for (final category in controller.categories)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
                  child: FilterChip(
                    key: ValueKey('filter_category_${category.id}'),
                    label: Text(category.localizedName(languageCode)),
                    selected: controller.categoryFilter == category.id,
                    onSelected: (_) => controller.setCategoryFilter(category.id),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _DiaryBody extends StatelessWidget {
  const _DiaryBody();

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
        if (controller.isSearchMode) return const _SearchResults();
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
            if (index == 0) return const _DayTotals();
            return switch (rows[index - 1]) {
              DiaryHeaderRow(:final group) => _MealHeader(group: group),
              DiaryEntryRow(:final entry) => _DiaryEntryTile(entry: entry),
            };
          },
        );
      },
    );
  }
}

class _DiaryEntryTile extends StatelessWidget {
  const _DiaryEntryTile({required this.entry});

  final FoodEntry entry;

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<FoodDiaryController>();
    final id = entry.id!;
    return FoodEntryTile(
      key: ValueKey('entry_$id'),
      entry: entry,
      category: controller.categoryFor(entry),
      showDate: controller.isSearchMode,
      onTap: () => controller.openEntry(id),
      onAction: (action) {
        switch (action) {
          case FoodEntryAction.edit:
            controller.editEntry(id);
          case FoodEntryAction.duplicate:
            controller.duplicateEntry(id);
          case FoodEntryAction.delete:
            controller.deleteEntry(id);
        }
      },
    );
  }
}

class _SearchResults extends StatelessWidget {
  const _SearchResults();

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
          return _DiaryEntryTile(entry: results[index]);
        },
      ),
    );
  }
}

class _MealHeader extends StatelessWidget {
  const _MealHeader({required this.group});

  final DiaryMealGroup group;

  @override
  Widget build(BuildContext context) {
    final calories = group.summary[NutrientKey.calories];
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.xs),
      child: Row(
        children: [
          Expanded(
            child: Text(
              NutritionFormat.mealTypeLabel(group.mealType),
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          const SizedBox(width: 8),
          Flexible(child: _TotalText(total: calories, nutrient: NutrientKey.calories)),
        ],
      ),
    );
  }
}

class _DayTotals extends StatelessWidget {
  const _DayTotals();

  @override
  Widget build(BuildContext context) {
    return GetBuilder<FoodDiaryController>(
      id: FoodDiaryController.totalsId,
      builder: (controller) {
        final summary = controller.daySummary;
        final calories = summary[NutrientKey.calories];
        final theme = Theme.of(context);
        return Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, 0),
          child: Card(
            key: const ValueKey('diary_day_totals'),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('diary_day_total'.tr, style: theme.textTheme.labelLarge),
                  const SizedBox(height: AppSpacing.xs),
                  _TotalText(total: calories, nutrient: NutrientKey.calories, large: true),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      for (final key in NutrientKey.macros)
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(key.labelKey.tr, style: theme.textTheme.labelSmall),
                              _TotalText(total: summary[key], nutrient: key),
                            ],
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _TotalText extends StatelessWidget {
  const _TotalText({required this.total, required this.nutrient, this.large = false});

  final NutrientTotal total;
  final NutrientKey nutrient;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final style = large ? theme.textTheme.headlineSmall : theme.textTheme.bodyMedium;
    if (!total.hasData) {
      return Text('value_missing'.tr, style: style?.copyWith(color: colors.incomplete));
    }
    final text = NutritionFormat.value(nutrient, total.sum);
    if (total.isComplete) return Text(text, style: style);
    return Tooltip(
      message: 'totals_incomplete'.trParams({
        'known': '${total.knownCount}',
        'total': '${total.entryCount}',
      }),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(child: Text(text, style: style, maxLines: 1, overflow: TextOverflow.ellipsis)),
          const SizedBox(width: 2),
          Icon(Icons.info_outline, size: large ? 18 : 14, color: colors.warning),
        ],
      ),
    );
  }
}
