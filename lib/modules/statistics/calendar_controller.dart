import 'dart:async';

import 'package:get/get.dart';

import '../../app/core/services/app_logger.dart';
import '../../app/core/utils/day_key.dart';
import '../../app/routes/app_routes.dart';
import '../../data/local/data_change_notifier.dart';
import '../../data/models/nutrition_goal.dart';
import '../../data/models/statistics.dart';
import '../../data/repositories/goal_repository.dart';
import '../../data/repositories/statistics_repository.dart';
import '../../data/repositories/water_repository.dart';
import '../food_diary/food_diary_controller.dart';
import '../home/home_controller.dart';

class CalendarController extends GetxController {
  CalendarController({
    required this._statistics,
    required this._goals,
    required this._water,
    required this._notifier,
    DateTime Function()? clock,
    this.firstWeekday = DateTime.saturday,
  }) : _clock = clock ?? DateTime.now;

  static const String monthId = 'month';
  static const String selectionId = 'selection';
  static const String streakId = 'streak';
  static const int diaryTabIndex = 1;

  final StatisticsRepository _statistics;
  final GoalRepository _goals;
  final WaterRepository _water;
  final DataChangeNotifier _notifier;
  final DateTime Function() _clock;
  final int firstWeekday;

  late DateTime month;
  late int selectedDay;
  bool isLoading = true;
  String? errorKey;
  Map<int, DayNutrition> days = const {};
  Map<int, DayGoalStatus> statuses = const {};
  Map<int, int> water = const {};
  List<NutritionGoal> goals = const [];
  StreakSummary streak = StreakSummary.none;
  StreamSubscription<DataChange>? _subscription;
  int _generation = 0;

  int get todayKey => DayKey.today(now: _clock());

  int get monthStart => DayKey.fromDate(month);

  int get monthEnd => DayKey.fromDate(DateTime(month.year, month.month + 1, 0));

  bool get canGoNext {
    final now = _clock();
    return month.year < now.year || (month.year == now.year && month.month < now.month);
  }

  List<int> get weekdayOrder => [for (var index = 0; index < 7; index++) (firstWeekday - 1 + index) % 7 + 1];

  List<int?> get cells {
    final leading = (month.weekday - firstWeekday + 7) % 7;
    final dayCount = DateTime(month.year, month.month + 1, 0).day;
    final total = ((leading + dayCount + 6) ~/ 7) * 7;
    return [
      for (var index = 0; index < total; index++)
        index < leading || index >= leading + dayCount ? null : DayKey.fromDate(DateTime(month.year, month.month, index - leading + 1)),
    ];
  }

  DayNutrition? get selectedNutrition => days[selectedDay];

  DayGoalStatus get selectedStatus => statusFor(selectedDay);

  int? get selectedWater => water[selectedDay];

  NutritionGoal? get selectedGoal => GoalTimeline.goalFor(selectedDay, goals);

  DayGoalStatus statusFor(int dayKey) => statuses[dayKey] ?? DayGoalStatus.notTracked;

  @override
  void onInit() {
    super.onInit();
    final now = _clock();
    month = DateTime(now.year, now.month);
    selectedDay = todayKey;
    _subscription = _notifier.changes.listen((change) {
      if (change == DataChange.entries || change == DataChange.goals || change == DataChange.water) {
        unawaited(load(showLoading: false));
      }
    });
    unawaited(load());
  }

  Future<void> load({bool showLoading = true}) async {
    final generation = ++_generation;
    if (showLoading) {
      isLoading = true;
      update([monthId, selectionId]);
    }
    final start = monthStart;
    final end = monthEnd;
    try {
      final (loadedDays, loadedGoals, waterTotals, tracked) = await (
        _statistics.dailyNutrition(start, end),
        _goals.history(),
        _water.dailyTotals(start, end),
        _statistics.trackedDays(upTo: todayKey),
      ).wait;
      if (generation != _generation) return;
      days = {for (final day in loadedDays) day.dayKey: day};
      goals = loadedGoals;
      statuses = {
        for (final day in loadedDays) day.dayKey: GoalRule.status(day, GoalTimeline.goalFor(day.dayKey, loadedGoals)),
      };
      water = {for (final value in waterTotals) value.dayKey: value.value.round()};
      streak = StreakCalculator.compute(tracked, today: todayKey);
      errorKey = null;
    } catch (error, stackTrace) {
      AppLogger.error(source: 'CalendarController', function: 'load', error: error, stackTrace: stackTrace);
      if (generation == _generation) errorKey = 'error_database';
    } finally {
      if (generation == _generation) {
        isLoading = false;
        update([monthId, selectionId, streakId]);
      }
    }
  }

  void _showMonth(DateTime value) {
    month = DateTime(value.year, value.month);
    final today = todayKey;
    selectedDay = today >= monthStart && today <= monthEnd ? today : monthStart;
    update([monthId, selectionId]);
    unawaited(load(showLoading: false));
  }

  void previousMonth() => _showMonth(DateTime(month.year, month.month - 1));

  void nextMonth() {
    if (canGoNext) _showMonth(DateTime(month.year, month.month + 1));
  }

  void goToToday() {
    final now = _clock();
    if (month.year == now.year && month.month == now.month) {
      select(todayKey);
    } else {
      _showMonth(now);
    }
  }

  void select(int dayKey) {
    if (dayKey == selectedDay || dayKey < monthStart || dayKey > monthEnd) return;
    selectedDay = dayKey;
    update([monthId, selectionId]);
  }

  void openDiary() {
    final day = selectedDay;
    Get.until((route) => route.settings.name == AppRoutes.home);
    if (Get.isRegistered<HomeController>()) Get.find<HomeController>().selectTab(diaryTabIndex);
    if (Get.isRegistered<FoodDiaryController>()) Get.find<FoodDiaryController>().selectDay(day);
  }

  @override
  void onClose() {
    _subscription?.cancel();
    super.onClose();
  }
}
