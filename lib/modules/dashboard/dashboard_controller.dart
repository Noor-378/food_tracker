import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../app/core/constants/app_enums.dart';
import '../../app/core/services/app_logger.dart';
import '../../app/core/utils/day_key.dart';
import '../../app/core/widgets/app_feedback.dart';
import '../../app/routes/app_routes.dart';
import '../../data/local/data_change_notifier.dart';
import '../../data/models/body_tracking.dart';
import '../../data/models/food_entry.dart';
import '../../data/models/goal_progress.dart';
import '../../data/models/health.dart';
import '../../data/models/meal_plan.dart';
import '../../data/models/nutrition_goal.dart';
import '../../data/models/nutrition_summary.dart';
import '../../data/repositories/app_settings_repository.dart';
import '../../data/repositories/food_entry_repository.dart';
import '../../data/repositories/goal_repository.dart';
import '../../data/repositories/health_repositories.dart';
import '../../data/repositories/meal_plan_repository.dart';
import '../../data/repositories/water_repository.dart';
import '../../data/repositories/weight_repository.dart';
import '../food/food_form_args.dart';
import '../food/food_picker_controller.dart';
import '../home/home_controller.dart';

class MealOverview {
  const MealOverview({required this.mealType, required this.entryCount, required this.summary});

  final MealType mealType;
  final int entryCount;
  final NutritionSummary summary;
}

