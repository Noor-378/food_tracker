import 'package:get/get.dart';

class HomeController extends GetxController {
  static const String navId = 'nav';
  static const int tabCount = 4;

  int currentIndex = 0;
  final Set<int> _visitedTabs = {0};

  bool isVisited(int index) => _visitedTabs.contains(index);

  void selectTab(int index) {
    if (index < 0 || index >= tabCount || index == currentIndex) return;
    currentIndex = index;
    _visitedTabs.add(index);
    update([navId]);
  }
}
