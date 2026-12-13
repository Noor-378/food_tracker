import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/app/core/constants/app_enums.dart';
import 'package:food_tracker/app/localization/app_language.dart';
import 'package:food_tracker/app/routes/app_routes.dart';
import 'package:food_tracker/data/models/nutrients.dart';
import 'package:food_tracker/modules/food/food_form_args.dart';
import 'package:food_tracker/modules/food/food_form_controller.dart';
import 'package:food_tracker/modules/food/views/food_form_view.dart';
import 'package:get/get.dart';

import '../helpers/test_app.dart';
import '../helpers/test_environment.dart';

void main() {
  setUp(resetGetX);
  tearDown(Get.reset);

  Future<TestEnvironment> openForm(
    WidgetTester tester, {
    FoodFormArgs args = const FoodFormArgs.newEntry(),
    AppLanguage language = AppLanguage.english,
  }) async {
    final environment = await TestEnvironment.create(language: language);
    await environment.pumpApp(tester, language: language);
    await environment.pushRoute(tester, AppRoutes.foodForm, arguments: args);
    return environment;
  }

  testWidgets('route binding creates the form controller with the arguments', (tester) async {
    await openForm(tester, args: const FoodFormArgs.newEntry(mealType: MealType.dinner));
    final controller = Get.find<FoodFormController>();
    expect(controller.args.mealType, MealType.dinner);
    expect(find.text('Add food'), findsOneWidget);
    expect(find.text('Food name *'), findsOneWidget);
  });

  testWidgets('shows the required title error when moving on without a title', (tester) async {
    await openForm(tester);
    await tester.tap(find.byKey(const ValueKey('food_form_next')));
    await tester.pumpAndSettle();
    expect(find.text('This field is required'), findsOneWidget);
    expect(Get.find<FoodFormController>().step, FoodFormStep.basic);
  });

  testWidgets('navigating between steps keeps typed values', (tester) async {
    await openForm(tester);
    await tester.enterText(find.byKey(const ValueKey('food_title_field')), 'Falafel wrap');
    await tester.tap(find.byKey(const ValueKey('food_form_next')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('nutrient_calories')), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey('nutrient_calories')), '420');
    await tester.tap(find.byKey(const ValueKey('step_basic')));
    await tester.pumpAndSettle();
    expect(find.text('Falafel wrap'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('step_nutrition')));
    await tester.pumpAndSettle();
    expect(find.text('420'), findsOneWidget);
  });

  testWidgets('the keyboard next action moves through the nutrition fields', (tester) async {
    await openForm(tester);
    await tester.enterText(find.byKey(const ValueKey('food_title_field')), 'Apple');
    await tester.tap(find.byKey(const ValueKey('food_form_next')));
    await tester.pumpAndSettle();

    EditableText editable(String key) =>
        tester.widget<EditableText>(find.descendant(of: find.byKey(ValueKey(key)), matching: find.byType(EditableText)));

    expect(editable('nutrient_calories').textInputAction, TextInputAction.next);
    expect(editable('nutrient_${NutrientKey.values.last.name}').textInputAction, TextInputAction.done);

    expect(find.text('All values are optional. Leave a field empty if you do not know it — it will not be counted as zero.'),
        findsNothing);

    await tester.showKeyboard(find.byKey(const ValueKey('nutrient_calories')));
    for (final key in NutrientKey.values.skip(1)) {
      await tester.testTextInput.receiveAction(TextInputAction.next);
      await tester.pumpAndSettle();
      expect(editable('nutrient_${key.name}').focusNode.hasFocus, isTrue, reason: key.name);
    }
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(editable('nutrient_${NutrientKey.values.last.name}').focusNode.hasFocus, isFalse);
    expect(tester.takeException(), isNull);
  });

  Future<void> swipe(WidgetTester tester, double dx) async {
    await tester.fling(find.byKey(const ValueKey('food_form_swipe')), Offset(dx, 0), 1000);
    await tester.pumpAndSettle();
  }

  testWidgets('swiping moves between the wizard steps', (tester) async {
    await openForm(tester);
    final controller = Get.find<FoodFormController>();
    await swipe(tester, -300);
    expect(controller.step, FoodFormStep.basic);
    expect(find.text('This field is required'), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey('food_title_field')), 'Apple');
    await swipe(tester, -300);
    expect(controller.step, FoodFormStep.nutrition);
    expect(find.byKey(const ValueKey('step_nutrition')), findsOneWidget);
    await swipe(tester, -300);
    expect(controller.step, FoodFormStep.portion);
    await swipe(tester, 300);
    expect(controller.step, FoodFormStep.nutrition);
    await tester.fling(find.byKey(const ValueKey('nutrient_protein')), const Offset(300, 0), 1000);
    await tester.pumpAndSettle();
    expect(controller.step, FoodFormStep.basic);
    await swipe(tester, -300);
    expect(controller.step, FoodFormStep.nutrition);
    await tester.drag(find.byKey(const ValueKey('nutrient_protein')), const Offset(20, -200));
    await tester.pumpAndSettle();
    expect(controller.step, FoodFormStep.nutrition);
    await swipe(tester, 300);
    expect(controller.step, FoodFormStep.basic);
    await swipe(tester, 300);
    expect(controller.step, FoodFormStep.basic);
    expect(find.text('Apple'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('swiping follows the reading direction in Arabic', (tester) async {
    await openForm(tester, language: AppLanguage.arabic);
    final controller = Get.find<FoodFormController>();
    await tester.enterText(find.byKey(const ValueKey('food_title_field')), 'تفاح');
    await swipe(tester, 300);
    expect(controller.step, FoodFormStep.nutrition);
    await swipe(tester, -300);
    expect(controller.step, FoodFormStep.basic);
    expect(tester.takeException(), isNull);
  });

  testWidgets('optional nutrition fields can stay empty and invalid values are reported', (tester) async {
    await openForm(tester);
    await tester.enterText(find.byKey(const ValueKey('food_title_field')), 'Apple');
    await tester.tap(find.byKey(const ValueKey('food_form_next')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('food_form_next')));
    await tester.pumpAndSettle();
    expect(Get.find<FoodFormController>().step, FoodFormStep.portion);

    await tester.tap(find.byKey(const ValueKey('step_nutrition')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('nutrient_protein')), '99999');
    await tester.tap(find.byKey(const ValueKey('food_form_next')));
    await tester.pumpAndSettle();
    expect(find.text('Value is too large'), findsOneWidget);
  });

  testWidgets('portion preview reflects the reference basis and amount', (tester) async {
    await openForm(tester);
    final controller = Get.find<FoodFormController>();
    controller.titleController.text = 'Rice';
    controller.setReferenceUnit(NutritionUnit.gram);
    controller.nutrientControllers.values.first.text = '130';
    await tester.tap(find.byKey(const ValueKey('step_portion')));
    await tester.pumpAndSettle();
    expect(find.text('Per 100 g'), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey('quantity_field')), '200');
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: find.byKey(const ValueKey('nutrition_preview')), matching: find.text('260 kcal')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: find.byKey(const ValueKey('nutrition_preview')), matching: find.text('Not recorded')),
      findsWidgets,
    );
  });

  testWidgets('selecting a meal type and saving creates the entry and closes the form', (tester) async {
    final environment = await openForm(tester);
    await tester.enterText(find.byKey(const ValueKey('food_title_field')), 'Shakshuka');
    expect(tester.widget<ChoiceChip>(find.byKey(const ValueKey('meal_chip_breakfast'))).selected, isFalse);
    await tester.tap(find.byKey(const ValueKey('meal_chip_breakfast')));
    await tester.pumpAndSettle();
    expect(tester.widget<ChoiceChip>(find.byKey(const ValueKey('meal_chip_breakfast'))).selected, isTrue);
    await tester.tap(find.byKey(const ValueKey('food_form_save')));
    await tester.pumpAndSettle();

    expect(find.byType(FoodFormView), findsNothing);
    final entries = await environment.entries.search('Shakshuka');
    expect(entries.single.mealType, MealType.breakfast);
    expect(entries.single.totals.calories, isNull);
  });

  testWidgets('choosing a category from the dropdown', (tester) async {
    final environment = await openForm(tester);
    await tester.tap(find.byKey(const ValueKey('food_category_field')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fruits').last);
    await tester.pumpAndSettle();
    final categories = await environment.categories.getAll();
    expect(Get.find<FoodFormController>().categoryId, categories.firstWhere((c) => c.nameEn == 'Fruits').id);
  });

  testWidgets('edit form is prefilled and saves changes', (tester) async {
    final environment = await TestEnvironment.create();
    final id = await environment.entries.add(sampleEntry(title: 'Labneh', calories: 90));
    await environment.pumpApp(tester);
    await environment.pushRoute(tester, AppRoutes.foodForm, arguments: FoodFormArgs.editEntry(id));

    expect(find.text('Edit food'), findsOneWidget);
    expect(find.text('Labneh'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('step_details')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('favorite_switch')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('step_basic')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('food_title_field')), 'Labneh with oil');
    await tester.tap(find.byKey(const ValueKey('food_form_save')));
    await tester.pumpAndSettle();
    expect((await environment.entries.getById(id))!.title, 'Labneh with oil');
  });

  testWidgets('template form shows ingredients and the favorite option', (tester) async {
    final environment = await openForm(tester, args: const FoodFormArgs.newTemplate());
    expect(find.text('New template'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('food_title_field')), 'Tabbouleh');
    await tester.tap(find.byKey(const ValueKey('step_details')));
    await tester.pumpAndSettle();
    expect(find.text('Ingredients'), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey('ingredient_name_field')), 'Parsley');
    await tester.ensureVisible(find.byKey(const ValueKey('add_ingredient_button')));
    await tester.tap(find.byKey(const ValueKey('add_ingredient_button')));
    await tester.pumpAndSettle();
    expect(find.text('Parsley'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('favorite_switch')));
    await tester.pumpAndSettle();
    expect(tester.widget<SwitchListTile>(find.byKey(const ValueKey('favorite_switch'))).value, isTrue);
    await tester.tap(find.byKey(const ValueKey('food_form_save')));
    await tester.pumpAndSettle();
    final template = (await environment.templates.getTemplates()).single;
    expect(template.isFavorite, isTrue);
  });

  testWidgets('the form renders right to left in Arabic', (tester) async {
    await openForm(tester, language: AppLanguage.arabic);
    expect(find.text('إضافة طعام'), findsOneWidget);
    expect(find.text('اسم الطعام *'), findsOneWidget);
    expect(Directionality.of(tester.element(find.byType(FoodFormView))), TextDirection.rtl);
    await tester.tap(find.byKey(const ValueKey('food_form_next')));
    await tester.pumpAndSettle();
    expect(find.text('هذا الحقل مطلوب'), findsOneWidget);
  });
}
