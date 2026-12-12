import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/core/constants/app_enums.dart';
import '../../../app/theme/app_spacing.dart';
import '../dashboard_controller.dart';
import 'widgets/date_header.dart';
import 'widgets/fasting_card.dart';
import 'widgets/meals_card.dart';
import 'widgets/nutrition_section.dart';
import 'widgets/recent_entries_card.dart';
import 'widgets/steps_card.dart';
import 'widgets/today_plan_card.dart';
import 'widgets/water_card.dart';
import 'widgets/weight_card.dart';

class DashboardView extends StatelessWidget {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<DashboardController>();
    return Scaffold(
      appBar: AppBar(
        title: Text('nav_dashboard'.tr),
        actions: [
          IconButton(
            key: const ValueKey('dashboard_goals'),
            tooltip: 'goals_title'.tr,
            icon: const Icon(Icons.flag_outlined),
            onPressed: controller.openGoals,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey('dashboard_add_food'),
        heroTag: 'dashboard_add_food',
        onPressed: () => showAddFoodOptions(context, controller),
        icon: const Icon(Icons.add),
        label: Text('diary_add_food'.tr),
      ),
      body: RefreshIndicator(
        onRefresh: controller.loadAll,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            96,
          ),
          children: const [
            DateHeader(),
            SizedBox(height: AppSpacing.md),
            NutritionSection(),
            SizedBox(height: AppSpacing.lg),
            WaterCard(),
            SizedBox(height: AppSpacing.lg),
            StepsCard(),
            TodayPlanCard(),
            SizedBox(height: AppSpacing.lg),
            WeightCard(),
            SizedBox(height: AppSpacing.lg),
            FastingCard(),
            MealsCard(),
            SizedBox(height: AppSpacing.lg),
            RecentEntriesCard(),
          ],
        ),
      ),
    );
  }

  static Future<void> showAddFoodOptions(
    BuildContext context,
    DashboardController controller, {
    MealType? mealType,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              key: const ValueKey('dashboard_add_new'),
              leading: const Icon(Icons.edit_note),
              title: Text('diary_add_new'.tr),
              onTap: () {
                Navigator.of(sheetContext).pop();
                controller.openAddFood(mealType: mealType);
              },
            ),
            ListTile(
              key: const ValueKey('dashboard_add_saved'),
              leading: const Icon(Icons.bookmarks_outlined),
              title: Text('diary_add_saved'.tr),
              subtitle: Text('diary_add_saved_hint'.tr),
              onTap: () {
                Navigator.of(sheetContext).pop();
                controller.openPicker(mealType: mealType);
              },
            ),
          ],
        ),
      ),
    );
  }
}
