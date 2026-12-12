import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../app/core/services/app_logger.dart';
import '../../app/core/utils/day_key.dart';
import '../../app/core/widgets/app_feedback.dart';
import '../../app/core/widgets/confirm_dialog.dart';
import '../../app/routes/app_routes.dart';
import '../../data/local/data_change_notifier.dart';
import '../../data/models/food_template.dart';
import '../../data/repositories/food_template_repository.dart';
import '../food/food_form_args.dart';

class TemplatesController extends GetxController {
  TemplatesController(
    this._repository,
    this._notifier, {
    this.debounce = const Duration(milliseconds: 300),
  });

  static const String listId = 'list';
  static const String filterId = 'filter';

  final FoodTemplateRepository _repository;
  final DataChangeNotifier _notifier;
  final Duration debounce;

  final TextEditingController searchController = TextEditingController();
  List<FoodTemplate> templates = const [];
  bool favoritesOnly = false;
  String query = '';
  bool isLoading = true;
  String? errorKey;
  StreamSubscription<DataChange>? _subscription;
  Timer? _debounceTimer;
  int _generation = 0;

  @override
  void onInit() {
    super.onInit();
    _subscription = _notifier.where({DataChange.templates}).listen((_) => load(showLoading: false));
    load();
  }

  Future<void> load({bool showLoading = true}) async {
    final generation = ++_generation;
    if (showLoading) {
      isLoading = true;
      update([listId]);
    }
    try {
      final loaded = await _repository.getTemplates(query: query, favoritesOnly: favoritesOnly);
      if (generation != _generation) return;
      templates = loaded;
      errorKey = null;
    } catch (error, stackTrace) {
      AppLogger.error(source: 'TemplatesController', function: 'load', error: error, stackTrace: stackTrace);
      if (generation == _generation) errorKey = 'error_database';
    } finally {
      if (generation == _generation) {
        isLoading = false;
        update([listId]);
      }
    }
  }

  void setFavoritesOnly(bool value) {
    if (favoritesOnly == value) return;
    favoritesOnly = value;
    update([filterId]);
    load();
  }

  void onQueryChanged(String value) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(debounce, () {
      query = value;
      load();
    });
  }

  Future<void> toggleFavorite(FoodTemplate template) async {
    try {
      await _repository.setFavorite(template.id!, !template.isFavorite);
    } catch (error, stackTrace) {
      AppLogger.error(source: 'TemplatesController', function: 'toggleFavorite', error: error, stackTrace: stackTrace);
      AppFeedback.error('error_database'.tr);
    }
  }

  Future<bool> delete(FoodTemplate template, {bool confirm = true}) async {
    if (confirm &&
        !await ConfirmDialog.confirmDelete(
          title: 'template_delete_title'.tr,
          message: 'template_delete_message'.tr,
        )) {
      return false;
    }
    try {
      await _repository.delete(template.id!);
      AppFeedback.success('feedback_deleted'.tr);
      return true;
    } catch (error, stackTrace) {
      AppLogger.error(source: 'TemplatesController', function: 'delete', error: error, stackTrace: stackTrace);
      AppFeedback.error('error_database'.tr);
      return false;
    }
  }

  void openCreate() => Get.toNamed(AppRoutes.foodForm, arguments: const FoodFormArgs.newTemplate());

  void openEdit(FoodTemplate template) =>
      Get.toNamed(AppRoutes.foodForm, arguments: FoodFormArgs.editTemplate(template.id!));

  void useTemplate(FoodTemplate template) => Get.toNamed(
        AppRoutes.foodForm,
        arguments: FoodFormArgs.entryFromTemplate(template.id!, dayKey: DayKey.today()),
      );

  @override
  void onClose() {
    _subscription?.cancel();
    _debounceTimer?.cancel();
    searchController.dispose();
    super.onClose();
  }
}
