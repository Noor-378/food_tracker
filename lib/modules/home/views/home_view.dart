import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../dashboard/views/dashboard_view.dart';
import '../../food_diary/views/food_diary_view.dart';
import '../../settings/views/settings_view.dart';
import '../../statistics/views/statistics_view.dart';
import '../home_controller.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  static const List<Widget> _tabs = [
    DashboardView(),
    FoodDiaryView(),
    StatisticsView(),
    SettingsView(),
  ];

  @override
  Widget build(BuildContext context) {
    return GetBuilder<HomeController>(
      id: HomeController.navId,
      builder: (controller) {
        return Scaffold(
          body: Stack(
            children: [
              for (var index = 0; index < _tabs.length; index++)
                Offstage(
                  offstage: index != controller.currentIndex,
                  child: TickerMode(
                    enabled: index == controller.currentIndex,
                    child: controller.isVisited(index) ? _tabs[index] : const SizedBox.shrink(),
                  ),
                ),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: controller.currentIndex,
            onDestinationSelected: controller.selectTab,
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.dashboard_outlined),
                selectedIcon: const Icon(Icons.dashboard),
                label: 'nav_dashboard'.tr,
              ),
              NavigationDestination(
                icon: const Icon(Icons.menu_book_outlined),
                selectedIcon: const Icon(Icons.menu_book),
                label: 'nav_diary'.tr,
              ),
              NavigationDestination(
                icon: const Icon(Icons.insights_outlined),
                selectedIcon: const Icon(Icons.insights),
                label: 'nav_statistics'.tr,
              ),
              NavigationDestination(
                icon: const Icon(Icons.settings_outlined),
                selectedIcon: const Icon(Icons.settings),
                label: 'nav_settings'.tr,
              ),
            ],
          ),
        );
      },
    );
  }
}
