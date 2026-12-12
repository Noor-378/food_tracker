import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../app/core/helpers/validators.dart';
import '../../app/core/services/app_logger.dart';
import '../../app/core/widgets/app_feedback.dart';
import '../../app/core/widgets/confirm_dialog.dart';
import '../../data/local/data_change_notifier.dart';
import '../../data/models/food_category.dart';
import '../../data/repositories/category_repository.dart';

class CategoriesController extends GetxController {
  CategoriesController(this._repository, this._notifier);

  static const String listId = 'list';
  static const String editorId = 'editor';
  static const List<int> palette = [
    0xFFE57373,
    0xFFF06292,
    0xFFBA68C8,
    0xFF9575CD,
    0xFF64B5F6,
    0xFF4DB6AC,
    0xFF81C784,
    0xFFFFB74D,
    0xFFA1887F,
    0xFF90A4AE,
  ];

  final CategoryRepository _repository;
  final DataChangeNotifier _notifier;

  final TextEditingController nameEnController = TextEditingController();
  final TextEditingController nameArController = TextEditingController();
  List<FoodCategory> categories = const [];
  bool isLoading = true;
  String? errorKey;
  FoodCategory? editing;
  String? editorIconKey;
  int? editorColor;
  bool showEditorErrors = false;
  StreamSubscription<DataChange>? _subscription;

  @override
  void onInit() {
    super.onInit();
    _subscription = _notifier.where({DataChange.categories}).listen((_) => load(showLoading: false));
    load();
  }

  Future<void> load({bool showLoading = true}) async {
    if (showLoading) {
      isLoading = true;
      update([listId]);
    }
    try {
      categories = await _repository.getAll();
      errorKey = null;
    } catch (error, stackTrace) {
      AppLogger.error(source: 'CategoriesController', function: 'load', error: error, stackTrace: stackTrace);
      errorKey = 'error_database';
    } finally {
      isLoading = false;
      update([listId]);
    }
  }

  void startEditing([FoodCategory? category]) {
    editing = category;
    nameEnController.text = category?.nameEn ?? '';
    nameArController.text = category?.nameAr ?? '';
    editorIconKey = category?.iconKey ?? 'other';
    editorColor = category?.colorValue ?? palette.first;
    showEditorErrors = false;
    update([editorId]);
  }

  void setEditorIcon(String key) {
    editorIconKey = key;
    update([editorId]);
  }

  void setEditorColor(int color) {
    editorColor = color;
    update([editorId]);
  }

  String? validateName(String? value) => Validators.requiredText(value, maxLength: 100);

  Future<bool> saveEditor() async {
    if (validateName(nameEnController.text) != null || validateName(nameArController.text) != null) {
      showEditorErrors = true;
      update([editorId]);
      return false;
    }
    final draft = FoodCategory(
      id: editing?.id,
      nameEn: nameEnController.text,
      nameAr: nameArController.text,
      iconKey: editorIconKey,
      colorValue: editorColor,
      sortOrder: editing?.sortOrder ?? 0,
    );
    try {
      if (draft.id == null) {
        await _repository.add(draft);
      } else {
        await _repository.update(draft);
      }
      AppFeedback.success('feedback_saved'.tr);
      return true;
    } catch (error, stackTrace) {
      AppLogger.error(source: 'CategoriesController', function: 'saveEditor', error: error, stackTrace: stackTrace);
      AppFeedback.error('error_database'.tr);
      return false;
    }
  }

  Future<bool> delete(FoodCategory category, {bool confirm = true}) async {
    final id = category.id;
    if (id == null) return false;
    try {
      if (confirm) {
        final usage = await _repository.countUsage(id);
        final confirmed = await ConfirmDialog.confirmDelete(
          title: 'category_delete_title'.tr,
          message: usage == 0
              ? 'category_delete_unused'.tr
              : 'category_delete_used'.trParams({'count': '$usage'}),
        );
        if (!confirmed) return false;
      }
      await _repository.delete(id);
      AppFeedback.success('feedback_deleted'.tr);
      return true;
    } catch (error, stackTrace) {
      AppLogger.error(source: 'CategoriesController', function: 'delete', error: error, stackTrace: stackTrace);
      AppFeedback.error('error_database'.tr);
      return false;
    }
  }

  @override
  void onClose() {
    _subscription?.cancel();
    nameEnController.dispose();
    nameArController.dispose();
    super.onClose();
  }
}
