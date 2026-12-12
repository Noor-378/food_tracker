import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/app/core/constants/app_enums.dart';
import 'package:food_tracker/app/core/services/app_logger.dart';
import 'package:food_tracker/app/core/services/image_storage_service.dart';
import 'package:food_tracker/data/models/food_entry.dart';
import 'package:food_tracker/data/models/food_template.dart';
import 'package:food_tracker/data/models/nutrients.dart';
import 'package:food_tracker/data/repositories/food_entry_repository.dart';
import 'package:food_tracker/modules/food/food_form_args.dart';
import 'package:food_tracker/modules/food/food_form_controller.dart';
import 'package:get/get.dart';

import '../helpers/test_app.dart';
import '../helpers/test_environment.dart';

class _FailingEntries extends Fake implements FoodEntryRepository {
  @override
  Future<int> add(FoodEntry entry, {bool saveAsFavoriteTemplate = false}) => Future.error(StateError('disk full'));
}

void main() {
  late TestEnvironment environment;
  late List<String> logs;
  late LogSink originalSink;

  setUp(() async {
    resetGetX();
    environment = await TestEnvironment.create();
    logs = [];
    originalSink = AppLogger.sink;
    AppLogger.sink = logs.add;
  });

  tearDown(() {
    AppLogger.sink = originalSink;
    Get.reset();
  });

  Future<FoodFormController> createController(
    FoodFormArgs args, {
    FoodEntryRepository? entries,
    ImageStorageService? images,
  }) async {
    final controller = FoodFormController(
      args: args,
      entries: entries ?? environment.entries,
      templates: environment.templates,
      categories: environment.categories,
      images: images ?? environment.images,
      clock: () => testNow,
    );
    controller.onInit();
    await pumpEventQueue();
    addTearDown(controller.onClose);
    return controller;
  }

  group('new entry', () {
    test('starts empty on step one with defaults', () async {
      final controller = await createController(const FoodFormArgs.newEntry(mealType: MealType.lunch));
      expect(controller.isLoading, isFalse);
      expect(controller.step, FoodFormStep.basic);
      expect(controller.mealType, MealType.lunch);
      expect(controller.consumedAt, testNow);
      expect(controller.categories, hasLength(8));
      expect(controller.titleController.text, isEmpty);
    });

    test('a past day keeps the current time of day', () async {
      final controller = await createController(const FoodFormArgs.newEntry(dayKey: 20261201));
      expect(controller.consumedAt, DateTime(2026, 12, 1, 13, 30));
    });

    test('next is blocked until a title is entered', () async {
      final controller = await createController(const FoodFormArgs.newEntry());
      expect(controller.next(), isFalse);
      expect(controller.showErrors, isTrue);
      expect(controller.step, FoodFormStep.basic);

      controller.titleController.text = 'Apple';
      expect(controller.next(), isTrue);
      expect(controller.step, FoodFormStep.nutrition);
      expect(controller.showErrors, isFalse);
    });

    test('moving between steps keeps entered values', () async {
      final controller = await createController(const FoodFormArgs.newEntry());
      controller.titleController.text = 'Apple';
      controller.goToStep(FoodFormStep.details);
      controller.notesController.text = 'crisp';
      controller.back();
      controller.back();
      controller.back();
      expect(controller.step, FoodFormStep.basic);
      expect(controller.titleController.text, 'Apple');
      expect(controller.notesController.text, 'crisp');
    });

    test('only the title is required to save', () async {
      final controller = await createController(const FoodFormArgs.newEntry());
      controller.titleController.text = 'Mystery snack';
      expect(await controller.save(), isTrue);
      final saved = (await environment.entries.entriesForDay(testToday)).single;
      expect(saved.title, 'Mystery snack');
      expect(saved.totals.isEmpty, isTrue);
      expect(saved.mealType, isNull);
    });

    test('save jumps to the first invalid step', () async {
      final controller = await createController(const FoodFormArgs.newEntry());
      controller.titleController.text = 'Apple';
      controller.nutrientControllers[NutrientKey.protein]!.text = '-4';
      controller.goToStep(FoodFormStep.details);
      expect(await controller.save(), isFalse);
      expect(controller.step, FoodFormStep.nutrition);
      expect(controller.showErrors, isTrue);
      expect(await environment.entries.entriesForDay(testToday), isEmpty);
    });

    test('saves consumed totals calculated from the reference basis', () async {
      final controller = await createController(const FoodFormArgs.newEntry());
      controller.titleController.text = 'Rice';
      controller.setReferenceUnit(NutritionUnit.gram);
      controller.referenceAmountController.text = '100';
      controller.nutrientControllers[NutrientKey.calories]!.text = '130';
      controller.nutrientControllers[NutrientKey.carbs]!.text = '28,5';
      controller.quantityController.text = '250';
      controller.setMealType(MealType.dinner);
      controller.setCategory(controller.categories.first.id);

      expect(await controller.save(), isTrue);
      final saved = (await environment.entries.entriesForDay(testToday)).single;
      expect(saved.perReference.calories, 130);
      expect(saved.totals.calories, 325);
      expect(saved.totals.carbs, 71.25);
      expect(saved.totals.protein, isNull);
      expect(saved.consumedQuantity, 250);
      expect(saved.consumedUnit, NutritionUnit.gram);
      expect(saved.mealType, MealType.dinner);
      expect(saved.categoryId, controller.categories.first.id);
    });

    test('incompatible units block saving at the portion step', () async {
      final controller = await createController(const FoodFormArgs.newEntry());
      controller.titleController.text = 'Juice';
      controller.setReferenceUnit(NutritionUnit.gram);
      controller.quantityController.text = '2';
      controller.servingSizeController.text = '30';
      controller.setConsumedUnit(NutritionUnit.serving);
      controller.servingSizeController.clear();

      expect(controller.validateConsumedUnit(), FoodFormController.errorUnitIncompatible);
      expect(await controller.save(), isFalse);
      expect(controller.step, FoodFormStep.portion);
    });

    test('changing the reference unit resets an incompatible consumed unit', () async {
      final controller = await createController(const FoodFormArgs.newEntry());
      controller.setReferenceUnit(NutritionUnit.gram);
      controller.servingSizeController.text = '40';
      controller.setConsumedUnit(NutritionUnit.serving);
      expect(controller.consumedUnit, NutritionUnit.serving);
      controller.setReferenceUnit(NutritionUnit.milliliter);
      controller.servingSizeController.clear();
      controller.setReferenceUnit(NutritionUnit.milliliter);
      expect(controller.consumedUnit, isNull);
    });

    test('preview updates its section as values change', () async {
      final controller = await createController(const FoodFormArgs.newEntry());
      var previewUpdates = 0;
      var stepUpdates = 0;
      controller.addListenerId(FoodFormController.previewId, () => previewUpdates++);
      controller.addListenerId(FoodFormController.stepId, () => stepUpdates++);

      controller.setReferenceUnit(NutritionUnit.gram);
      controller.nutrientControllers[NutrientKey.calories]!.text = '200';
      controller.quantityController.text = '50';

      expect(controller.previewTotals.calories, 100);
      expect(controller.previewUnitValid, isTrue);
      expect(previewUpdates, greaterThanOrEqualTo(3));
      expect(stepUpdates, 0);
    });

    test('save as favorite creates a favorite template', () async {
      final controller = await createController(const FoodFormArgs.newEntry());
      controller.titleController.text = 'Protein bar';
      controller.setFavorite(true);
      expect(await controller.save(), isTrue);
      final favorites = await environment.templates.getTemplates(favoritesOnly: true);
      expect(favorites.single.title, 'Protein bar');
    });

    test('date and time pickers update the consumption time', () async {
      final controller = await createController(const FoodFormArgs.newEntry());
      controller.setDate(DateTime(2026, 11, 30));
      controller.setTime(const TimeOfDay(hour: 7, minute: 15));
      expect(controller.consumedAt, DateTime(2026, 11, 30, 7, 15));
      expect(controller.buildEntry().dayKey, 20261130);
    });

    test('picking an image stores it and removing clears it', () async {
      final source = File('${Directory.systemTemp.createTempSync('pick_').path}/p.jpg')..writeAsBytesSync([9]);
      final images = createTestImages(pick: (_) async => source.path);
      final controller = await createController(const FoodFormArgs.newEntry(), images: images);
      var imageUpdates = 0;
      controller.addListenerId(FoodFormController.imageId, () => imageUpdates++);

      await controller.pickImage(ImagePickSource.gallery);
      expect(controller.imagePath, startsWith('images/'));
      controller.removeImage();
      expect(controller.imagePath, isNull);
      expect(imageUpdates, 2);
    });

    test('a failing image picker is logged and keeps the form usable', () async {
      final images = createTestImages(pick: (_) async => throw StateError('camera busy'));
      final controller = await createController(const FoodFormArgs.newEntry(), images: images);
      await controller.pickImage(ImagePickSource.camera);
      expect(controller.imagePath, isNull);
      expect(logs.single, contains('Function: pickImage'));
    });

    test('repository failure is logged and reported as not saved', () async {
      final controller = await createController(const FoodFormArgs.newEntry(), entries: _FailingEntries());
      controller.titleController.text = 'Apple';
      expect(await controller.save(), isFalse);
      expect(controller.isSaving, isFalse);
      expect(logs.single, contains('Controller: FoodFormController'));
      expect(logs.single, contains('Function: save'));
    });
  });

  group('editing and reuse', () {
    test('edit loads the entry and updates it in place', () async {
      final id = await environment.entries.add(sampleEntry(title: 'Toast', calories: 80));
      final controller = await createController(FoodFormArgs.editEntry(id));
      expect(controller.titleController.text, 'Toast');
      expect(controller.nutrientControllers[NutrientKey.calories]!.text, '80');
      expect(controller.consumedAt, testNow);

      controller.titleController.text = 'Butter toast';
      expect(await controller.save(), isTrue);
      final all = await environment.entries.entriesForDay(testToday);
      expect(all.single.id, id);
      expect(all.single.title, 'Butter toast');
    });

    test('editing a missing entry shows a load error', () async {
      final controller = await createController(const FoodFormArgs.editEntry(404));
      expect(controller.loadErrorKey, 'error_load_food');
      expect(logs.single, contains('Function: load'));
    });

    test('entry from a template is prefilled and leaves the template unchanged', () async {
      final templateId = await environment.templates.save(sampleTemplate());
      final controller = await createController(FoodFormArgs.entryFromTemplate(templateId, mealType: MealType.snack));
      expect(controller.titleController.text, 'Greek yogurt');
      expect(controller.quantityController.text, '150');
      expect(controller.referenceUnit, NutritionUnit.gram);
      expect(controller.consumedUnit, isNull);
      expect(controller.mealType, MealType.snack);

      controller.quantityController.text = '200';
      expect(await controller.save(), isTrue);
      final entry = (await environment.entries.entriesForDay(testToday)).single;
      expect(entry.templateId, templateId);
      expect(entry.totals.calories, 120);
      final template = (await environment.templates.getById(templateId))!;
      expect(template.defaultQuantity, 150);
      expect(template.useCount, 1);
    });

    test('entry from a previous entry creates a new record at the new time', () async {
      final id = await environment.entries.add(sampleEntry(title: 'Lentil soup', at: DateTime(2026, 12, 1, 12)));
      final controller = await createController(FoodFormArgs.entryFromPrevious(id));
      expect(controller.titleController.text, 'Lentil soup');
      expect(controller.consumedAt, testNow);
      expect(await controller.save(), isTrue);
      expect(await environment.entries.entriesForDay(20261201), hasLength(1));
      expect(await environment.entries.entriesForDay(testToday), hasLength(1));
    });
  });

  group('templates', () {
    test('creates a template with ingredients', () async {
      final controller = await createController(const FoodFormArgs.newTemplate());
      expect(controller.isEntry, isFalse);
      controller.titleController.text = 'Porridge';
      controller.ingredientNameController.text = 'Oats';
      controller.ingredientQuantityController.text = '50';
      controller.ingredientUnitController.text = 'g';
      expect(controller.addIngredient(), isNull);
      controller.ingredientNameController.text = 'Milk';
      expect(controller.addIngredient(), isNull);
      controller.setFavorite(true);

      expect(await controller.save(), isTrue);
      final template = (await environment.templates.getTemplates()).single;
      final loaded = (await environment.templates.getById(template.id!))!;
      expect(loaded.isFavorite, isTrue);
      expect(loaded.ingredients, const [
        TemplateIngredient(name: 'Oats', quantity: 50, unit: 'g'),
        TemplateIngredient(name: 'Milk'),
      ]);
      expect(await environment.entries.entriesForDay(testToday), isEmpty);
    });

    test('ingredient validation and removal', () async {
      final controller = await createController(const FoodFormArgs.newTemplate());
      expect(controller.addIngredient(), 'validation_required');
      controller.ingredientNameController.text = 'Salt';
      controller.ingredientQuantityController.text = '0';
      expect(controller.addIngredient(), 'validation_positive');
      controller.ingredientQuantityController.clear();
      expect(controller.addIngredient(), isNull);
      controller.removeIngredient(5);
      expect(controller.ingredients, hasLength(1));
      controller.removeIngredient(0);
      expect(controller.ingredients, isEmpty);
    });

    test('editing a template keeps its usage count', () async {
      final templateId = await environment.templates.save(sampleTemplate());
      await environment.entries.add(sampleEntry(templateId: templateId));
      final controller = await createController(FoodFormArgs.editTemplate(templateId));
      controller.nutrientControllers[NutrientKey.calories]!.text = '70';
      expect(await controller.save(), isTrue);
      final template = (await environment.templates.getById(templateId))!;
      expect(template.perReference, const Nutrients(calories: 70, protein: 10));
      expect(template.useCount, 1);
    });
  });
}
