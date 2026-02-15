import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/drawer/app_drawer.dart';
import '../paywall/paywall_sheet.dart';

class DomainDashboardScreen extends StatelessWidget {
  const DomainDashboardScreen({
    super.key,
    required this.title,
    required this.accent,
    required this.modules,
    required this.locked,
  });

  final String title;
  final Color accent;
  final List<DomainModuleItem> modules;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(
        title: Text(title),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            '$title modules',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          ...modules.map((m) => _moduleCard(context, m)).toList(),
        ],
      ),
    );
  }

  Widget _moduleCard(BuildContext context, DomainModuleItem module) {
    final isLocked = locked || module.locked;
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: accent.withOpacity(0.15),
          child: Icon(module.icon, color: accent),
        ),
        title: Text(module.title),
        subtitle: isLocked ? const Text('Premium') : null,
        trailing: isLocked
            ? const Icon(Icons.lock_outline)
            : const Icon(Icons.chevron_right),
        onTap: () {
          if (isLocked) {
            showPaywallSheet(context, domain: title);
            return;
          }
          context.go(module.route);
        },
      ),
    );
  }
}

class DomainModuleItem {
  final String title;
  final String route;
  final IconData icon;
  final bool locked;

  const DomainModuleItem({
    required this.title,
    required this.route,
    required this.icon,
    this.locked = false,
  });
}
