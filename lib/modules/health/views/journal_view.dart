import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/core/utils/health_format.dart';
import '../../../data/models/health.dart';
import '../journal_controller.dart';
import 'widgets/entry_tab.dart';
import 'widgets/trends_tab.dart';

class JournalView extends StatelessWidget {
  const JournalView({super.key});

  @override
  Widget build(BuildContext context) {
    Get.find<JournalController>();
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text('journal_title'.tr),
          bottom: TabBar(
            tabs: [
              Tab(key: const ValueKey('journal_tab_entry'), text: 'journal_tab_entry'.tr),
              Tab(key: const ValueKey('journal_tab_trends'), text: 'journal_tab_trends'.tr),
            ],
          ),
        ),
        body: const TabBarView(children: [EntryTab(), TrendsTab()]),
      ),
    );
  }

  static String metricValue(JournalEntry entry, JournalMetric metric) =>
      metric.isRating ? HealthFormat.rating(entry[metric]) : HealthFormat.sleep(entry[metric]);
}
