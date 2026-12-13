import 'package:get/get.dart';

import '../../data/local/data_change_notifier.dart';
import '../../data/repositories/achievement_repository.dart';
import '../../data/repositories/app_settings_repository.dart';
import '../../data/repositories/category_repository.dart';
import '../../data/repositories/food_entry_repository.dart';
import '../../data/repositories/food_template_repository.dart';
import '../../data/repositories/goal_repository.dart';
import '../../data/repositories/health_repositories.dart';
import '../../data/repositories/meal_plan_repository.dart';
import '../../data/repositories/reminder_repository.dart';
import '../../modules/reminders/reminder_navigation.dart';
import '../../data/repositories/measurement_repository.dart';
import '../../data/repositories/shopping_repository.dart';
import '../../data/repositories/statistics_repository.dart';
import '../../data/repositories/steps_repository.dart';
import '../../data/repositories/water_repository.dart';
import '../../data/repositories/weekly_report_repository.dart';
import '../../data/repositories/weight_repository.dart';
import '../core/database/app_database.dart';
import '../core/services/backup_service.dart';
import '../core/services/csv_export_service.dart';
import '../core/services/file_transfer_gateway.dart';
import '../core/services/home_widget_gateway.dart';
import '../core/services/home_widget_service.dart';
import '../core/services/health_widget_gateway.dart';
import '../core/services/health_widget_service.dart';
import '../core/services/water_widget_gateway.dart';
import '../core/services/water_widget_service.dart';
import '../core/services/image_storage_service.dart';
import '../core/services/maintenance_service.dart';
import '../core/services/notification_scheduler.dart';
import '../core/services/reminder_service.dart';
import '../core/services/streak_reminder_service.dart';
import '../core/services/reminder_sound_gateway.dart';
import '../core/services/settings_service.dart';
import '../core/services/steps_gateway.dart';
import '../core/services/steps_service.dart';

class InitialBinding extends Bindings {
  InitialBinding({
    required this.database,
    required this.settings,
    required this.images,
    NotificationScheduler? scheduler,
    FileTransferGateway? transfers,
    HomeWidgetGateway? homeWidgets,
    StepsGateway? steps,
    ReminderSoundGateway? sounds,
    WaterWidgetGateway? waterWidgets,
    HealthWidgetGateway? healthWidgets,
  })  : scheduler = scheduler ?? LocalNotificationScheduler(),
        transfers = transfers ?? DeviceFileTransferGateway(),
        homeWidgets = homeWidgets ?? DeviceHomeWidgetGateway(),
        steps = steps ?? DeviceStepsGateway(),
        sounds = sounds ?? DeviceReminderSoundGateway(),
        waterWidgets = waterWidgets ?? DeviceWaterWidgetGateway(),
        healthWidgets = healthWidgets ?? DeviceHealthWidgetGateway();

  final AppDatabase database;
  final SettingsService settings;
  final ImageStorageService images;
  final NotificationScheduler scheduler;
  final FileTransferGateway transfers;
  final HomeWidgetGateway homeWidgets;
  final StepsGateway steps;
  final ReminderSoundGateway sounds;
  final WaterWidgetGateway waterWidgets;
  final HealthWidgetGateway healthWidgets;

  @override
  void dependencies() {
    Get.put<AppDatabase>(database, permanent: true);
    Get.put<SettingsService>(settings, permanent: true);
    Get.put<ImageStorageService>(images, permanent: true);
    Get.put<DataChangeNotifier>(DataChangeNotifier(), permanent: true);
    registerRepositories();
    Get.lazyPut<MaintenanceService>(
      () => MaintenanceService(Get.find<FoodEntryRepository>(), Get.find<ImageStorageService>()),
      fenix: true,
    );
    registerReminderService(scheduler);
    Get.put<ReminderSoundGateway>(sounds, permanent: true);
    registerTransferServices(transfers);
    registerHomeWidgetService(homeWidgets);
    registerWaterWidgetService(waterWidgets);
    registerHealthWidgetService(healthWidgets);
    registerStepsService(steps);
  }

  static void registerStepsService(StepsGateway gateway, {DateTime Function()? clock}) {
    Get.put<StepsGateway>(gateway, permanent: true);
    Get.lazyPut<StepsService>(
      () => StepsService(
        repository: Get.find<StepsRepository>(),
        gateway: Get.find<StepsGateway>(),
        settingsService: Get.find<SettingsService>(),
        notifier: Get.find<DataChangeNotifier>(),
        clock: clock,
      ),
      fenix: true,
    );
  }

  static void registerWaterWidgetService(WaterWidgetGateway gateway, {DateTime Function()? clock}) {
    Get.put<WaterWidgetGateway>(gateway, permanent: true);
    Get.lazyPut<WaterWidgetService>(
      () => WaterWidgetService(
        water: Get.find<WaterRepository>(),
        appSettings: Get.find<AppSettingsRepository>(),
        settings: Get.find<SettingsService>(),
        notifier: Get.find<DataChangeNotifier>(),
        gateway: Get.find<WaterWidgetGateway>(),
        clock: clock,
      ),
      fenix: true,
    );
  }

  static void registerHealthWidgetService(HealthWidgetGateway gateway) {
    Get.put<HealthWidgetGateway>(gateway, permanent: true);
    Get.lazyPut<HealthWidgetService>(
      () => HealthWidgetService(
        fasting: Get.find<FastingRepository>(),
        weight: Get.find<WeightRepository>(),
        profile: Get.find<ProfileRepository>(),
        appSettings: Get.find<AppSettingsRepository>(),
        settings: Get.find<SettingsService>(),
        notifier: Get.find<DataChangeNotifier>(),
        gateway: Get.find<HealthWidgetGateway>(),
        statistics: Get.find<StatisticsRepository>(),
      ),
      fenix: true,
    );
  }

