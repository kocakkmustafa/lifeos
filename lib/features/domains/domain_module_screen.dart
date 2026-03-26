import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/shared/widgets/dashboard_placeholder.dart';

// @dashboard_contract: read-only

class DomainModuleScreen extends ConsumerWidget {
  const DomainModuleScreen({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: DashboardPlaceholder(
        type: PlaceholderType.noLogsYet,
        moduleName: title,
      ),
    );
  }
}
