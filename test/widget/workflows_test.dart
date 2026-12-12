import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import '../../integration_test/workflows.dart';
import '../helpers/test_app.dart';
import '../helpers/test_environment.dart';

void main() {
  setUp(resetGetX);
  tearDown(Get.reset);

  for (final MapEntry(key: name, value: workflow) in workflows.entries) {
    testWidgets(name, (tester) async {
      final environment = await TestEnvironment.create();
      environment.waterClock = DateTime.now;
      environment.healthClock = DateTime.now;
      await environment.pumpApp(tester);
      await workflow(WorkflowDriver(tester));
      expect(tester.takeException(), isNull);
    });
  }
}
