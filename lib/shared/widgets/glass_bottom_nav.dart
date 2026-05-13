import 'package:flutter/material.dart';

import 'package:lifeos/shared/design/tokens.dart';

/// `GlassBottomNav` — Claude Design V2 alias.
///
/// The legacy dark Night-Pulse nav was removed from AppShell, but the
/// class itself is kept as a thin Claude Design bottom bar so any
/// orphaned callers still compile and render warm-paper. Most call
/// sites should migrate to `LifeMainTabs` (text-only pill nav).
class GlassBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<GlassNavItem> items;

  const GlassBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        top: 8,
        bottom: MediaQuery.of(context).padding.bottom + 4,
      ),
      decoration: const BoxDecoration(
        color: LifeTokens.bgPrimary,
        border: Border(top: BorderSide(color: LifeTokens.line)),
      ),
      child: Row(
        children: List.generate(items.length, (i) {
          final on = i == currentIndex;
          return Expanded(
            child: InkWell(
              onTap: () => onTap(i),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Center(
                  child: Text(
                    items[i].label,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: on ? FontWeight.w600 : FontWeight.w400,
                      color: on
                          ? LifeTokens.inkPrimary
                          : LifeTokens.inkTertiary,
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class GlassNavItem {
  final String label;
  final IconData icon; // ignored — Claude Design is text-only
  const GlassNavItem({required this.label, required this.icon});
}
