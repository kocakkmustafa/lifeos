import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/paywall/paywall_sheet.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            const _DrawerHeader(),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  _navTile(
                    context,
                    title: 'Home',
                    icon: Icons.home_outlined,
                    route: '/home',
                  ),
                  const Divider(),
                  _sectionTitle('Domains'),
                  _domainSection(
                    context,
                    title: 'Health',
                    icon: Icons.favorite_outline,
                    locked: false,
                    items: [
                      _DomainItem('Dashboard', '/health'),
                      _DomainItem('Workout', '/health/workout'),
                      _DomainItem('Nutrition', '/health/nutrition'),
                      _DomainItem('Water/Drinks', '/health/water'),
                    ],
                  ),
                  _domainSection(
                    context,
                    title: 'Finance',
                    icon: Icons.account_balance_wallet_outlined,
                    locked: false,
                    items: [
                      _DomainItem('Portfolio', '/finance/portfolio'),
                      _DomainItem('Income/Expense', '/finance/income'),
                      _DomainItem('Assets', '/finance/assets'),
                      _DomainItem('News', '/finance/news'),
                    ],
                  ),
                  _domainSection(
                    context,
                    title: 'Education',
                    icon: Icons.school_outlined,
                    locked: false,
                    items: [
                      _DomainItem('Dashboard', '/education'),
                      _DomainItem('Courses', '/education/courses'),
                      _DomainItem('Books', '/education/books'),
                      _DomainItem('Habits', '/education/habits'),
                      _DomainItem('Goals', '/education/goals'),
                    ],
                  ),
                  _domainSection(
                    context,
                    title: 'Life',
                    icon: Icons.self_improvement_outlined,
                    locked: false,
                    items: [
                      _DomainItem('Dashboard', '/life'),
                      _DomainItem('Journal/Notes', '/life/journal'),
                      _DomainItem('Daily Summary', '/life/daily-summary'),
                      _DomainItem('Insights', '/life/insights'),
                      _DomainItem('Archive', '/archive'),
                    ],
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            _navTile(
              context,
              title: 'User Identity',
              icon: Icons.person_outline,
              route: '/settings/identity',
              isBottom: true,
            ),
            _navTile(
              context,
              title: 'Settings',
              icon: Icons.settings_outlined,
              route: '/settings',
              isBottom: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Text(
        text,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
    );
  }

  Widget _domainSection(
    BuildContext context, {
    required String title,
    required IconData icon,
    required bool locked,
    required List<_DomainItem> items,
  }) {
    return ExpansionTile(
      leading: Icon(icon),
      title: Row(
        children: [
          Text(title),
          if (locked) ...[
            const SizedBox(width: 6),
            _lockBadge(),
          ],
        ],
      ),
      children: items.map((item) {
        return ListTile(
          title: Text(item.title),
          trailing: item.locked ? const Icon(Icons.lock_outline, size: 18) : null,
          onTap: () {
            Navigator.pop(context);
            if (locked || item.locked) {
              showPaywallSheet(context, domain: title);
              return;
            }
            context.go(item.route);
          },
        );
      }).toList(),
    );
  }

  Widget _navTile(
    BuildContext context, {
    required String title,
    required IconData icon,
    required String route,
    bool isBottom = false,
  }) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      onTap: () {
        Navigator.pop(context);
        context.go(route);
      },
    );
  }

  Widget _lockBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Text(
        'Premium',
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _DrawerHeader extends StatelessWidget {
  const _DrawerHeader();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
      width: double.infinity,
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'LifeOS',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          ),
          SizedBox(height: 4),
          Text('Domains & Modules'),
        ],
      ),
    );
  }
}

class _DomainItem {
  final String title;
  final String route;
  final bool locked;

  const _DomainItem(this.title, this.route, {this.locked = false});
}