  static void registerHomeWidgetService(HomeWidgetGateway gateway, {DateTime Function()? clock}) {
    Get.put<HomeWidgetGateway>(gateway, permanent: true);
    Get.lazyPut<HomeWidgetService>(
      () => HomeWidgetService(
        entries: Get.find<FoodEntryRepository>(),
        goals: Get.find<GoalRepository>(),
        settings: Get.find<SettingsService>(),
        notifier: Get.find<DataChangeNotifier>(),
        gateway: Get.find<HomeWidgetGateway>(),
        clock: clock,
      ),
      fenix: true,
    );
  }

  static void registerTransferServices(FileTransferGateway transfers, {DirectoryProvider? workDirectory}) {
    Get.put<FileTransferGateway>(transfers, permanent: true);
    Get.lazyPut<BackupService>(
      () => BackupService(
        database: Get.find<AppDatabase>(),
        images: Get.find<ImageStorageService>(),
        settings: Get.find<SettingsService>(),
        notifier: Get.find<DataChangeNotifier>(),
        workDirectory: workDirectory,
      ),
      fenix: true,
    );
    Get.lazyPut<CsvExportService>(
      () => CsvExportService(Get.find<AppDatabase>(), workDirectory: workDirectory),
      fenix: true,
    );
  }

  static void registerReminderService(NotificationScheduler scheduler, {DateTime Function()? clock}) {
    Get.put<NotificationScheduler>(scheduler, permanent: true);
    Get.lazyPut<ReminderService>(
      () => ReminderService(
        reminders: Get.find<ReminderRepository>(),
        scheduler: Get.find<NotificationScheduler>(),
        notifier: Get.find<DataChangeNotifier>(),
        opener: ReminderNavigation.open,
        clock: clock,
      ),
      fenix: true,
    );
    Get.lazyPut<StreakReminderService>(
      () => StreakReminderService(
        settings: Get.find<AppSettingsRepository>(),
        statistics: Get.find<StatisticsRepository>(),
        scheduler: Get.find<NotificationScheduler>(),
        reminders: Get.find<ReminderService>(),
        notifier: Get.find<DataChangeNotifier>(),
        clock: clock,
      ),
      fenix: true,
    );
  }

  static void registerRepositories() {
    AppDatabase database() => Get.find<AppDatabase>();
    DataChangeNotifier notifier() => Get.find<DataChangeNotifier>();
    Get.lazyPut<CategoryRepository>(() => CategoryRepository(database(), notifier()), fenix: true);
    Get.lazyPut<FoodEntryRepository>(() => FoodEntryRepository(database(), notifier()), fenix: true);
    Get.lazyPut<FoodTemplateRepository>(() => FoodTemplateRepository(database(), notifier()), fenix: true);
    Get.lazyPut<GoalRepository>(() => GoalRepository(database(), notifier()), fenix: true);
    Get.lazyPut<WaterRepository>(() => WaterRepository(database(), notifier()), fenix: true);
    Get.lazyPut<StepsRepository>(() => StepsRepository(database(), notifier()), fenix: true);
    Get.lazyPut<MealPlanRepository>(() => MealPlanRepository(database(), notifier()), fenix: true);
    Get.lazyPut<WeightRepository>(() => WeightRepository(database(), notifier()), fenix: true);
    Get.lazyPut<ProfileRepository>(() => ProfileRepository(database(), notifier()), fenix: true);
    Get.lazyPut<MeasurementRepository>(() => MeasurementRepository(database(), notifier()), fenix: true);
    Get.lazyPut<AppSettingsRepository>(() => AppSettingsRepository(database(), notifier()), fenix: true);
    Get.lazyPut<JournalRepository>(() => JournalRepository(database(), notifier()), fenix: true);
    Get.lazyPut<FastingRepository>(() => FastingRepository(database(), notifier()), fenix: true);
    Get.lazyPut<ShoppingRepository>(() => ShoppingRepository(database(), notifier()), fenix: true);
    Get.lazyPut<StatisticsRepository>(() => StatisticsRepository(database()), fenix: true);
    Get.lazyPut<ReminderRepository>(() => ReminderRepository(database(), notifier()), fenix: true);
    Get.lazyPut<WeeklyReportRepository>(
      () => WeeklyReportRepository(
        statistics: Get.find<StatisticsRepository>(),
        goals: Get.find<GoalRepository>(),
        water: Get.find<WaterRepository>(),
        steps: Get.find<StepsRepository>(),
        weight: Get.find<WeightRepository>(),
        profile: Get.find<ProfileRepository>(),
        measurements: Get.find<MeasurementRepository>(),
        fasting: Get.find<FastingRepository>(),
        journal: Get.find<JournalRepository>(),
        plans: Get.find<MealPlanRepository>(),
        settings: Get.find<AppSettingsRepository>(),
      ),
      fenix: true,
    );
    Get.lazyPut<AchievementRepository>(
      () => AchievementRepository(
        statistics: Get.find<StatisticsRepository>(),
        goals: Get.find<GoalRepository>(),
        water: Get.find<WaterRepository>(),
        steps: Get.find<StepsRepository>(),
        weight: Get.find<WeightRepository>(),
        fasting: Get.find<FastingRepository>(),
        journal: Get.find<JournalRepository>(),
        settings: Get.find<AppSettingsRepository>(),
      ),
      fenix: true,
    );
  }
}
