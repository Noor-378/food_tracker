import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/app/routes/app_routes.dart';
import 'package:food_tracker/modules/categories/views/categories_view.dart';
import 'package:food_tracker/modules/food/food_picker_controller.dart';
import 'package:food_tracker/modules/food/views/food_detail_view.dart';
import 'package:food_tracker/modules/food/views/food_form_view.dart';
import 'package:food_tracker/modules/templates/views/templates_view.dart';
import 'package:get/get.dart';

import '../helpers/test_app.dart';
import '../helpers/test_environment.dart';

void main() {
  setUp(resetGetX);
  tearDown(Get.reset);

  group('categories', () {
    testWidgets('settings opens the category list with defaults', (tester) async {
      final environment = await TestEnvironment.create();
      await environment.pumpApp(tester);
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('settings_categories')));
      await tester.pumpAndSettle();
      expect(find.byType(CategoriesView), findsOneWidget);
      expect(find.text('Fast Food'), findsOneWidget);
      expect(find.text('وجبات سريعة'), findsOneWidget);
    });

    testWidgets('adding a category validates both names', (tester) async {
      final environment = await TestEnvironment.create();
      await environment.pumpApp(tester);
      await environment.pushRoute(tester, AppRoutes.categories);

      await tester.tap(find.byKey(const ValueKey('add_category')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('category_save')));
      await tester.pumpAndSettle();
      expect(find.text('This field is required'), findsNWidgets(2));

      await tester.enterText(find.byKey(const ValueKey('category_name_en')), 'Seafood');
      await tester.enterText(find.byKey(const ValueKey('category_name_ar')), 'مأكولات بحرية');
      await tester.tap(find.byKey(const ValueKey('category_save')));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.text('Seafood'), findsOneWidget);
      expect((await environment.categories.getAll()).last.nameAr, 'مأكولات بحرية');
    });

    testWidgets('deleting a used category explains entries are kept', (tester) async {
      final environment = await TestEnvironment.create();
      final category = (await environment.categories.getAll()).first;
      await environment.entries.add(sampleEntry(categoryId: category.id));
      await environment.pumpApp(tester);
      await environment.pushRoute(tester, AppRoutes.categories);

      await tester.tap(find.byKey(ValueKey('delete_category_${category.id}')));
      await tester.pumpAndSettle();
      expect(find.text('1 food entries use this category. They will be kept without a category.'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
      await tester.pumpAndSettle();
      expect(find.text('Fast Food'), findsNothing);
      expect(await environment.entries.search('Oatmeal'), hasLength(1));
    });
  });

  group('templates', () {
    testWidgets('shows the empty state and opens the template form', (tester) async {
      final environment = await TestEnvironment.create();
      await environment.pumpApp(tester);
      await environment.pushRoute(tester, AppRoutes.templates);
      expect(find.byType(TemplatesView), findsOneWidget);
      expect(find.text('No templates yet.'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('add_template')));
      await tester.pumpAndSettle();
      expect(find.byType(FoodFormView), findsOneWidget);
      expect(find.text('New template'), findsOneWidget);
    });

    testWidgets('star toggles favorite and favorites only filters', (tester) async {
      final environment = await TestEnvironment.create();
      final id = await environment.templates.save(sampleTemplate(title: 'Fattoush'));
      await environment.templates.save(sampleTemplate(title: 'Manakish'));
      await environment.pumpApp(tester);
      await environment.pushRoute(tester, AppRoutes.templates);

      await tester.tap(find.byKey(ValueKey('template_favorite_$id')));
      await tester.pumpAndSettle();
      expect((await environment.templates.getById(id))!.isFavorite, isTrue);

      await tester.tap(find.byKey(const ValueKey('favorites_only_switch')));
      await tester.pumpAndSettle();
      expect(find.text('Fattoush'), findsOneWidget);
      expect(find.text('Manakish'), findsNothing);
    });

    testWidgets('tapping a template starts a diary entry from it', (tester) async {
      final environment = await TestEnvironment.create();
      await environment.templates.save(sampleTemplate(title: 'Fattoush'));
      await environment.pumpApp(tester);
      await environment.pushRoute(tester, AppRoutes.templates);
      await tester.tap(find.text('Fattoush'));
      await tester.pumpAndSettle();
      expect(find.text('Add food'), findsOneWidget);
      expect(find.text('Fattoush'), findsOneWidget);
    });
  });

  group('picker and details', () {
    testWidgets('picker tabs show favorites, templates and recent entries', (tester) async {
      final environment = await TestEnvironment.create();
      await environment.templates.save(sampleTemplate(title: 'Fav food', isFavorite: true));
      await environment.templates.save(sampleTemplate(title: 'Plain food'));
      await environment.entries.add(sampleEntry(title: 'Logged food'));
      await environment.pumpApp(tester);
      await environment.pushRoute(tester, AppRoutes.foodPicker, arguments: const FoodPickerArgs());

      expect(find.text('Fav food'), findsOneWidget);
      expect(find.text('Plain food'), findsNothing);
      await tester.tap(find.text('Templates'));
      await tester.pumpAndSettle();
      expect(find.text('Plain food'), findsOneWidget);
      await tester.tap(find.text('Recent'));
      await tester.pumpAndSettle();
      expect(find.text('Logged food'), findsOneWidget);

      await tester.tap(find.text('Logged food'));
      await tester.pumpAndSettle();
      expect(find.byType(FoodFormView), findsOneWidget);
      expect(find.text('Logged food'), findsOneWidget);
    });

    testWidgets('detail favorite button toggles the star', (tester) async {
      final environment = await TestEnvironment.create();
      final id = await environment.entries.add(sampleEntry(title: 'Kunafa', calories: 500));
      await environment.pumpApp(tester);
      await environment.pushRoute(tester, AppRoutes.foodDetail, arguments: id);

      expect(find.byType(FoodDetailView), findsOneWidget);
      expect(find.byIcon(Icons.star_border), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('favorite_button')));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.star), findsOneWidget);
      expect(await environment.templates.getTemplates(favoritesOnly: true), hasLength(1));
    });

    testWidgets('detail delete returns to the previous screen', (tester) async {
      final environment = await TestEnvironment.create();
      final id = await environment.entries.add(sampleEntry(title: 'Kunafa'));
      await environment.pumpApp(tester);
      await environment.pushRoute(tester, AppRoutes.foodDetail, arguments: id);

      await tester.tap(find.byTooltip('More options'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
      await tester.pumpAndSettle();
      expect(find.byType(FoodDetailView), findsNothing);
      expect(await environment.entries.getById(id), isNull);
    });

    testWidgets('a missing entry shows an error with retry', (tester) async {
      final environment = await TestEnvironment.create();
      await environment.pumpApp(tester);
      await environment.pushRoute(tester, AppRoutes.foodDetail, arguments: 404);
      expect(find.text('This entry no longer exists.'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
    });
  });
}
