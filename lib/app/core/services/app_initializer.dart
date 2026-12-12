import 'dart:io';

import 'package:intl/date_symbol_data_local.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../bindings/initial_binding.dart';
import '../database/app_database.dart';
import '../utils/app_formatters.dart';
import 'image_storage_service.dart';
import 'settings_service.dart';

abstract final class AppInitializer {
  static Future<InitialBinding> initialize({
    AppDatabase? database,
    Directory? documentsDirectory,
    ImagePickFunction? pickImage,
  }) async {
    final (preferences, _, directory) = await (
      SharedPreferences.getInstance(),
      initializeDateFormatting(),
      documentsDirectory == null ? getApplicationDocumentsDirectory() : Future.value(documentsDirectory),
    ).wait;
    final settings = SettingsService(preferences);
    AppFormatters.setLocale(settings.language.languageCode);
    return InitialBinding(
      database: database ?? AppDatabase.openDefault(),
      settings: settings,
      images: ImageStorageService(rootDirectory: directory, pick: pickImage),
    );
  }
}
