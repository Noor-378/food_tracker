import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/modules/home/home_binding.dart';
import 'package:food_tracker/modules/home/home_controller.dart';
import 'package:food_tracker/modules/settings/settings_controller.dart';
import 'package:get/get.dart';

import '../helpers/test_app.dart';

void main() {
  setUp(resetGetX);
  tearDown(Get.reset);

  test('starts on the dashboard with only that tab visited', () {
    final controller = HomeController();
    expect(controller.currentIndex, 0);
    expect(controller.isVisited(0), isTrue);
    expect(controller.isVisited(3), isFalse);
  });

  test('selecting a tab updates state and notifies only the nav id', () {
    final controller = HomeController();
    var navUpdates = 0;
    controller.addListenerId(HomeController.navId, () => navUpdates++);

    controller.selectTab(2);

    expect(controller.currentIndex, 2);
    expect(controller.isVisited(2), isTrue);
    expect(navUpdates, 1);
  });

  test('ignores the current tab and out of range indexes', () {
    final controller = HomeController();
    var navUpdates = 0;
    controller.addListenerId(HomeController.navId, () => navUpdates++);

    controller.selectTab(0);
    controller.selectTab(-1);
    controller.selectTab(HomeController.tabCount);

    expect(controller.currentIndex, 0);
    expect(navUpdates, 0);
  });

  test('HomeBinding registers its controllers lazily', () async {
    Get.put(await createTestSettings());
    HomeBinding().dependencies();

    expect(Get.isRegistered<HomeController>(), isTrue);
    expect(Get.isRegistered<SettingsController>(), isTrue);
    expect(Get.isPrepared<HomeController>(), isTrue);
    expect(Get.find<HomeController>(), isA<HomeController>());
    expect(Get.isPrepared<HomeController>(), isFalse);
  });
}
