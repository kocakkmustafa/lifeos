import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AppBottomNavBar extends StatelessWidget {
  const AppBottomNavBar({super.key});

  static const _items = [
    _NavItem(label: 'Home', icon: Icons.home, route: '/home'),
    _NavItem(label: 'Today', icon: Icons.today, route: '/today'),
  ];

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    final index = _indexForLocation(location);

    return BottomNavigationBar(
      currentIndex: index,
      type: BottomNavigationBarType.fixed,
      onTap: (i) => context.go(_items[i].route),
      items: _items
          .map((item) => BottomNavigationBarItem(
                icon: Icon(item.icon),
                label: item.label,
              ))
          .toList(),
    );
  }

  int _indexForLocation(String location) {
    if (location.startsWith('/log/edit')) return _routeIndex('/today');
    for (final item in _items) {
      if (location == item.route || location.startsWith('${item.route}/')) {
        return _routeIndex(item.route);
      }
    }
    return 0;
  }

  int _routeIndex(String route) => _items
      .indexWhere((item) => item.route == route)
      .clamp(0, _items.length - 1);
}

class _NavItem {
  final String label;
  final IconData icon;
  final String route;

  const _NavItem({
    required this.label,
    required this.icon,
    required this.route,
  });
}
