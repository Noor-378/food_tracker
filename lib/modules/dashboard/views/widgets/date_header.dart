import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/utils/app_formatters.dart';
import '../../../../app/core/utils/day_key.dart';
import '../../dashboard_controller.dart';

class DateHeader extends StatelessWidget {
  const DateHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<DashboardController>(
      id: DashboardController.headerId,
      builder: (controller) => Text(
        '${'dashboard_today'.tr} · ${AppFormatters.date(DayKey.toDate(controller.dayKey))}',
        style: Theme.of(context).textTheme.titleMedium,
      ),
    );
  }
}
