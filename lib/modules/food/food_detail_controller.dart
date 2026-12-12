import 'dart:async';

import 'package:get/get.dart';

import '../../app/core/services/app_logger.dart';
import '../../app/core/widgets/app_feedback.dart';
import '../../app/core/widgets/confirm_dialog.dart';
import '../../app/routes/app_routes.dart';
import '../../data/local/data_change_notifier.dart';
import '../../data/models/food_category.dart';
import '../../data/models/food_entry.dart';
import '../../data/models/food_template.dart';
import '../../data/repositories/category_repository.dart';
import '../../data/repositories/food_entry_repository.dart';
import '../../data/repositories/food_template_repository.dart';
import 'food_form_args.dart';

class FoodDetailController extends GetxController {
  FoodDetailController({
    required this.entryId,
    required this._entries,
    required this._templates,
    required this._categories,
    required this._notifier,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  static const String bodyId = 'body';
  static const String favoriteId = 'favorite';

  final int entryId;
  final FoodEntryRepository _entries;
  final FoodTemplateRepository _templates;
  final CategoryRepository _categories;
  final DataChangeNotifier _notifier;
  final DateTime Function() _clock;

  bool isLoading = true;
  String? errorKey;
  FoodEntry? entry;
  FoodCategory? category;
  FoodTemplate? template;
  StreamSubscription<DataChange>? _subscription;

  bool get isFavorite => template?.isFavorite ?? false;

  @override
  void onInit() {
    super.onInit();
    _subscription = _notifier.changes.listen((_) => load(showLoading: false));
    load();
  }

  Future<void> load({bool showLoading = true}) async {
    if (showLoading) {
      isLoading = true;
      errorKey = null;
      update([bodyId]);
    }
    try {
      final loaded = await _entries.getById(entryId);
      if (loaded == null) {
        entry = null;
        errorKey = 'error_entry_missing';
      } else {
        entry = loaded;
        errorKey = null;
        final categoryId = loaded.categoryId;
        final templateId = loaded.templateId;
        final categoryList = await _categories.getAll();
        category = categoryId == null ? null : categoryList.firstWhereOrNull((item) => item.id == categoryId);
        template = templateId == null ? null : await _templates.getById(templateId);
      }
    } catch (error, stackTrace) {
      AppLogger.error(source: 'FoodDetailController', function: 'load', error: error, stackTrace: stackTrace);
      errorKey = 'error_database';
    } finally {
      isLoading = false;
      update([bodyId, favoriteId]);
    }
  }

  Future<void> toggleFavorite() async {
    final current = entry;
    if (current == null) return;
    try {
      await _templates.toggleEntryFavorite(current);
    } catch (error, stackTrace) {
      AppLogger.error(
        source: 'FoodDetailController',
        function: 'toggleFavorite',
        error: error,
        stackTrace: stackTrace,
      );
      AppFeedback.error('error_database'.tr);
    }
  }

  Future<void> duplicate() => _copy(sameTime: true);

  Future<void> logAgainNow() => _copy(sameTime: false);

  Future<void> _copy({required bool sameTime}) async {
    try {
      await _entries.duplicate(entryId, consumedAt: sameTime ? null : _clock());
      AppFeedback.success((sameTime ? 'feedback_duplicated' : 'feedback_logged_again').tr);
    } catch (error, stackTrace) {
      AppLogger.error(source: 'FoodDetailController', function: '_copy', error: error, stackTrace: stackTrace);
      AppFeedback.error('error_database'.tr);
    }
  }

  void openEdit() => Get.toNamed(AppRoutes.foodForm, arguments: FoodFormArgs.editEntry(entryId));

  Future<bool> delete({bool confirm = true}) async {
    if (confirm && !await ConfirmDialog.confirmDelete()) return false;
    try {
      final deleted = await _entries.delete(entryId);
      if (deleted == null) return false;
      Get.back<bool>(result: true);
      AppFeedback.withAction(
        message: 'feedback_deleted'.tr,
        actionLabel: 'action_undo'.tr,
        onAction: () => _entries.restore(deleted),
      );
      return true;
    } catch (error, stackTrace) {
      AppLogger.error(source: 'FoodDetailController', function: 'delete', error: error, stackTrace: stackTrace);
      AppFeedback.error('error_database'.tr);
      return false;
    }
  }

  @override
  void onClose() {
    _subscription?.cancel();
    super.onClose();
  }
}
