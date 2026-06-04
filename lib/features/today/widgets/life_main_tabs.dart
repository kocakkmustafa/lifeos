import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';

/// Bottom 4-tab navigator used by every top-level Claude-Design screen
/// (`/today`, `/home`, `/weekly`, `/settings`). Text-only tabs, ink-primary
/// when active — the design system explicitly forbids decorative bottom
/// icons.
class LifeMainTabs extends StatelessWidget {
  final String activeId;
  const LifeMainTabs({super.key, required this.activeId});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return LifeBottomTabBar(
      selectedId: activeId,
      onChanged: (id) {
        switch (id) {
          case 'today':
            context.go('/today');
          case 'home':
            context.go('/home');
          case 'insights':
            context.go('/insights/cross-domain');
          case 'me':
            context.go('/settings');
        }
      },
      items: [
        BottomTabItem('today', l10n.todayTabToday),
        BottomTabItem('home', l10n.todayTabAreas),
        BottomTabItem('insights', l10n.todayTabInsights),
        BottomTabItem('me', l10n.todayTabMe),
      ],
    );
  }
}
