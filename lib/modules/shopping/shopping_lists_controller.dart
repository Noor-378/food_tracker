import 'dart:async';

import 'package:get/get.dart';

import '../../app/core/helpers/validators.dart';
import '../../app/core/services/app_logger.dart';
import '../../app/core/utils/app_formatters.dart';
import '../../app/core/utils/date_range.dart';
import '../../app/core/utils/day_key.dart';
import '../../app/core/widgets/app_feedback.dart';
import '../../app/routes/app_routes.dart';
import '../../data/local/data_change_notifier.dart';
import '../../data/models/shopping.dart';
import '../../data/repositories/shopping_repository.dart';

enum ShoppingRangePreset { thisWeek, nextWeek, next7Days, custom }

class ShoppingGenerateRequest {
  const ShoppingGenerateRequest({required this.name, required this.range});

  final String name;
  final DayRange range;
}

class ShoppingListsController extends GetxController {
  ShoppingListsController({
    required this._shopping,
    required this._notifier,
    DayRange? initialRange,
    DateTime Function()? clock,
    bool Function()? useArabicLabels,
  })  : _clock = clock ?? DateTime.now,
        _useArabicLabels = useArabicLabels ?? _localeIsArabic,
        _pendingRange = initialRange;

  static const String listsId = 'lists';

  final ShoppingRepository _shopping;
  final DataChangeNotifier _notifier;
  final DateTime Function() _clock;
  final bool Function() _useArabicLabels;
  DayRange? _pendingRange;

  bool isLoading = true;
  String? errorKey;
  List<ShoppingList> lists = const [];
  bool isGenerating = false;
  StreamSubscription<DataChange>? _subscription;
  int _generation = 0;

  static bool _localeIsArabic() => Get.locale?.languageCode == 'ar';

  @override
  void onInit() {
    super.onInit();
    _subscription = _notifier.changes.listen((change) {
      if (change == DataChange.shopping) unawaited(load(showLoading: false));
    });
    unawaited(load());
  }

  DayRange? takePendingRange() {
    final range = _pendingRange;
    _pendingRange = null;
    return range;
  }

  Future<void> load({bool showLoading = true}) async {
    final generation = ++_generation;
    if (showLoading) {
      isLoading = true;
      update([listsId]);
    }
    try {
      final loaded = await _shopping.lists();
      if (generation != _generation) return;
      lists = loaded;
      errorKey = null;
    } catch (error, stackTrace) {
      AppLogger.error(source: 'ShoppingListsController', function: 'load', error: error, stackTrace: stackTrace);
      if (generation == _generation) errorKey = 'error_database';
    } finally {
      if (generation == _generation) {
        isLoading = false;
        update([listsId]);
      }
    }
  }

  DayRange rangeFor(ShoppingRangePreset preset) {
    final now = _clock();
    final thisWeek = DayRange.thisWeek(now: now);
    return switch (preset) {
      ShoppingRangePreset.thisWeek || ShoppingRangePreset.custom => thisWeek,
      ShoppingRangePreset.nextWeek =>
        DayRange(DayKey.addDays(thisWeek.startDayKey, 7), DayKey.addDays(thisWeek.endDayKey, 7)),
      ShoppingRangePreset.next7Days => DayRange(DayKey.today(now: now), DayKey.addDays(DayKey.today(now: now), 6)),
    };
  }

  String defaultName([DayRange? range]) {
    final start = range?.startDayKey ?? DayKey.today(now: _clock());
    return 'shopping_default_name'.trParams({'date': AppFormatters.dayKey(start)});
  }

  String? validateName(String? value) => Validators.requiredText(value, maxLength: ShoppingList.maxNameLength);

  Future<int?> createList(String name) async {
    if (validateName(name) != null) return null;
    try {
      final id = await _shopping.createList(name);
      openList(id);
      return id;
    } catch (error, stackTrace) {
      AppLogger.error(source: 'ShoppingListsController', function: 'createList', error: error, stackTrace: stackTrace);
      AppFeedback.error('error_database'.tr);
      return null;
    }
  }

  Future<ShoppingGenerationResult?> generate(ShoppingGenerateRequest request) async {
    if (isGenerating || validateName(request.name) != null) return null;
    isGenerating = true;
    update([listsId]);
    try {
      final result = await _shopping.generateFromPlan(
        name: request.name,
        startDayKey: request.range.startDayKey,
        endDayKey: request.range.endDayKey,
        arabicLabels: _useArabicLabels(),
      );
      final listId = result.listId;
      if (listId == null) {
        AppFeedback.error(
          result.skippedTitles.isEmpty
              ? 'shopping_nothing_planned'.tr
              : 'shopping_no_ingredients'.trParams({'count': '${result.skippedTitles.length}'}),
        );
      } else {
        final added = 'shopping_generated'.trParams({'count': '${result.itemCount}'});
        AppFeedback.success(
          result.skippedTitles.isEmpty
              ? added
              : '$added ${'shopping_skipped'.trParams({'count': '${result.skippedTitles.length}'})}',
        );
        openList(listId);
      }
      return result;
    } catch (error, stackTrace) {
      AppLogger.error(source: 'ShoppingListsController', function: 'generate', error: error, stackTrace: stackTrace);
      AppFeedback.error('error_database'.tr);
      return null;
    } finally {
      isGenerating = false;
      update([listsId]);
    }
  }

  Future<bool> renameList(ShoppingList list, String name) async {
    final id = list.id;
    if (id == null || validateName(name) != null) return false;
    try {
      await _shopping.renameList(id, name);
      return true;
    } catch (error, stackTrace) {
      AppLogger.error(source: 'ShoppingListsController', function: 'renameList', error: error, stackTrace: stackTrace);
      AppFeedback.error('error_database'.tr);
      return false;
    }
  }

  Future<ShoppingListSnapshot?> deleteList(ShoppingList list) async {
    final id = list.id;
    if (id == null) return null;
    try {
      final snapshot = await _shopping.deleteList(id);
      if (snapshot != null) {
        AppFeedback.withAction(
          message: 'feedback_deleted'.tr,
          actionLabel: 'action_undo'.tr,
          onAction: () => undoDelete(snapshot),
        );
      }
      return snapshot;
    } catch (error, stackTrace) {
      AppLogger.error(source: 'ShoppingListsController', function: 'deleteList', error: error, stackTrace: stackTrace);
      AppFeedback.error('error_database'.tr);
      return null;
    }
  }

  Future<void> undoDelete(ShoppingListSnapshot snapshot) async {
    try {
      await _shopping.restoreList(snapshot);
    } catch (error, stackTrace) {
      AppLogger.error(source: 'ShoppingListsController', function: 'undoDelete', error: error, stackTrace: stackTrace);
      AppFeedback.error('error_database'.tr);
    }
  }

  void openList(int id) => Get.toNamed(AppRoutes.shoppingList, arguments: id);

  @override
  void onClose() {
    _subscription?.cancel();
    super.onClose();
  }
}
