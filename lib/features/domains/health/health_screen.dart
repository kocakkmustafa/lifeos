import 'package:flutter/material.dart';

import '../domain_dashboard_screen.dart';

class HealthScreen extends StatelessWidget {
  const HealthScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DomainDashboardScreen(
      title: 'Health',
      accent: Colors.teal,
      locked: false,
      modules: const [
        DomainModuleItem(
          title: 'Workout',
          route: '/health/workout',
          icon: Icons.fitness_center,
        ),
        DomainModuleItem(
          title: 'Nutrition',
          route: '/health/nutrition',
          icon: Icons.restaurant,
        ),
        DomainModuleItem(
          title: 'Water/Drinks',
          route: '/health/water',
          icon: Icons.water_drop_outlined,
        ),
      ],
    );
  }
}
