import 'package:flutter/material.dart';

import '../domain_dashboard_screen.dart';

class LifeScreen extends StatelessWidget {
  const LifeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DomainDashboardScreen(
      title: 'Life',
      accent: Colors.purple,
      locked: true,
      modules: const [
        DomainModuleItem(
          title: 'Journal/Notes',
          route: '/life/journal',
          icon: Icons.edit_note,
          locked: true,
        ),
        DomainModuleItem(
          title: 'Daily Summary',
          route: '/life/daily-summary',
          icon: Icons.view_day_outlined,
          locked: true,
        ),
      ],
    );
  }
}
