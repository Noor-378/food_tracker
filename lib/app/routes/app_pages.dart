import 'package:get/get.dart';

import '../../modules/body/body_bindings.dart';
import '../../modules/body/views/measurements_views.dart';
import '../../modules/body/views/water_view.dart';
import '../../modules/body/views/weight_view.dart';
import '../../modules/categories/categories_binding.dart';
import '../../modules/categories/views/categories_view.dart';
import '../../modules/food/food_bindings.dart';
import '../../modules/food/views/food_detail_view.dart';
import '../../modules/food/views/food_form_view.dart';
import '../../modules/food/views/food_picker_view.dart';
import '../../modules/health/health_bindings.dart';
import '../../modules/health/views/fasting_view.dart';
import '../../modules/health/views/journal_view.dart';
import '../../modules/home/home_binding.dart';
import '../../modules/home/views/home_view.dart';
import '../../modules/meal_planner/meal_planner_bindings.dart';
import '../../modules/meal_planner/views/meal_planner_view.dart';
import '../../modules/meal_planner/views/plan_item_view.dart';
import '../../modules/nutrition/goals_binding.dart';
import '../../modules/nutrition/views/goals_view.dart';
import '../../modules/backup/backup_binding.dart';
import '../../modules/backup/views/backup_view.dart';
import '../../modules/reminders/reminders_bindings.dart';
import '../../modules/reminders/views/reminder_form_view.dart';
import '../../modules/reminders/views/reminders_view.dart';
import '../../modules/shopping/shopping_bindings.dart';
import '../../modules/shopping/views/shopping_list_view.dart';
import '../../modules/shopping/views/shopping_lists_view.dart';
import '../../modules/statistics/statistics_bindings.dart';
import '../../modules/statistics/views/calendar_view.dart';
import '../../modules/statistics/views/weekly_report_view.dart';
import '../../modules/statistics/views/achievements_view.dart';
import '../../modules/steps/steps_bindings.dart';
import '../../modules/steps/views/steps_view.dart';
import '../../modules/templates/templates_binding.dart';
import '../../modules/templates/views/templates_view.dart';
import 'app_routes.dart';

abstract final class AppPages {
  static const String initial = AppRoutes.home;

  static final List<GetPage<dynamic>> routes = [
    GetPage<dynamic>(name: AppRoutes.home, page: () => const HomeView(), binding: HomeBinding()),
    GetPage<dynamic>(name: AppRoutes.foodForm, page: () => const FoodFormView(), binding: FoodFormBinding()),
    GetPage<dynamic>(name: AppRoutes.foodDetail, page: () => const FoodDetailView(), binding: FoodDetailBinding()),
    GetPage<dynamic>(name: AppRoutes.foodPicker, page: () => const FoodPickerView(), binding: FoodPickerBinding()),
    GetPage<dynamic>(name: AppRoutes.categories, page: () => const CategoriesView(), binding: CategoriesBinding()),
    GetPage<dynamic>(name: AppRoutes.templates, page: () => const TemplatesView(), binding: TemplatesBinding()),
    GetPage<dynamic>(name: AppRoutes.goals, page: () => const GoalsView(), binding: GoalsBinding()),
    GetPage<dynamic>(name: AppRoutes.planner, page: () => const MealPlannerView(), binding: MealPlannerBinding()),
    GetPage<dynamic>(name: AppRoutes.planItem, page: () => const PlanItemView(), binding: PlanItemBinding()),
    GetPage<dynamic>(name: AppRoutes.water, page: () => const WaterView(), binding: WaterBinding()),
    GetPage<dynamic>(name: AppRoutes.steps, page: () => const StepsView(), binding: StepsBinding()),
    GetPage<dynamic>(name: AppRoutes.weight, page: () => const WeightView(), binding: WeightBinding()),
    GetPage<dynamic>(name: AppRoutes.measurements, page: () => const MeasurementsView(), binding: MeasurementsBinding()),
    GetPage<dynamic>(
      name: AppRoutes.measurementHistory,
      page: () => const MeasurementHistoryView(),
      binding: MeasurementHistoryBinding(),
    ),
    GetPage<dynamic>(
      name: AppRoutes.measurementCompare,
      page: () => const MeasurementCompareView(),
      binding: MeasurementCompareBinding(),
    ),
    GetPage<dynamic>(name: AppRoutes.journal, page: () => const JournalView(), binding: JournalBinding()),
    GetPage<dynamic>(name: AppRoutes.fasting, page: () => const FastingView(), binding: FastingBinding()),
    GetPage<dynamic>(name: AppRoutes.shopping, page: () => const ShoppingListsView(), binding: ShoppingListsBinding()),
    GetPage<dynamic>(name: AppRoutes.shoppingList, page: () => const ShoppingListView(), binding: ShoppingListBinding()),
    GetPage<dynamic>(name: AppRoutes.calendar, page: () => const CalendarView(), binding: CalendarBinding()),
    GetPage<dynamic>(name: AppRoutes.weeklyReport, page: () => const WeeklyReportView(), binding: WeeklyReportBinding()),
    GetPage<dynamic>(name: AppRoutes.achievements, page: () => const AchievementsView(), binding: AchievementsBinding()),
    GetPage<dynamic>(name: AppRoutes.reminders, page: () => const RemindersView(), binding: RemindersBinding()),
    GetPage<dynamic>(name: AppRoutes.reminderForm, page: () => const ReminderFormView(), binding: ReminderFormBinding()),
    GetPage<dynamic>(name: AppRoutes.backup, page: () => const BackupView(), binding: BackupBinding()),
  ];
}
