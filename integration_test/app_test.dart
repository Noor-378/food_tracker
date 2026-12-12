import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/app/core/database/app_database.dart';
import 'package:food_tracker/app/core/services/app_initializer.dart';
import 'package:food_tracker/app/food_tracker_app.dart';
import 'package:get/get.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

import 'workflows.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  for (final MapEntry(key: name, value: workflow) in workflows.entries) {
    testWidgets(name, (tester) async {
      Get.reset();
      SharedPreferences.setMockInitialValues({});
      final directory = await Directory.systemTemp.createTemp('food_tracker_it_');
      final database = AppDatabase(NativeDatabase(File(p.join(directory.path, 'food_tracker.sqlite'))));
      addTearDown(() async {
        await database.close();
        Get.reset();
        await directory.delete(recursive: true);
      });
      final binding = await AppInitializer.initialize(database: database, documentsDirectory: directory);
      await tester.pumpWidget(FoodTrackerApp(initialBinding: binding));
      await tester.pumpAndSettle();
      await workflow(WorkflowDriver(tester));
    });
  }
}
