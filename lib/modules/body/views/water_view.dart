import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_spacing.dart';
import 'widgets/water_history_card.dart';
import 'widgets/water_today_card.dart';

class WaterView extends StatelessWidget {
  const WaterView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('water_title'.tr)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: const [
          WaterTodayCard(),
          SizedBox(height: AppSpacing.lg),
          WaterHistoryCard(),
        ],
      ),
    );
  }
}
