import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

Future<void> applyAppLocale(Locale locale) async {
  Get.locale = locale;
  Get.appUpdate();
  final root = WidgetsBinding.instance.rootElement;
  if (root == null) return;
  void markForRebuild(Element element) {
    element.markNeedsBuild();
    element.visitChildren(markForRebuild);
  }

  root.visitChildren(markForRebuild);
}
