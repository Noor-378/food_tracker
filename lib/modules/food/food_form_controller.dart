import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/core/constants/app_enums.dart';
import '../../app/core/helpers/validators.dart';
import '../../app/core/services/app_logger.dart';
import '../../app/core/services/image_storage_service.dart';
import '../../app/core/services/nutrition_calculator.dart';
import '../../app/core/utils/day_key.dart';
import '../../app/core/widgets/app_feedback.dart';
import '../../data/models/food_category.dart';
import '../../data/models/food_entry.dart';
import '../../data/models/food_template.dart';
import '../../data/models/nutrients.dart';
import '../../data/models/nutrition_reference.dart';
import '../../data/repositories/category_repository.dart';
import '../../data/repositories/food_entry_repository.dart';
import '../../data/repositories/food_template_repository.dart';
import 'food_form_args.dart';

enum FoodFormStep { basic, nutrition, portion, details }

class FoodFormController extends GetxController {
  FoodFormController({
    required this.args,
    required this._entries,
    required this._templates,
    required this._categories,
    required this._images,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  static const String bodyId = 'body';
  static const String stepId = 'step';
  static const String previewId = 'preview';
  static const String imageId = 'image';
  static const String portionId = 'portion';
  static const String ingredientsId = 'ingredients';
  static const String savingId = 'saving';
  static const String errorUnitIncompatible = 'validation_unit_incompatible';

  final FoodFormArgs args;
  final FoodEntryRepository _entries;
  final FoodTemplateRepository _templates;
  final CategoryRepository _categories;
  final ImageStorageService _images;
  final DateTime Function() _clock;

  final TextEditingController titleController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController notesController = TextEditingController();
  final TextEditingController portionDescriptionController =
      TextEditingController();
  final TextEditingController referenceAmountController =
      TextEditingController();
  final TextEditingController servingSizeController = TextEditingController();
  final TextEditingController quantityController = TextEditingController();
  final Map<NutrientKey, TextEditingController> nutrientControllers = {
    for (final key in NutrientKey.values) key: TextEditingController(),
  };
  final Map<NutrientKey, FocusNode> nutrientFocusNodes = {
    for (final key in NutrientKey.values) key: FocusNode(),
  };
  final TextEditingController ingredientNameController =
      TextEditingController();
  final TextEditingController ingredientQuantityController =
      TextEditingController();
  final TextEditingController ingredientUnitController =
      TextEditingController();

  bool isLoading = true;
  bool isSaving = false;
  String? loadErrorKey;
  FoodFormStep step = FoodFormStep.basic;
  int stepDirection = 1;
  bool showErrors = false;

  List<FoodCategory> categories = const [];
  int? categoryId;
  MealType? mealType;
  late DateTime consumedAt;
  String? imagePath;
  NutritionUnit? referenceUnit;
  NutritionUnit? consumedUnit;
  bool isFavorite = false;
  List<TemplateIngredient> ingredients = [];
  Nutrients previewTotals = Nutrients.empty;
  bool previewUnitValid = true;

  FoodEntry? _existingEntry;
  FoodTemplate? _existingTemplate;
  int? _sourceTemplateId;

  bool get isEntry => args.isEntry;
  bool get isEdit => args.isEdit;
  bool get isLastStep => step == FoodFormStep.values.last;
  bool get isFirstStep => step == FoodFormStep.values.first;

  NutritionReference get currentReference => NutritionReference(
    amount: Validators.parseNumber(referenceAmountController.text),
    unit: referenceUnit,
    servingSize: Validators.parseNumber(servingSizeController.text),
  );

  Nutrients get currentPerReference => Nutrients.fromMap({
    for (final entry in nutrientControllers.entries)
      entry.key: Validators.parseNumber(entry.value.text),
  });

  double? get currentQuantity =>
      Validators.parseNumber(quantityController.text);

  NutritionUnit? get effectiveConsumedUnit =>
      currentQuantity == null ? null : (consumedUnit ?? referenceUnit);

  List<NutritionUnit> get availableConsumedUnits =>
      NutritionCalculator.compatibleUnits(currentReference);

  @override
  void onInit() {
    super.onInit();
    consumedAt = _defaultConsumedAt();
    mealType = args.mealType;
    for (final controller in [
      referenceAmountController,
      servingSizeController,
      quantityController,
      ...nutrientControllers.values,
    ]) {
      controller.addListener(_recalculatePreview);
    }
    load();
  }

  DateTime _defaultConsumedAt() {
    final now = _clock();
    final dayKey = args.dayKey;
    if (dayKey == null || dayKey == DayKey.fromDate(now)) return now;
    final day = DayKey.toDate(dayKey);
    return DateTime(day.year, day.month, day.day, now.hour, now.minute);
  }

  Future<void> load() async {
    isLoading = true;
    loadErrorKey = null;
    update([bodyId]);
    try {
      categories = await _categories.getAll();
      if (args.isEntry && args.isEdit) {
        final entry = await _entries.getById(args.entryId!);
        if (entry == null) throw StateError('Entry ${args.entryId} not found');
        _existingEntry = entry;
        _fillFromEntry(entry, keepDate: true);
      } else if (args.isEntry && args.sourceEntryId != null) {
        final entry = await _entries.getById(args.sourceEntryId!);
        if (entry != null) {
          _fillFromEntry(entry, keepDate: false);
          _sourceTemplateId = entry.templateId;
        }
      } else if (args.templateId != null) {
        final template = await _templates.getById(args.templateId!);
        if (template == null)
          throw StateError('Template ${args.templateId} not found');
        if (args.isEntry) {
          _sourceTemplateId = template.id;
        } else {
          _existingTemplate = template;
        }
        _fillFromTemplate(template);
      }
      if (categoryId != null &&
          categories.every((category) => category.id != categoryId)) {
        categoryId = null;
      }
      _recalculatePreview(notify: false);
    } catch (error, stackTrace) {
      AppLogger.error(
        source: 'FoodFormController',
        function: 'load',
        error: error,
        stackTrace: stackTrace,
      );
      loadErrorKey = 'error_load_food';
    } finally {
      isLoading = false;
      update([bodyId]);
    }
  }

  void _fillFromEntry(FoodEntry entry, {required bool keepDate}) {
    titleController.text = entry.title;
    descriptionController.text = entry.description ?? '';
    notesController.text = entry.notes ?? '';
    portionDescriptionController.text = entry.portionDescription ?? '';
    imagePath = entry.imagePath;
    categoryId = entry.categoryId;
    mealType = args.mealType ?? entry.mealType;
    if (keepDate) consumedAt = entry.consumedAt;
    _fillReference(entry.reference, entry.perReference);
    quantityController.text = _formatInput(entry.consumedQuantity);
    consumedUnit = entry.consumedUnit == entry.reference.unit
        ? null
        : entry.consumedUnit;
  }

  void _fillFromTemplate(FoodTemplate template) {
    titleController.text = template.title;
    descriptionController.text = template.description ?? '';
    notesController.text = template.notes ?? '';
    portionDescriptionController.text = template.portionDescription ?? '';
    imagePath = template.imagePath;
    categoryId = template.categoryId;
    mealType = args.mealType ?? template.mealType;
    _fillReference(template.reference, template.perReference);
    quantityController.text = _formatInput(template.defaultQuantity);
    consumedUnit = template.defaultUnit == template.reference.unit
        ? null
        : template.defaultUnit;
    isFavorite = template.isFavorite;
    ingredients = List.of(template.ingredients);
  }

  void _fillReference(NutritionReference reference, Nutrients perReference) {
    referenceUnit = reference.unit;
    referenceAmountController.text = _formatInput(reference.amount);
    servingSizeController.text = _formatInput(reference.servingSize);
    for (final key in NutrientKey.values) {
      nutrientControllers[key]!.text = _formatInput(perReference[key]);
    }
  }

  String _formatInput(double? value) {
    if (value == null) return '';
    return value == value.roundToDouble()
        ? value.toInt().toString()
        : value.toString();
  }

  void _recalculatePreview({bool notify = true}) {
    final reference = currentReference;
    final quantity = currentQuantity;
    final unit = effectiveConsumedUnit;
    previewUnitValid =
        NutritionCalculator.isUnitCompatible(reference, unit) &&
        NutritionCalculator.portionFactor(
              reference: reference,
              quantity: quantity,
              unit: unit,
            ) !=
            null;
    previewTotals = NutritionCalculator.consumedTotals(
      reference: reference,
      perReference: currentPerReference,
      quantity: quantity,
      unit: unit,
    );
    if (notify) update([previewId]);
  }

  String? validateTitle(String? value) => Validators.requiredText(value);

  String? validateOptionalText(String? value) => Validators.optionalText(value);

  String? validateNutrient(NutrientKey key, String? value) =>
      Validators.optionalNonNegative(value, max: key.maxValue);

  String? validatePositive(String? value) => Validators.optionalPositive(value);

  String? validateConsumedUnit() {
    final unit = effectiveConsumedUnit;
    if (!NutritionCalculator.isUnitCompatible(currentReference, unit))
      return errorUnitIncompatible;
    return null;
  }

  bool isStepValid(FoodFormStep target) => switch (target) {
    FoodFormStep.basic =>
      validateTitle(titleController.text) == null &&
          validateOptionalText(descriptionController.text) == null,
    FoodFormStep.nutrition => NutrientKey.values.every(
      (key) => validateNutrient(key, nutrientControllers[key]!.text) == null,
    ),
    FoodFormStep.portion =>
      validatePositive(referenceAmountController.text) == null &&
          validatePositive(servingSizeController.text) == null &&
          validatePositive(quantityController.text) == null &&
          validateOptionalText(portionDescriptionController.text) == null &&
          validateConsumedUnit() == null,
    FoodFormStep.details => validateOptionalText(notesController.text) == null,
  };

  void goToStep(FoodFormStep target) {
    if (target == step) return;
    stepDirection = target.index > step.index ? 1 : -1;
    step = target;
    showErrors = false;
    update([stepId]);
  }

  bool next() {
    if (!isLastStep) goToStep(FoodFormStep.values[step.index + 1]);

    if (!isStepValid(step)) {
      showErrors = true;
      update([stepId]);
      return false;
    }
    return true;
  }

  void back() {
    if (!isFirstStep) goToStep(FoodFormStep.values[step.index - 1]);
  }

  NutrientKey? nextNutrient(NutrientKey key) {
    final index = NutrientKey.values.indexOf(key) + 1;
    return index < NutrientKey.values.length ? NutrientKey.values[index] : null;
  }

  void setCategory(int? value) {
    categoryId = value;
    update([stepId]);
  }

  void setMealType(MealType? value) {
    mealType = value;
    update([stepId]);
  }

  void setDate(DateTime date) {
    consumedAt = DateTime(
      date.year,
      date.month,
      date.day,
      consumedAt.hour,
      consumedAt.minute,
    );
    update([stepId]);
  }

  void setTime(TimeOfDay time) {
    consumedAt = DateTime(
      consumedAt.year,
      consumedAt.month,
      consumedAt.day,
      time.hour,
      time.minute,
    );
    update([stepId]);
  }

  void setReferenceUnit(NutritionUnit? unit) {
    referenceUnit = unit;
    if (consumedUnit == unit ||
        (consumedUnit != null &&
            !availableConsumedUnits.contains(consumedUnit))) {
      consumedUnit = null;
    }
    _recalculatePreview(notify: false);
    update([portionId, previewId]);
  }

  void setConsumedUnit(NutritionUnit? unit) {
    consumedUnit = unit == referenceUnit ? null : unit;
    _recalculatePreview(notify: false);
    update([portionId, previewId]);
  }

  void setFavorite(bool value) {
    isFavorite = value;
    update([stepId]);
  }

  Future<void> pickImage(ImagePickSource source) async {
    try {
      final stored = await _images.pickAndStore(source);
      if (stored == null) return;
      imagePath = stored;
      update([imageId]);
    } catch (error, stackTrace) {
      AppLogger.error(
        source: 'FoodFormController',
        function: 'pickImage',
        error: error,
        stackTrace: stackTrace,
      );
      AppFeedback.error('error_image'.tr);
    }
  }

  void removeImage() {
    imagePath = null;
    update([imageId]);
  }

  String? addIngredient() {
    final nameError = Validators.requiredText(ingredientNameController.text);
    if (nameError != null) return nameError;
    final quantityError = Validators.optionalPositive(
      ingredientQuantityController.text,
    );
    if (quantityError != null) return quantityError;
    final unit = ingredientUnitController.text.trim();
    ingredients = [
      ...ingredients,
      TemplateIngredient(
        name: ingredientNameController.text.trim(),
        quantity: Validators.parseNumber(ingredientQuantityController.text),
        unit: unit.isEmpty ? null : unit,
      ),
    ];
    ingredientNameController.clear();
    ingredientQuantityController.clear();
    ingredientUnitController.clear();
    update([ingredientsId]);
    return null;
  }

  void removeIngredient(int index) {
    if (index < 0 || index >= ingredients.length) return;
    ingredients = [...ingredients]..removeAt(index);
    update([ingredientsId]);
  }

  FoodEntry buildEntry() {
    final reference = currentReference;
    final perReference = currentPerReference;
    final quantity = currentQuantity;
    final unit = effectiveConsumedUnit;
    final existing = _existingEntry;
    return FoodEntry(
      id: existing?.id,
      title: titleController.text.trim(),
      description: descriptionController.text,
      imagePath: imagePath,
      categoryId: categoryId,
      templateId: existing?.templateId ?? _sourceTemplateId,
      mealType: mealType,
      consumedAt: consumedAt,
      reference: reference,
      perReference: perReference,
      consumedQuantity: quantity,
      consumedUnit: unit,
      portionDescription: portionDescriptionController.text,
      totals: NutritionCalculator.consumedTotals(
        reference: reference,
        perReference: perReference,
        quantity: quantity,
        unit: unit,
      ),
      notes: notesController.text,
      createdAt: existing?.createdAt,
    );
  }

  FoodTemplate buildTemplate() => FoodTemplate(
    id: _existingTemplate?.id,
    title: titleController.text.trim(),
    description: descriptionController.text,
    imagePath: imagePath,
    categoryId: categoryId,
    mealType: mealType,
    reference: currentReference,
    perReference: currentPerReference,
    defaultQuantity: currentQuantity,
    defaultUnit: effectiveConsumedUnit,
    portionDescription: portionDescriptionController.text,
    isFavorite: isFavorite,
    notes: notesController.text,
    ingredients: ingredients,
  );

  Future<bool> save() async {
    if (isSaving) return false;
    for (final target in FoodFormStep.values) {
      if (!isStepValid(target)) {
        step = target;
        showErrors = true;
        update([stepId]);
        return false;
      }
    }
    isSaving = true;
    update([savingId]);
    try {
      if (args.isEntry) {
        final entry = buildEntry();
        if (entry.id == null) {
          await _entries.add(entry, saveAsFavoriteTemplate: isFavorite);
        } else {
          await _entries.update(entry);
        }
      } else {
        await _templates.save(buildTemplate());
      }
      AppFeedback.success('feedback_saved'.tr);
      return true;
    } catch (error, stackTrace) {
      AppLogger.error(
        source: 'FoodFormController',
        function: 'save',
        error: error,
        stackTrace: stackTrace,
      );
      AppFeedback.error('error_database'.tr);
      return false;
    } finally {
      isSaving = false;
      update([savingId]);
    }
  }

  Future<void> saveAndClose() async {
    if (await save()) Get.back<bool>(result: true);
  }

  @override
  void onClose() {
    for (final controller in [
      titleController,
      descriptionController,
      notesController,
      portionDescriptionController,
      referenceAmountController,
      servingSizeController,
      quantityController,
      ingredientNameController,
      ingredientQuantityController,
      ingredientUnitController,
      ...nutrientControllers.values,
    ]) {
      controller.dispose();
    }
    for (final node in nutrientFocusNodes.values) {
      node.dispose();
    }
    super.onClose();
  }
}
