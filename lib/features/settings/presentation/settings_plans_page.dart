import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/domain/models/global/tracker_definition.dart';

class SettingsPlansPage extends StatelessWidget {
  const SettingsPlansPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Plans & Goals')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          _ModuleCard(
              module: AppModule.health, title: 'Health', icon: Icons.favorite),
          _ModuleCard(
              module: AppModule.finance,
              title: 'Finance',
              icon: Icons.attach_money),
          _ModuleCard(
              module: AppModule.education,
              title: 'Education',
              icon: Icons.school),
          _ModuleCard(
              module: AppModule.life, title: 'Life Center', icon: Icons.star),
        ],
      ),
    );
  }
}

class _ModuleCard extends StatelessWidget {
  final AppModule module;
  final String title;
  final IconData icon;

  const _ModuleCard(
      {required this.module, required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push('/settings/plans/${module.name}'),
      ),
    );
  }
}
