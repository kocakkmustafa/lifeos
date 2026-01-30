import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/services/category_providers.dart';
import '../common/back_fab.dart';
import '../common/bottom_nav_bar.dart';

class FinanceScreen extends ConsumerWidget {
  const FinanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final builtIn = ref.watch(builtInCategoryMapProvider);
    final financeId = builtIn['finance'];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Finance'),
        leading: Navigator.of(context).canPop()
            ? BackButton(onPressed: () => Navigator.of(context).maybePop())
            : null,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              title: const Text('Open Finance Category'),
              subtitle: const Text('Manage entries for Finance'),
              trailing: const Icon(Icons.chevron_right),
              onTap: financeId == null
                  ? null
                  : () => context.push('/categories/$financeId'),
            ),
          ),
        ],
      ),
      bottomNavigationBar: const AppBottomNavBar(),
      floatingActionButton: const AppBackFab(),
      floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
    );
  }
}
