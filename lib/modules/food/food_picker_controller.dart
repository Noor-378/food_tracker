import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../app/core/constants/app_enums.dart';
import '../../app/core/services/app_logger.dart';
import '../../app/routes/app_routes.dart';
import '../../data/models/food_entry.dart';
import '../../data/models/food_template.dart';
import '../../data/repositories/food_entry_repository.dart';
import '../../data/repositories/food_template_repository.dart';
import 'food_form_args.dart';

enum FoodPickerTab { favorites, templates, recent }

class FoodPickerArgs {
  const FoodPickerArgs({this.dayKey, this.mealType});

  final int? dayKey;
  final MealType? mealType;
}

class FoodPickerController extends GetxController {
  FoodPickerController({
    required this.args,
    required this._entries,
    required this._templates,
    this.debounce = const Duration(milliseconds: 300),
  });

  static const String tabId = 'tab';
  static const String listId = 'list';

  final FoodPickerArgs args;
  final FoodEntryRepository _entries;
  final FoodTemplateRepository _templates;
  final Duration debounce;

  final TextEditingController searchController = TextEditingController();
  FoodPickerTab tab = FoodPickerTab.favorites;
  String query = '';
  bool isLoading = true;
  String? errorKey;
  List<FoodTemplate> templates = const [];
  List<FoodEntry> recentEntries = const [];
  Timer? _debounceTimer;
  int _loadGeneration = 0;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  void selectTab(FoodPickerTab value) {
    if (tab == value) return;
    tab = value;
    update([tabId]);
    load();
  }

  void onQueryChanged(String value) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(debounce, () {
      query = value;
      load();
    });
  }

  Future<void> load() async {
    final generation = ++_loadGeneration;
    isLoading = true;
    errorKey = null;
    update([listId]);
    try {
      if (tab == FoodPickerTab.recent) {
        final result = await _entries.recentDistinct(query: query);
        if (generation != _loadGeneration) return;
        recentEntries = result;
      } else {
        final result = await _templates.getTemplates(
          query: query,
          favoritesOnly: tab == FoodPickerTab.favorites,
        );
        if (generation != _loadGeneration) return;
        templates = result;
      }
    } catch (error, stackTrace) {
      AppLogger.error(source: 'FoodPickerController', function: 'load', error: error, stackTrace: stackTrace);
      if (generation == _loadGeneration) errorKey = 'error_database';
    } finally {
      if (generation == _loadGeneration) {
        isLoading = false;
        update([listId]);
      }
    }
  }

  void chooseTemplate(FoodTemplate template) => Get.offNamed(
        AppRoutes.foodForm,
        arguments: FoodFormArgs.entryFromTemplate(template.id!, dayKey: args.dayKey, mealType: args.mealType),
      );

  void choosePrevious(FoodEntry entry) => Get.offNamed(
        AppRoutes.foodForm,
        arguments: FoodFormArgs.entryFromPrevious(entry.id!, dayKey: args.dayKey, mealType: args.mealType),
      );

  void createNew() => Get.offNamed(
        AppRoutes.foodForm,
        arguments: FoodFormArgs.newEntry(dayKey: args.dayKey, mealType: args.mealType),
      );

  @override
  void onClose() {
    _debounceTimer?.cancel();
    searchController.dispose();
    super.onClose();
  }
}
