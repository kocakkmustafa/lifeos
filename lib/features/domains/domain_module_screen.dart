import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/widgets/dashboard_placeholder.dart';

// @dashboard_contract: read-only

const Map<String, String> _trTitle = {
  'Courses': 'Kurslar',
  'Books': 'Kitaplar',
  'Habits': 'Alışkanlıklar',
  'Goals': 'Hedefler',
  'Daily Summary': 'Günlük Özet',
  'Education': 'Eğitim',
  'Health': 'Sağlık',
  'Finance': 'Finans',
  'Life': 'Yaşam',
};

class DomainModuleScreen extends ConsumerWidget {
  const DomainModuleScreen({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = _trTitle[title] ?? title;
    return LifePageScaffold(
      topBar: LifeTopBar(leftLabel: tr, sync: SyncStatus.synced),
      child: DashboardPlaceholder(
        type: PlaceholderType.noLogsYet,
        moduleName: tr,
      ),
    );
  }
}
