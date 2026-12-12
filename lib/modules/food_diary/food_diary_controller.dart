import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../app/core/constants/app_enums.dart';
import '../../app/core/services/app_logger.dart';
import '../../app/core/utils/day_key.dart';
import '../../app/core/widgets/app_feedback.dart';
import '../../app/core/widgets/confirm_dialog.dart';
import '../../app/routes/app_routes.dart';
import '../../data/local/data_change_notifier.dart';
import '../../data/models/food_category.dart';
import '../../data/models/food_entry.dart';
import '../../data/models/nutrition_summary.dart';
import '../../data/repositories/category_repository.dart';
import '../../data/repositories/food_entry_repository.dart';
import '../food/food_form_args.dart';
import '../food/food_picker_controller.dart';

class DiaryMealGroup {
  const DiaryMealGroup({required this.mealType, required this.entries, required this.summary});

  final MealType? mealType;
  final List<FoodEntry> entries;
  final NutritionSummary summary;
}

sealed class DiaryRow {
  const DiaryRow();
}

class DiaryHeaderRow extends DiaryRow {
  const DiaryHeaderRow(this.group);

  final DiaryMealGroup group;
}

class DiaryEntryRow extends DiaryRow {
  const DiaryEntryRow(this.entry);

  final FoodEntry entry;
}

class FoodDiaryController extends GetxController {
  FoodDiaryController({
    required this._entries,
    required this._categories,
    required this._notifier,
    DateTime Function()? clock,
    this.debounce = const Duration(milliseconds: 300),
    this.searchPageSize = 30,
  }) : _clock = clock ?? DateTime.now;

  static const String dateId = 'date';
  static const String filtersId = 'filters';
  static const String listId = 'list';
  static const String totalsId = 'totals';
  static const List<MealType?> mealOrder = [
    MealType.breakfast,
    MealType.lunch,
    MealType.dinner,
    MealType.snack,
    null,
  ];

  final FoodEntryRepository _entries;
  final CategoryRepository _categories;
  final DataChangeNotifier _notifier;
  final DateTime Function() _clock;
  final Duration debounce;
  final int searchPageSize;

  final TextEditingController searchController = TextEditingController();
  late int selectedDayKey;
  List<FoodEntry> dayEntries = const [];
  List<DiaryMealGroup> groups = const [];
  List<DiaryRow> rows = const [];
  NutritionSummary daySummary = NutritionSummary.empty;
  List<FoodCategory> categories = const [];
  Map<int, FoodCategory> _categoriesById = const {};
  MealType? mealFilter;
  int? categoryFilter;
  String query = '';
  List<FoodEntry> searchResults = const [];
  bool hasMoreSearchResults = false;
  bool isLoadingMore = false;
  bool isLoading = true;
  String? errorKey;
  StreamSubscription<DataChange>? _subscription;
  Timer? _debounceTimer;
  int _loadGeneration = 0;

  bool get isSearchMode => query.trim().isNotEmpty;
  bool get isToday => selectedDayKey == DayKey.today(now: _clock());
  bool get hasFilters => mealFilter != null || categoryFilter != null;
  int get visibleEntryCount => groups.fold(0, (count, group) => count + group.entries.length);

  FoodCategory? categoryFor(FoodEntry entry) {
    final id = entry.categoryId;
    return id == null ? null : _categoriesById[id];
  }

  @override
  void onInit() {
    super.onInit();
    selectedDayKey = DayKey.today(now: _clock());
    _subscription = _notifier.changes.listen(_onDataChanged);
    loadAll();
  }

  void _onDataChanged(DataChange change) {
    switch (change) {
      case DataChange.categories:
        loadAll(showLoading: false);
      case DataChange.entries:
        if (isSearchMode) unawaited(_runSearch(reset: true));
        unawaited(loadDay(showLoading: false));
      default:
        break;
    }
  }

  Future<void> loadAll({bool showLoading = true}) async {
    try {
      final loaded = await _categories.getAll();
      categories = loaded;
      _categoriesById = {for (final category in loaded) category.id!: category};
      if (categoryFilter != null && !_categoriesById.containsKey(categoryFilter)) categoryFilter = null;
      update([filtersId]);
    } catch (error, stackTrace) {
      AppLogger.error(source: 'FoodDiaryController', function: 'loadAll', error: error, stackTrace: stackTrace);
    }
    await loadDay(showLoading: showLoading);
  }

  Future<void> loadDay({bool showLoading = true}) async {
    final generation = ++_loadGeneration;
    final dayKey = selectedDayKey;
    if (showLoading) {
      isLoading = true;
      errorKey = null;
      update([listId]);
    }
    try {
      final loaded = await _entries.entriesForDay(dayKey);
      if (generation != _loadGeneration) return;
      dayEntries = loaded;
      daySummary = NutritionSummary.fromNutrients(loaded.map((entry) => entry.totals));
      errorKey = null;
      _applyFilters();
    } catch (error, stackTrace) {
      AppLogger.error(source: 'FoodDiaryController', function: 'loadDay', error: error, stackTrace: stackTrace);
      if (generation == _loadGeneration) errorKey = 'error_database';
    } finally {
      if (generation == _loadGeneration) {
        isLoading = false;
        update([listId, totalsId]);
      }
    }
  }

