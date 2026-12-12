import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../app/core/constants/app_enums.dart';
import '../../app/core/helpers/validators.dart';
import '../../app/core/services/app_logger.dart';
import '../../app/core/services/nutrition_calculator.dart';
import '../../app/core/widgets/app_feedback.dart';
import '../../app/routes/app_routes.dart';
import '../../data/models/food_template.dart';
import '../../data/models/meal_plan.dart';
import '../../data/repositories/food_template_repository.dart';
import '../../data/repositories/meal_plan_repository.dart';
import 'plan_item_args.dart';

class PlanItemController extends GetxController {
  PlanItemController({
    required this.args,
    required this._plans,
    required this._templates,
    this.debounce = const Duration(milliseconds: 300),
  });

  static const String bodyId = 'body';
  static const String listId = 'list';
  static const String previewId = 'preview';
  static const String savingId = 'saving';
  static const int searchLimit = 50;

  final PlanItemArgs args;
  final MealPlanRepository _plans;
  final FoodTemplateRepository _templates;
  final Duration debounce;

  final TextEditingController searchController = TextEditingController();
  final TextEditingController quantityController = TextEditingController();

  bool isLoading = true;
  bool isSaving = false;
  bool isLoadingTemplates = false;
  bool showErrors = false;
  String? errorKey;
  List<FoodTemplate> templates = const [];
  MealPlanItem? draft;
  late MealType mealType;
  NutritionUnit? unit;
  Timer? _debounceTimer;
  int _searchGeneration = 0;

  bool get hasDraft => draft != null;

  List<NutritionUnit> get availableUnits {
    final current = draft;
    if (current == null || current.reference.unit == null) return const [];
    return NutritionCalculator.compatibleUnits(current.reference);
  }

  @override
  void onInit() {
    super.onInit();
    mealType = args.mealType ?? MealType.breakfast;
    quantityController.addListener(_onQuantityChanged);
    load();
  }

  Future<void> load() async {
    isLoading = true;
    errorKey = null;
    update([bodyId]);
    try {
      final itemId = args.itemId;
      if (itemId != null) {
        final item = await _plans.getItem(itemId);
        if (item == null || !item.isPlanned) {
          errorKey = item == null ? 'planner_item_missing' : 'planner_already_logged';
        } else {
          _applyDraft(item);
        }
      } else {
        await searchTemplates('');
      }
    } catch (error, stackTrace) {
      AppLogger.error(source: 'PlanItemController', function: 'load', error: error, stackTrace: stackTrace);
      errorKey = 'error_database';
    } finally {
      isLoading = false;
      update([bodyId]);
    }
  }

  void _applyDraft(MealPlanItem item) {
    draft = item;
    mealType = item.mealType;
    final referenceUnit = item.reference.unit;
    unit = referenceUnit == null ? null : (item.plannedUnit ?? referenceUnit);
    final quantity = item.plannedQuantity;
    quantityController.text = quantity == null ? '' : _format(quantity);
  }

  String _format(double value) => value == value.roundToDouble() ? '${value.toInt()}' : '$value';

  void onQueryChanged(String value) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(debounce, () => searchTemplates(value));
  }

  Future<void> searchTemplates(String query) async {
    final generation = ++_searchGeneration;
    isLoadingTemplates = true;
    update([listId]);
    try {
      final found = await _templates.getTemplates(query: query, limit: searchLimit);
      if (generation != _searchGeneration) return;
      templates = found;
    } catch (error, stackTrace) {
      AppLogger.error(source: 'PlanItemController', function: 'searchTemplates', error: error, stackTrace: stackTrace);
      if (generation == _searchGeneration) templates = const [];
    } finally {
      if (generation == _searchGeneration) {
        isLoadingTemplates = false;
        update([listId]);
      }
    }
  }

  Future<void> selectTemplate(FoodTemplate template) async {
    final id = template.id;
    final full = id == null ? template : (await _templates.getById(id)) ?? template;
    _applyDraft(MealPlanItem.fromTemplate(full, dayKey: args.dayKey!, mealType: mealType));
    showErrors = false;
    update([bodyId]);
  }

  void clearSelection() {
    if (args.isEdit) return;
    draft = null;
    quantityController.clear();
    update([bodyId]);
  }

  void setMealType(MealType value) {
    if (value == mealType) return;
    mealType = value;
    update([bodyId]);
  }

  void setUnit(NutritionUnit? value) {
    if (value == unit) return;
    unit = value;
    update([bodyId, previewId]);
  }

  void _onQuantityChanged() => update([previewId]);

  Future<void> openTemplates() async {
    await Get.toNamed(AppRoutes.templates);
    await searchTemplates(searchController.text);
  }

  String? validateQuantity(String? value) => Validators.optionalPositive(value);

  MealPlanItem? buildItem() {
    final current = draft;
    if (current == null || validateQuantity(quantityController.text) != null) return null;
    final quantity = Validators.parseNumber(quantityController.text);
    return current.withPortion(quantity: quantity, unit: quantity == null ? null : unit, mealType: mealType);
  }

  MealPlanItem? get preview {
    final current = draft;
    if (current == null) return null;
    final quantity = validateQuantity(quantityController.text) == null
        ? Validators.parseNumber(quantityController.text)
        : null;
    return current.withPortion(quantity: quantity, unit: quantity == null ? null : unit, mealType: mealType);
  }

  Future<bool> save() async {
    if (isSaving) return false;
    final item = buildItem();
    if (item == null) {
      showErrors = true;
      update([bodyId]);
      return false;
    }
    isSaving = true;
    update([savingId]);
    try {
      if (args.isEdit) {
        await _plans.updatePlannedItem(item);
      } else {
        await _plans.addItem(item);
      }
      return true;
    } on PlanItemNotPlannedException {
      AppFeedback.error('planner_already_logged'.tr);
      return false;
    } catch (error, stackTrace) {
      AppLogger.error(source: 'PlanItemController', function: 'save', error: error, stackTrace: stackTrace);
      AppFeedback.error('error_database'.tr);
      return false;
    } finally {
      isSaving = false;
      update([savingId]);
    }
  }

  Future<void> saveAndClose() async {
    if (await save()) {
      Get.back<void>();
      AppFeedback.success('feedback_saved'.tr);
    }
  }

  @override
  void onClose() {
    _debounceTimer?.cancel();
    searchController.dispose();
    quantityController.dispose();
    super.onClose();
  }
}
