import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/ui/theme/app_theme.dart';
import 'package:lifeos/ui/theme/tokens.dart';
import 'package:lifeos/ui/theme/typography.dart';
import 'package:lifeos/ui/widgets/atoms/atoms.dart';

/// Persistent shell — top bar + bottom tab bar around the active route's body.
/// Wired to a [StatefulNavigationShell] from go_router so each tab keeps its
/// own navigation history.
class AppShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;
  const AppShell({super.key, required this.navigationShell});

  static const _destinations = [
    _NavItem(label: 'Bugün', icon: Icons.today_outlined, location: '/today'),
    _NavItem(
        label: 'Alanlar', icon: Icons.dashboard_outlined, location: '/home'),
    _NavItem(
        label: 'İçgörü',
        icon: Icons.insights_outlined,
        location: '/analytics'),
    _NavItem(
        label: 'Ben',
        icon: Icons.person_outline,
        location: '/settings'),
  ];

  void _onTap(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: t.bgPrimary,
          border: Border(top: BorderSide(color: t.line)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 62,
            child: Row(
              children: List.generate(_destinations.length, (i) {
                final d = _destinations[i];
                final active = i == navigationShell.currentIndex;
                return Expanded(
                  child: InkWell(
                    onTap: () => _onTap(i),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          d.icon,
                          size: 22,
                          color: active ? t.inkPrimary : t.inkTertiary,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          d.label,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight:
                                active ? FontWeight.w600 : FontWeight.w400,
                            color: active ? t.inkPrimary : t.inkTertiary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  final String label;
  final IconData icon;
  final String location;
  const _NavItem({required this.label, required this.icon, required this.location});
}

// ─── Top bar ─────────────────────────────────────────────────────────────────
/// Sticky page header used inside any V2 screen body. Sliver-friendly.
/// Left: serif title + optional breadcrumb above. Right: sync badge + actions.
class TopBar extends StatelessWidget {
  final String title;
  final String? breadcrumb; // "Sağlık · Antrenman"
  final SyncState sync;
  final List<Widget> actions;

  const TopBar({
    super.key,
    required this.title,
    this.breadcrumb,
    this.sync = SyncState.synced,
    this.actions = const [],
  });

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return SafeArea(
      bottom: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(
            AppSpace.s5, AppSpace.s3, AppSpace.s5, AppSpace.s3),
        decoration: BoxDecoration(
          color: t.bgPrimary,
          border: Border(bottom: BorderSide(color: t.line)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (breadcrumb != null && breadcrumb!.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 2),
                      child: Text(
                        breadcrumb!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.label(color: t.inkTertiary),
                      ),
                    ),
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ],
              ),
            ),
            SyncBadge(state: sync),
            ...actions.map(
                (w) => Padding(padding: const EdgeInsets.only(left: AppSpace.s3), child: w)),
          ],
        ),
      ),
    );
  }
}
