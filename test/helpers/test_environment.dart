import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/app/bindings/initial_binding.dart';
import 'package:food_tracker/app/core/constants/app_enums.dart';
import 'package:food_tracker/app/core/database/app_database.dart';
import 'package:food_tracker/app/core/services/backup_service.dart';
import 'package:food_tracker/app/core/services/csv_export_service.dart';
import 'package:food_tracker/app/core/services/file_transfer_gateway.dart';
import 'package:food_tracker/app/core/services/image_storage_service.dart';
import 'package:food_tracker/app/core/services/reminder_sound_gateway.dart';
import 'package:food_tracker/app/core/services/settings_service.dart';
import 'package:food_tracker/app/localization/app_language.dart';
import 'package:food_tracker/app/routes/app_pages.dart';
import 'package:food_tracker/data/local/data_change_notifier.dart';
import 'package:food_tracker/data/models/food_entry.dart';
import 'package:food_tracker/data/models/food_template.dart';
import 'package:food_tracker/data/models/nutrients.dart';
import 'package:food_tracker/data/models/nutrition_reference.dart';
import 'package:food_tracker/data/repositories/achievement_repository.dart';
import 'package:food_tracker/data/repositories/app_settings_repository.dart';
import 'package:food_tracker/data/repositories/category_repository.dart';
import 'package:food_tracker/data/repositories/food_entry_repository.dart';
import 'package:food_tracker/data/repositories/food_template_repository.dart';
import 'package:food_tracker/data/repositories/goal_repository.dart';
import 'package:food_tracker/data/repositories/health_repositories.dart';
import 'package:food_tracker/data/repositories/meal_plan_repository.dart';
import 'package:food_tracker/data/repositories/measurement_repository.dart';
import 'package:food_tracker/data/repositories/reminder_repository.dart';
import 'package:food_tracker/data/repositories/shopping_repository.dart';
import 'package:food_tracker/data/repositories/statistics_repository.dart';
import 'package:food_tracker/data/repositories/steps_repository.dart';
import 'package:food_tracker/data/repositories/water_repository.dart';
import 'package:food_tracker/data/repositories/weekly_report_repository.dart';
import 'package:food_tracker/data/repositories/weight_repository.dart';
import 'package:get/get.dart';

import 'fake_file_transfer_gateway.dart';
import 'fake_notification_scheduler.dart';
import 'fake_reminder_sound_gateway.dart';
import 'fake_steps_gateway.dart';
import 'test_app.dart';
import 'test_database.dart';

final DateTime testNow = DateTime(2026, 12, 11, 13, 30);
const int testToday = 20261211;

ImageStorageService createTestImages({ImagePickFunction? pick}) {
  final directory = Directory.systemTemp.createTempSync('food_tracker_test_');
  addTearDown(() {
    if (directory.existsSync()) directory.deleteSync(recursive: true);
  });
  return ImageStorageService(rootDirectory: directory, pick: pick ?? (_) async => null);
}

class TestEnvironment {
  TestEnvironment._(this.database, this.settings, this.images, this.notifier);

  static Future<TestEnvironment> create({
    AppLanguage language = AppLanguage.english,
    ThemeMode themeMode = ThemeMode.light,
    ImagePickFunction? pick,
  }) async {
    final database = createTestDatabase();
    addTearDown(database.close);
    return TestEnvironment._(
      database,
      await createTestSettings(language: language, themeMode: themeMode),
      createTestImages(pick: pick),
      DataChangeNotifier(),
    );
  }

  final AppDatabase database;
  final SettingsService settings;
  final ImageStorageService images;
  final DataChangeNotifier notifier;

  late final FoodEntryRepository entries = FoodEntryRepository(database, notifier, clock: () => testNow);
  late final FoodTemplateRepository templates = FoodTemplateRepository(database, notifier, clock: () => testNow);
  late final CategoryRepository categories = CategoryRepository(database, notifier, clock: () => testNow);
  late final GoalRepository goals = GoalRepository(database, notifier, clock: () => testNow);
  late final MealPlanRepository plans = MealPlanRepository(database, notifier, clock: () => testNow);
  late final WeightRepository weight = WeightRepository(database, notifier, clock: () => testNow);
  late final ProfileRepository profile = ProfileRepository(database, notifier, clock: () => testNow);
  late final MeasurementRepository measurements = MeasurementRepository(database, notifier, clock: () => testNow);
  DateTime Function() waterClock = () => testNow;
  late final WaterRepository water = WaterRepository(database, notifier, clock: () => waterClock());
  late final AppSettingsRepository appSettings = AppSettingsRepository(database, notifier);
  DateTime Function() healthClock = DateTime.now;
  late final JournalRepository journal = JournalRepository(database, notifier, clock: () => healthClock());
  late final FastingRepository fasting = FastingRepository(database, notifier, clock: () => healthClock());
  late final ShoppingRepository shopping = ShoppingRepository(database, notifier, clock: () => testNow);
  late final StatisticsRepository statistics = StatisticsRepository(database);
  late final StepsRepository steps = StepsRepository(database, notifier, clock: () => stepsClock());
  final FakeStepsGateway stepsGateway = FakeStepsGateway();
  DateTime Function() stepsClock = () => testNow;
  late final ReminderRepository reminders = ReminderRepository(database, notifier, clock: () => testNow);
  final FakeNotificationScheduler scheduler = FakeNotificationScheduler();
  final FakeReminderSoundGateway sounds = FakeReminderSoundGateway();
  late final WeeklyReportRepository weeklyReports = WeeklyReportRepository(
    statistics: statistics,
    goals: goals,
    water: water,
    steps: steps,
    weight: weight,
    profile: profile,
    measurements: measurements,
    fasting: fasting,
    journal: journal,
    plans: plans,
    settings: appSettings,
  );
  late final AchievementRepository achievements = AchievementRepository(
    statistics: statistics,
    goals: goals,
    water: water,
    steps: steps,
    weight: weight,
    fasting: fasting,
    journal: journal,
    settings: appSettings,
  );
  DateTime Function() reminderClock = DateTime.now;
  final FakeFileTransferGateway transfers = FakeFileTransferGateway();
  late final Directory transferDirectory = _temporaryDirectory('food_tracker_transfer_');
  late BackupService backupService = BackupService(
    database: database,
    images: images,
    settings: settings,
    notifier: notifier,
    workDirectory: () async => transferDirectory,
    clock: () => testNow,
  );
  late CsvExportService csvService = CsvExportService(database, workDirectory: () async => transferDirectory);

