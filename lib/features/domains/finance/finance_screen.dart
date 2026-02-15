import 'package:flutter/material.dart';

import '../domain_dashboard_screen.dart';

class FinanceScreen extends StatelessWidget {
  const FinanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DomainDashboardScreen(
      title: 'Finance',
      accent: Colors.indigo,
      locked: true,
      modules: const [
        DomainModuleItem(
          title: 'Portfolio',
          route: '/finance/portfolio',
          icon: Icons.pie_chart_outline,
          locked: true,
        ),
        DomainModuleItem(
          title: 'Income/Expense',
          route: '/finance/income',
          icon: Icons.swap_vert,
          locked: true,
        ),
        DomainModuleItem(
          title: 'Assets',
          route: '/finance/assets',
          icon: Icons.account_balance,
          locked: true,
        ),
        DomainModuleItem(
          title: 'News',
          route: '/finance/news',
          icon: Icons.newspaper_outlined,
          locked: true,
        ),
      ],
    );
  }
}
