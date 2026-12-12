import 'package:flutter/material.dart';

import '../../../../app/theme/app_spacing.dart';
import 'entry_form.dart';
import 'journal_date_bar.dart';

class EntryTab extends StatelessWidget {
  const EntryTab({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      key: const ValueKey('journal_entry_list'),
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.xl),
      children: const [JournalDateBar(), SizedBox(height: AppSpacing.md), EntryForm()],
    );
  }
}
