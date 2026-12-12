import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/core/widgets/trend_charts.dart';
import '../../statistics_controller.dart';

class RangeBar extends StatelessWidget {
  const RangeBar({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<StatisticsController>(
      id: StatisticsController.rangeId,
      builder: (controller) => RangeSelector(
        ranges: StatisticsController.ranges,
        selected: controller.range,
        onSelected: controller.setRange,
      ),
    );
  }
}