  void _applyFilters() {
    final filtered = dayEntries.where((entry) =>
        (mealFilter == null || entry.mealType == mealFilter) &&
        (categoryFilter == null || entry.categoryId == categoryFilter));
    final byMeal = <MealType?, List<FoodEntry>>{};
    for (final entry in filtered) {
      byMeal.putIfAbsent(entry.mealType, () => []).add(entry);
    }
    groups = [
      for (final mealType in mealOrder)
        if (byMeal[mealType] case final entries?)
          DiaryMealGroup(
            mealType: mealType,
            entries: entries,
            summary: NutritionSummary.fromNutrients(entries.map((entry) => entry.totals)),
          ),
    ];
    rows = [
      for (final group in groups) ...[
        DiaryHeaderRow(group),
        for (final entry in group.entries) DiaryEntryRow(entry),
      ],
    ];
  }

  void changeDay(int delta) => selectDay(DayKey.addDays(selectedDayKey, delta));

  void goToToday() => selectDay(DayKey.today(now: _clock()));

  void selectDate(DateTime date) => selectDay(DayKey.fromDate(date));

  void selectDay(int dayKey) {
    if (dayKey == selectedDayKey) return;
    selectedDayKey = dayKey;
    update([dateId]);
    loadDay();
  }

  void setMealFilter(MealType? value) {
    mealFilter = mealFilter == value ? null : value;
    _applyFilters();
    update([filtersId, listId]);
  }

  void setCategoryFilter(int? value) {
    categoryFilter = categoryFilter == value ? null : value;
    _applyFilters();
    update([filtersId, listId]);
  }

  void clearFilters() {
    mealFilter = null;
    categoryFilter = null;
    _applyFilters();
    update([filtersId, listId]);
  }

  void onQueryChanged(String value) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(debounce, () => applyQuery(value));
  }

  Future<void> applyQuery(String value) async {
    query = value;
    if (!isSearchMode) {
      searchResults = const [];
      hasMoreSearchResults = false;
      update([listId, filtersId]);
      return;
    }
    await _runSearch(reset: true);
  }

  void clearSearch() {
    searchController.clear();
    applyQuery('');
  }

  Future<void> _runSearch({required bool reset}) async {
    final generation = ++_loadGeneration;
    if (reset) {
      isLoading = true;
      update([listId, filtersId]);
    } else {
      isLoadingMore = true;
      update([listId]);
    }
    try {
      final page = await _entries.search(
        query,
        limit: searchPageSize + 1,
        offset: reset ? 0 : searchResults.length,
      );
      if (generation != _loadGeneration) return;
      final pageItems = page.take(searchPageSize).toList();
      searchResults = reset ? pageItems : [...searchResults, ...pageItems];
      hasMoreSearchResults = page.length > searchPageSize;
      errorKey = null;
    } catch (error, stackTrace) {
      AppLogger.error(source: 'FoodDiaryController', function: '_runSearch', error: error, stackTrace: stackTrace);
      if (generation == _loadGeneration) errorKey = 'error_database';
    } finally {
      if (generation == _loadGeneration) {
        isLoading = false;
        isLoadingMore = false;
        update([listId]);
      }
    }
  }

  Future<void> loadMoreSearchResults() async {
    if (!isSearchMode || !hasMoreSearchResults || isLoadingMore) return;
    await _runSearch(reset: false);
  }

  Future<DeletedFoodEntry?> deleteEntry(int id, {bool confirm = true}) async {
    if (confirm && !await ConfirmDialog.confirmDelete()) return null;
    try {
      final deleted = await _entries.delete(id);
      if (deleted != null) {
        AppFeedback.withAction(
          message: 'feedback_deleted'.tr,
          actionLabel: 'action_undo'.tr,
          onAction: () => undoDelete(deleted),
        );
      }
      return deleted;
    } catch (error, stackTrace) {
      AppLogger.error(source: 'FoodDiaryController', function: 'deleteEntry', error: error, stackTrace: stackTrace);
      AppFeedback.error('error_database'.tr);
      return null;
    }
  }

  Future<void> undoDelete(DeletedFoodEntry deleted) async {
    try {
      await _entries.restore(deleted);
    } catch (error, stackTrace) {
      AppLogger.error(source: 'FoodDiaryController', function: 'undoDelete', error: error, stackTrace: stackTrace);
      AppFeedback.error('error_database'.tr);
    }
  }

  Future<void> duplicateEntry(int id) async {
    try {
      await _entries.duplicate(id);
      AppFeedback.success('feedback_duplicated'.tr);
    } catch (error, stackTrace) {
      AppLogger.error(
        source: 'FoodDiaryController',
        function: 'duplicateEntry',
        error: error,
        stackTrace: stackTrace,
      );
      AppFeedback.error('error_database'.tr);
    }
  }

  void openEntry(int id) => Get.toNamed(AppRoutes.foodDetail, arguments: id);

  void editEntry(int id) => Get.toNamed(AppRoutes.foodForm, arguments: FoodFormArgs.editEntry(id));

  void openAddFood({MealType? mealType}) => Get.toNamed(
        AppRoutes.foodForm,
        arguments: FoodFormArgs.newEntry(dayKey: selectedDayKey, mealType: mealType),
      );

  void openPicker({MealType? mealType}) => Get.toNamed(
        AppRoutes.foodPicker,
        arguments: FoodPickerArgs(dayKey: selectedDayKey, mealType: mealType),
      );

  @override
  void onClose() {
    _subscription?.cancel();
    _debounceTimer?.cancel();
    searchController.dispose();
    super.onClose();
  }
}
