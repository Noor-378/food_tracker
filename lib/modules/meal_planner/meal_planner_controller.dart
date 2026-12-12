import 'dart:async';

import 'package:get/get.dart';

import '../../app/core/constants/app_enums.dart';
import '../../app/core/services/app_logger.dart';
import '../../app/core/utils/date_range.dart';
import '../../app/core/utils/day_key.dart';
import '../../app/core/widgets/app_feedback.dart';
import '../../app/core/widgets/confirm_dialog.dart';
import '../../app/routes/app_routes.dart';
import '../../data/local/data_change_notifier.dart';
import '../../data/models/goal_progress.dart';
import '../../data/models/meal_plan.dart';
import '../../data/models/nutrition_goal.dart';
import '../../data/models/nutrition_summary.dart';
import '../../data/repositories/goal_repository.dart';
import '../../data/repositories/meal_plan_repository.dart';
import 'plan_item_args.dart';

class PlanMealGroup {
  const PlanMealGroup({required this.mealType, required this.items, required this.summary});

  final MealType mealType;
  final List<MealPlanItem> items;
  final NutritionSummary summary;
}

class MealPlannerController extends GetxController {
  MealPlannerController({
    required this._plans,
    required this._goals,
    required this._notifier,
    this.initialDayKey,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  static const String weekId = 'week';
  static const String dayId = 'day';
  static const String totalsId = 'totals';

  final MealPlanRepository _plans;
  final GoalRepository _goals;
  final DataChangeNotifier _notifier;
  final int? initialDayKey;
  final DateTime Function() _clock;

  late int selectedDayKey;
  late DayRange week;
  Map<int, PlanDayOverview> weekOverview = const {};
  List<MealPlanItem> items = const [];
  List<PlanMealGroup> groups = const [];
  NutritionSummary plannedSummary = NutritionSummary.empty;
  NutritionGoal? goal;
  DailyGoalProgress progress = DailyGoalProgress.calculate(NutritionSummary.empty, null);
  bool isLoading = true;
  String? errorKey;
  final Set<int> busyItems = {};
  StreamSubscription<DataChange>? _subscription;
  int _dayGeneration = 0;
  int _weekGeneration = 0;

  int get todayKey => DayKey.today(now: _clock());

  void openShopping() => Get.toNamed(AppRoutes.shopping, arguments: week);

  bool get isFutureDay => selectedDayKey > todayKey;

  List<int> get weekDays => [for (var i = 0; i < 7; i++) DayKey.addDays(week.startDayKey, i)];

  int get plannedCount => items.where((item) => item.isPlanned).length;

  @override
  void onInit() {
    super.onInit();
    final start = initialDayKey;
    selectedDayKey = start != null && DayKey.isValid(start) ? start : todayKey;
    week = _weekContaining(selectedDayKey);
    _subscription = _notifier.changes.listen(_onDataChanged);
    loadAll();
  }

  DayRange _weekContaining(int dayKey) => DayRange.thisWeek(now: DayKey.toDate(dayKey));

  void _onDataChanged(DataChange change) {
    switch (change) {
      case DataChange.mealPlans || DataChange.entries:
        unawaited(loadAll(showLoading: false));
      case DataChange.goals:
        unawaited(loadDay(showLoading: false));
      default:
        break;
    }
  }

  Future<void> loadAll({bool showLoading = true}) async {
    await (loadWeek(), loadDay(showLoading: showLoading)).wait;
  }

  Future<void> loadWeek() async {
    final generation = ++_weekGeneration;
    final range = week;
    try {
      final overview = await _plans.overviewForRange(range.startDayKey, range.endDayKey);
      if (generation != _weekGeneration) return;
      weekOverview = overview;
    } catch (error, stackTrace) {
      AppLogger.error(source: 'MealPlannerController', function: 'loadWeek', error: error, stackTrace: stackTrace);
    } finally {
      if (generation == _weekGeneration) update([weekId]);
    }
  }

  Future<void> loadDay({bool showLoading = true}) async {
    final generation = ++_dayGeneration;
    final day = selectedDayKey;
    if (showLoading) {
      isLoading = true;
      errorKey = null;
      update([dayId]);
    }
    try {
      final (loadedItems, loadedGoal) = await (_plans.itemsForDay(day), _goals.goalFor(day)).wait;
      if (generation != _dayGeneration) return;
      items = loadedItems;
      goal = loadedGoal;
      plannedSummary = NutritionSummary.fromNutrients(loadedItems.map((item) => item.totals));
      progress = DailyGoalProgress.calculate(plannedSummary, loadedGoal);
      groups = _group(loadedItems);
      errorKey = null;
    } catch (error, stackTrace) {
      AppLogger.error(source: 'MealPlannerController', function: 'loadDay', error: error, stackTrace: stackTrace);
      if (generation == _dayGeneration) errorKey = 'error_database';
    } finally {
      if (generation == _dayGeneration) {
        isLoading = false;
        update([dayId, totalsId]);
      }
    }
  }

  List<PlanMealGroup> _group(List<MealPlanItem> dayItems) {
    final byMeal = <MealType, List<MealPlanItem>>{};
    for (final item in dayItems) {
      byMeal.putIfAbsent(item.mealType, () => []).add(item);
    }
    return [
      for (final mealType in MealType.values)
        PlanMealGroup(
          mealType: mealType,
          items: byMeal[mealType] ?? const [],
          summary: NutritionSummary.fromNutrients((byMeal[mealType] ?? const []).map((item) => item.totals)),
        ),
    ];
  }

  void selectDay(int dayKey) {
    if (dayKey == selectedDayKey || !DayKey.isValid(dayKey)) return;
    selectedDayKey = dayKey;
    final newWeek = _weekContaining(dayKey);
    final weekChanged = newWeek.startDayKey != week.startDayKey;
    week = newWeek;
    update([weekId]);
    if (weekChanged) unawaited(loadWeek());
    unawaited(loadDay());
  }

  void changeWeek(int delta) => selectDay(DayKey.addDays(selectedDayKey, delta * 7));

  void goToToday() => selectDay(todayKey);

  void openAddItem(MealType mealType) => Get.toNamed(
        AppRoutes.planItem,
        arguments: PlanItemArgs.create(dayKey: selectedDayKey, mealType: mealType),
      );

  void openEditItem(MealPlanItem item) {
    if (!item.isPlanned || item.id == null) return;
    Get.toNamed(AppRoutes.planItem, arguments: PlanItemArgs.edit(item.id!));
  }

  Future<bool> logItem(MealPlanItem item) async {
    final id = item.id;
    if (id == null || !item.isPlanned) return false;
    final consumedAt = PlanConsumption.consumedAtFor(dayKey: item.dayKey, mealType: item.mealType, now: _clock());
    if (consumedAt == null) {
      AppFeedback.error('planner_future_log'.tr);
      return false;
    }
    if (!busyItems.add(id)) return false;
    update([dayId]);
    try {
      await _plans.markConsumed(id, consumedAt: consumedAt);
      AppFeedback.success('planner_logged'.tr);
      return true;
    } on PlanItemNotPlannedException {
      AppFeedback.error('planner_already_logged'.tr);
      await loadDay(showLoading: false);
      return false;
    } catch (error, stackTrace) {
      AppLogger.error(source: 'MealPlannerController', function: 'logItem', error: error, stackTrace: stackTrace);
      AppFeedback.error('error_database'.tr);
      return false;
    } finally {
      busyItems.remove(id);
      update([dayId]);
    }
  }

  Future<bool> revertItem(MealPlanItem item, {bool confirm = true}) async {
    final id = item.id;
    if (id == null || item.isPlanned) return false;
    if (confirm &&
        !await ConfirmDialog.show(
          title: 'planner_revert_title'.tr,
          message: item.consumedEntryId == null ? 'planner_revert_missing'.tr : 'planner_revert_message'.tr,
          confirmLabel: 'planner_revert'.tr,
        )) {
      return false;
    }
    try {
      await _plans.revertToPlanned(id);
      return true;
    } catch (error, stackTrace) {
      AppLogger.error(source: 'MealPlannerController', function: 'revertItem', error: error, stackTrace: stackTrace);
      AppFeedback.error('error_database'.tr);
      return false;
    }
  }

  Future<MealPlanItem?> deleteItem(MealPlanItem item) async {
    final id = item.id;
    if (id == null) return null;
    try {
      final deleted = await _plans.deleteItem(id);
      if (deleted != null) {
        AppFeedback.withAction(
          message: 'feedback_deleted'.tr,
          actionLabel: 'action_undo'.tr,
          onAction: () => undoDelete(deleted),
        );
      }
      return deleted;
    } catch (error, stackTrace) {
      AppLogger.error(source: 'MealPlannerController', function: 'deleteItem', error: error, stackTrace: stackTrace);
      AppFeedback.error('error_database'.tr);
      return null;
    }
  }

  Future<void> undoDelete(MealPlanItem item) async {
    try {
      await _plans.restoreItem(item);
    } catch (error, stackTrace) {
      AppLogger.error(source: 'MealPlannerController', function: 'undoDelete', error: error, stackTrace: stackTrace);
      AppFeedback.error('error_database'.tr);
    }
  }

  Future<int> copyDayTo(int targetDayKey) async {
    if (targetDayKey == selectedDayKey || items.isEmpty) return 0;
    try {
      final copied = await _plans.copyDay(selectedDayKey, targetDayKey);
      AppFeedback.success('planner_copied'.trParams({'count': '$copied'}));
      return copied;
    } catch (error, stackTrace) {
      AppLogger.error(source: 'MealPlannerController', function: 'copyDayTo', error: error, stackTrace: stackTrace);
      AppFeedback.error('error_database'.tr);
      return 0;
    }
  }

  @override
  void onClose() {
    _subscription?.cancel();
    super.onClose();
  }
}