class DashboardController extends GetxController with WidgetsBindingObserver {
  DashboardController({
    required this._entries,
    required this._goals,
    required this._water,
    required this._settings,
    required this._plans,
    required this._weight,
    required this._fasting,
    required this._notifier,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  static const String headerId = 'header';
  static const String nutritionId = 'nutrition';
  static const String waterId = 'water';
  static const String mealsId = 'meals';
  static const String entriesId = 'entries';
  static const String planId = 'plan';
  static const String weightId = 'weight';
  static const String fastingId = 'fasting';
  static const List<int> quickWaterAmounts = [250, 500];
  static const int recentEntriesLimit = 5;
  static const int diaryTabIndex = 1;

  final FoodEntryRepository _entries;
  final GoalRepository _goals;
  final WaterRepository _water;
  final AppSettingsRepository _settings;
  final MealPlanRepository _plans;
  final WeightRepository _weight;
  final FastingRepository _fasting;
  final DataChangeNotifier _notifier;
  final DateTime Function() _clock;

  late int dayKey;
  bool isLoading = true;
  String? errorKey;
  List<FoodEntry> entries = const [];
  NutritionSummary summary = NutritionSummary.empty;
  NutritionGoal? goal;
  DailyGoalProgress progress = DailyGoalProgress.calculate(NutritionSummary.empty, null);
  WaterProgress water = const WaterProgress(totalMl: 0, goalMl: null);
  List<MealOverview> meals = const [];
  bool isAddingWater = false;
  List<MealPlanItem> plannedItems = const [];
  WeightSummary weightSummary = const WeightSummary();
  WeightUnit weightUnit = WeightUnit.kilogram;
  FastingSession? activeFast;
  final Set<int> loggingPlanItems = {};
  StreamSubscription<DataChange>? _subscription;
  int _nutritionGeneration = 0;
  int _waterGeneration = 0;
  int _planGeneration = 0;
  int _weightGeneration = 0;
  int _fastingGeneration = 0;

  List<FoodEntry> get recentEntries {
    final sorted = [...entries]..sort((a, b) => b.consumedAt.compareTo(a.consumedAt));
    return sorted.take(recentEntriesLimit).toList(growable: false);
  }

  int get todayKey => DayKey.today(now: _clock());

  @override
  void onInit() {
    super.onInit();
    dayKey = todayKey;
    WidgetsBinding.instance.addObserver(this);
    _subscription = _notifier.changes.listen(_onDataChanged);
    loadAll();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && !refreshIfDayChanged()) unawaited(loadFasting());
  }

  bool refreshIfDayChanged() {
    final today = todayKey;
    if (today == dayKey) return false;
    dayKey = today;
    update([headerId]);
    loadAll();
    return true;
  }

  void _onDataChanged(DataChange change) {
    if (refreshIfDayChanged()) return;
    switch (change) {
      case DataChange.entries || DataChange.goals:
        unawaited(loadNutrition());
      case DataChange.water:
        unawaited(loadWater());
      case DataChange.settings:
        unawaited(loadWater());
        unawaited(loadWeight());
      case DataChange.weight:
        unawaited(loadWeight());
      case DataChange.mealPlans:
        unawaited(loadPlan());
      case DataChange.fasting:
        unawaited(loadFasting());
      default:
        break;
    }
  }

  Future<void> loadAll() async {
    isLoading = true;
    errorKey = null;
    update([nutritionId, mealsId, entriesId]);
    await (loadNutrition(), loadWater(), loadPlan(), loadWeight(), loadFasting()).wait;
    isLoading = false;
    update([nutritionId, mealsId, entriesId]);
  }

  Future<void> loadNutrition() async {
    final generation = ++_nutritionGeneration;
    final day = dayKey;
    try {
      final (loadedEntries, loadedGoal) = await (_entries.entriesForDay(day), _goals.goalFor(day)).wait;
      if (generation != _nutritionGeneration) return;
      entries = loadedEntries;
      goal = loadedGoal;
      summary = NutritionSummary.fromNutrients(loadedEntries.map((entry) => entry.totals));
      progress = DailyGoalProgress.calculate(summary, loadedGoal);
      meals = _buildMeals(loadedEntries);
      errorKey = null;
    } catch (error, stackTrace) {
      AppLogger.error(source: 'DashboardController', function: 'loadNutrition', error: error, stackTrace: stackTrace);
      if (generation == _nutritionGeneration) errorKey = 'error_database';
    } finally {
      if (generation == _nutritionGeneration && !isLoading) update([nutritionId, mealsId, entriesId]);
    }
  }

  List<MealOverview> _buildMeals(List<FoodEntry> dayEntries) {
    final byMeal = <MealType, List<FoodEntry>>{};
    for (final entry in dayEntries) {
      final mealType = entry.mealType;
      if (mealType != null) byMeal.putIfAbsent(mealType, () => []).add(entry);
    }
    return [
      for (final mealType in MealType.values)
        MealOverview(
          mealType: mealType,
          entryCount: byMeal[mealType]?.length ?? 0,
          summary: NutritionSummary.fromNutrients((byMeal[mealType] ?? const []).map((entry) => entry.totals)),
        ),
    ];
  }

  Future<void> loadWater() async {
    final generation = ++_waterGeneration;
    final day = dayKey;
    try {
      final (total, goalMl) = await (_water.totalForDay(day), _settings.waterGoalMl()).wait;
      if (generation != _waterGeneration) return;
      water = WaterProgress(totalMl: total, goalMl: goalMl);
    } catch (error, stackTrace) {
      AppLogger.error(source: 'DashboardController', function: 'loadWater', error: error, stackTrace: stackTrace);
    } finally {
      if (generation == _waterGeneration) update([waterId]);
    }
  }

  Future<void> loadPlan() async {
    final generation = ++_planGeneration;
    final day = dayKey;
    try {
      final items = await _plans.itemsForDay(day);
      if (generation != _planGeneration) return;
      plannedItems = items.where((item) => item.isPlanned).toList(growable: false);
    } catch (error, stackTrace) {
      AppLogger.error(source: 'DashboardController', function: 'loadPlan', error: error, stackTrace: stackTrace);
    } finally {
      if (generation == _planGeneration) update([planId]);
    }
  }

  Future<bool> logPlanItem(int itemId) async {
    if (!loggingPlanItems.add(itemId)) return false;
    update([planId]);
    try {
      refreshIfDayChanged();
      await _plans.markConsumed(itemId, consumedAt: _clock());
      AppFeedback.success('planner_logged'.tr);
      return true;
    } on PlanItemNotPlannedException {
      await loadPlan();
      return false;
    } catch (error, stackTrace) {
      AppLogger.error(source: 'DashboardController', function: 'logPlanItem', error: error, stackTrace: stackTrace);
      AppFeedback.error('error_database'.tr);
      return false;
    } finally {
      loggingPlanItems.remove(itemId);
      update([planId]);
    }
  }

  void openPlanner() => Get.toNamed(AppRoutes.planner);

  void openWater() => Get.toNamed(AppRoutes.water);

  void openWeight() => Get.toNamed(AppRoutes.weight);

  void openFasting() => Get.toNamed(AppRoutes.fasting);

  Future<void> loadFasting() async {
    final generation = ++_fastingGeneration;
    try {
      final session = await _fasting.active();
      if (generation != _fastingGeneration) return;
      activeFast = session;
    } catch (error, stackTrace) {
      AppLogger.error(source: 'DashboardController', function: 'loadFasting', error: error, stackTrace: stackTrace);
    } finally {
      if (generation == _fastingGeneration) update([fastingId]);
    }
  }

  Future<void> loadWeight() async {
    final generation = ++_weightGeneration;
    try {
      final (summary, unit) = await (_weight.summary(), _settings.weightUnit()).wait;
      if (generation != _weightGeneration) return;
      weightSummary = summary;
      weightUnit = unit;
    } catch (error, stackTrace) {
      AppLogger.error(source: 'DashboardController', function: 'loadWeight', error: error, stackTrace: stackTrace);
    } finally {
      if (generation == _weightGeneration) update([weightId]);
    }
  }

  Future<bool> addWater(int amountMl) async {
    if (isAddingWater) return false;
    if (amountMl <= 0 || amountMl > WaterRepository.maxSingleAmountMl) {
      AppFeedback.error('validation_water_amount'.tr);
      return false;
    }
    isAddingWater = true;
    update([waterId]);
    try {
      refreshIfDayChanged();
      final id = await _water.add(amountMl);
      AppFeedback.withAction(
        message: 'water_added'.trParams({'amount': '$amountMl'}),
        actionLabel: 'action_undo'.tr,
        onAction: () => undoWater(id),
      );
      return true;
    } catch (error, stackTrace) {
      AppLogger.error(source: 'DashboardController', function: 'addWater', error: error, stackTrace: stackTrace);
      AppFeedback.error('error_database'.tr);
      return false;
    } finally {
      isAddingWater = false;
      update([waterId]);
    }
  }

  Future<void> undoWater(int id) async {
    try {
      await _water.delete(id);
    } catch (error, stackTrace) {
      AppLogger.error(source: 'DashboardController', function: 'undoWater', error: error, stackTrace: stackTrace);
      AppFeedback.error('error_database'.tr);
    }
  }

  void openAddFood({MealType? mealType}) => Get.toNamed(
        AppRoutes.foodForm,
        arguments: FoodFormArgs.newEntry(dayKey: dayKey, mealType: mealType),
      );

  void openPicker({MealType? mealType}) => Get.toNamed(
        AppRoutes.foodPicker,
        arguments: FoodPickerArgs(dayKey: dayKey, mealType: mealType),
      );

  void openEntry(int id) => Get.toNamed(AppRoutes.foodDetail, arguments: id);

  void openGoals() => Get.toNamed(AppRoutes.goals);

  void openDiary() {
    if (Get.isRegistered<HomeController>()) Get.find<HomeController>().selectTab(diaryTabIndex);
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    _subscription?.cancel();
    super.onClose();
  }
}