  static Directory _temporaryDirectory(String prefix) {
    final directory = Directory.systemTemp.createTempSync(prefix);
    addTearDown(() {
      if (directory.existsSync()) directory.deleteSync(recursive: true);
    });
    return directory;
  }

  InitialBinding get binding => _TestInitialBinding(this);

  void registerAll() => binding.dependencies();

  Future<void> pumpApp(
    WidgetTester tester, {
    AppLanguage language = AppLanguage.english,
    ThemeMode themeMode = ThemeMode.light,
    Size size = phoneSurfaceSize,
    double textScale = 1,
  }) async {
    await pumpTestApp(
      tester,
      initialRoute: AppPages.initial,
      getPages: AppPages.routes,
      initialBinding: binding,
      language: language,
      themeMode: themeMode,
      size: size,
      textScale: textScale,
    );
  }

  Future<void> pushRoute(WidgetTester tester, String route, {Object? arguments}) async {
    unawaited(Get.toNamed<dynamic>(route, arguments: arguments));
    await tester.pumpAndSettle();
  }
}

class _TestInitialBinding extends InitialBinding {
  _TestInitialBinding(this.environment)
      : super(
          database: environment.database,
          settings: environment.settings,
          images: environment.images,
          scheduler: environment.scheduler,
          transfers: environment.transfers,
          sounds: environment.sounds,
        );

  final TestEnvironment environment;

  @override
  void dependencies() {
    Get.put<AppDatabase>(environment.database, permanent: true);
    Get.put<SettingsService>(environment.settings, permanent: true);
    Get.put<ImageStorageService>(environment.images, permanent: true);
    Get.put<DataChangeNotifier>(environment.notifier, permanent: true);
    Get.put<FoodEntryRepository>(environment.entries, permanent: true);
    Get.put<FoodTemplateRepository>(environment.templates, permanent: true);
    Get.put<CategoryRepository>(environment.categories, permanent: true);
    Get.put<GoalRepository>(environment.goals, permanent: true);
    Get.put<WaterRepository>(environment.water, permanent: true);
    Get.put<AppSettingsRepository>(environment.appSettings, permanent: true);
    Get.put<MealPlanRepository>(environment.plans, permanent: true);
    Get.put<WeightRepository>(environment.weight, permanent: true);
    Get.put<ProfileRepository>(environment.profile, permanent: true);
    Get.put<MeasurementRepository>(environment.measurements, permanent: true);
    Get.put<JournalRepository>(environment.journal, permanent: true);
    Get.put<FastingRepository>(environment.fasting, permanent: true);
    Get.put<ShoppingRepository>(environment.shopping, permanent: true);
    Get.put<StatisticsRepository>(environment.statistics, permanent: true);
    Get.put<ReminderRepository>(environment.reminders, permanent: true);
    Get.put<StepsRepository>(environment.steps, permanent: true);
    Get.put<WeeklyReportRepository>(environment.weeklyReports, permanent: true);
    Get.put<AchievementRepository>(environment.achievements, permanent: true);
    InitialBinding.registerStepsService(environment.stepsGateway, clock: () => environment.stepsClock());
    InitialBinding.registerReminderService(environment.scheduler, clock: () => environment.reminderClock());
    Get.put<ReminderSoundGateway>(environment.sounds, permanent: true);
    Get.put<FileTransferGateway>(environment.transfers, permanent: true);
    Get.put<BackupService>(environment.backupService, permanent: true);
    Get.put<CsvExportService>(environment.csvService, permanent: true);
  }
}

FoodEntry sampleEntry({
  String title = 'Oatmeal',
  DateTime? at,
  MealType? mealType = MealType.breakfast,
  double? calories = 150,
  double? protein = 5,
  int? categoryId,
  int? templateId,
  String? notes,
  String? imagePath,
}) {
  final perReference = Nutrients(calories: calories, protein: protein);
  return FoodEntry(
    title: title,
    consumedAt: at ?? testNow,
    mealType: mealType,
    categoryId: categoryId,
    templateId: templateId,
    perReference: perReference,
    totals: perReference,
    notes: notes,
    imagePath: imagePath,
  );
}

FoodTemplate sampleTemplate({
  String title = 'Greek yogurt',
  bool isFavorite = false,
  List<TemplateIngredient> ingredients = const [],
}) =>
    FoodTemplate(
      title: title,
      isFavorite: isFavorite,
      reference: const NutritionReference(amount: 100, unit: NutritionUnit.gram),
      perReference: const Nutrients(calories: 60, protein: 10),
      defaultQuantity: 150,
      defaultUnit: NutritionUnit.gram,
      ingredients: ingredients,
    );
