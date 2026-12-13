import 'dart:io';

import 'package:home_widget/home_widget.dart';

abstract class HomeWidgetGateway {
  bool get isSupported;

  Future<void> save(Map<String, String> data);

  Future<void> refresh();

  Future<void> scheduleRefreshes(List<DateTime> times);
}

class DeviceHomeWidgetGateway implements HomeWidgetGateway {
  static const String providerName = 'com.example.food_tracker.NutritionWidgetProvider';

  @override
  bool get isSupported => Platform.isAndroid;

  @override
  Future<void> save(Map<String, String> data) async {
    await Future.wait([
      for (final entry in data.entries) HomeWidget.saveWidgetData<String>(entry.key, entry.value),
    ]);
  }

  @override
  Future<void> refresh() => HomeWidget.updateWidget(qualifiedAndroidName: providerName);

  @override
  Future<void> scheduleRefreshes(List<DateTime> times) =>
      HomeWidget.scheduleWidgetUpdates(times, qualifiedAndroidName: providerName);
}
