import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/app/core/database/app_database.dart';
import 'package:food_tracker/app/core/services/app_initializer.dart';
import 'package:food_tracker/app/core/services/image_storage_service.dart';
import 'package:food_tracker/app/core/services/maintenance_service.dart';
import 'package:food_tracker/app/core/services/settings_service.dart';
import 'package:food_tracker/app/core/utils/app_formatters.dart';
import 'package:food_tracker/app/localization/app_language.dart';
import 'package:food_tracker/data/repositories/category_repository.dart';
import 'package:food_tracker/data/repositories/food_entry_repository.dart';
import 'package:food_tracker/data/repositories/food_template_repository.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/test_app.dart';
import '../helpers/test_database.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory documents;

  setUp(() {
    resetGetX();
    documents = Directory.systemTemp.createTempSync('initializer_test_');
  });

  tearDown(() {
    AppFormatters.setLocale('en');
    Get.reset();
    documents.deleteSync(recursive: true);
  });

  test('loads stored preferences and prepares the initial binding', () async {
    SharedPreferences.setMockInitialValues({
      SettingsService.languageKey: 'ar',
      SettingsService.themeModeKey: 'dark',
    });
    final database = createTestDatabase();
    addTearDown(database.close);

    final binding = await AppInitializer.initialize(database: database, documentsDirectory: documents);

    expect(binding.database, same(database));
    expect(binding.settings.language, AppLanguage.arabic);
    expect(binding.settings.themeMode, ThemeMode.dark);
    expect(binding.images.rootDirectory.path, documents.path);
    expect(AppFormatters.locale, 'ar');
  });

  test('initial binding registers shared services and repositories', () async {
    SharedPreferences.setMockInitialValues({});
    final database = createTestDatabase();
    addTearDown(database.close);

    final binding = await AppInitializer.initialize(database: database, documentsDirectory: documents);
    binding.dependencies();

    expect(Get.find<AppDatabase>(), same(database));
    expect(Get.find<SettingsService>(), same(binding.settings));
    expect(Get.find<ImageStorageService>(), same(binding.images));
    expect(Get.find<FoodEntryRepository>(), isA<FoodEntryRepository>());
    expect(Get.find<FoodTemplateRepository>(), isA<FoodTemplateRepository>());
    expect(Get.find<CategoryRepository>(), isA<CategoryRepository>());
    expect(Get.find<MaintenanceService>(), isA<MaintenanceService>());
    expect(await Get.delete<AppDatabase>(), isFalse);
    expect(Get.isRegistered<AppDatabase>(), isTrue);
  });
}
