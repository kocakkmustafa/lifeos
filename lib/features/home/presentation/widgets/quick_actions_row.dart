import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';
import 'package:lifeos/shared/widgets/quick_add_sheet.dart';

/// Horizontal row of quick action buttons.
class QuickActionsRow extends StatelessWidget {
  const QuickActionsRow({super.key});

  static const _actions = [
    _QuickAction(
      icon: Icons.add_rounded,
      label: 'Quick Add',
      route: '_quick_add_sheet',
      color: GlassTheme.primary,
    ),
    _QuickAction(
      icon: Icons.edit_note_rounded,
      label: 'Journal',
      route: '/journal',
      color: GlassTheme.lifeColor,
    ),
    _QuickAction(
      icon: Icons.search_rounded,
      label: 'Search',
      route: '/search',
      color: GlassTheme.educationColor,
    ),
    _QuickAction(
      icon: Icons.auto_awesome_rounded,
      label: 'AI Chat',
      route: '/ai-chat',
      color: GlassTheme.financeColor,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: _actions
          .map((action) => Flexible(
            child: _QuickActionButton(action: action),
          ))
          .toList(),
    );
  }
}

class _QuickAction {
  final IconData icon;
  final String label;
  final String route;
  final Color color;

  const _QuickAction({
    required this.icon,
    required this.label,
    required this.route,
    required this.color,
  });
}

class _QuickActionButton extends StatelessWidget {
  final _QuickAction action;

  const _QuickActionButton({required this.action});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (action.route == '_quick_add_sheet') {
          QuickAddSheet.show(context);
        } else {
          context.push(action.route);
        }
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: action.color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: action.color.withValues(alpha: 0.2),
                width: 1,
              ),
            ),
            child: Icon(
              action.icon,
              color: action.color,
              size: 22,
            ),
          ),
          const SizedBox(height: 6),
          SizedBox(
            width: 60,
            child: Text(
              action.label,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: GlassTheme.textTertiary,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
