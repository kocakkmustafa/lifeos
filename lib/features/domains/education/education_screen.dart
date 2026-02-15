import 'package:flutter/material.dart';

import '../domain_dashboard_screen.dart';

class EducationScreen extends StatelessWidget {
  const EducationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DomainDashboardScreen(
      title: 'Education',
      accent: Colors.deepOrange,
      locked: true,
      modules: const [
        DomainModuleItem(
          title: 'Courses',
          route: '/education/courses',
          icon: Icons.play_circle_outline,
          locked: true,
        ),
        DomainModuleItem(
          title: 'Books',
          route: '/education/books',
          icon: Icons.menu_book_outlined,
          locked: true,
        ),
        DomainModuleItem(
          title: 'Habits',
          route: '/education/habits',
          icon: Icons.check_circle_outline,
          locked: true,
        ),
        DomainModuleItem(
          title: 'Goals',
          route: '/education/goals',
          icon: Icons.flag_outlined,
          locked: true,
        ),
      ],
    );
  }
}
