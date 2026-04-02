import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';

class ExpandableDashboardWidget extends StatefulWidget {
  final String title;
  final Widget collapsedChild;
  final Widget expandedChild;
  final IconData icon;
  final Color? color;
  final bool initialExpanded;
  final VoidCallback? onAddPressed;

  const ExpandableDashboardWidget({
    super.key,
    required this.title,
    required this.collapsedChild,
    required this.expandedChild,
    required this.icon,
    this.color,
    this.initialExpanded = false,
    this.onAddPressed,
  });

  @override
  State<ExpandableDashboardWidget> createState() =>
      _ExpandableDashboardWidgetState();
}

class _ExpandableDashboardWidgetState extends State<ExpandableDashboardWidget>
    with SingleTickerProviderStateMixin {
  late bool _isExpanded;

  @override
  void initState() {
    super.initState();
    _isExpanded = widget.initialExpanded;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = widget.color ?? GlassTheme.primary;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      decoration: GlassTheme.cardDecoration(
        radius: 16,
        border: _isExpanded
            ? color.withValues(alpha: 0.5)
            : GlassTheme.cardBorder,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              InkWell(
                onTap: () {
                  setState(() {
                    _isExpanded = !_isExpanded;
                  });
                },
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(16)),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(widget.icon, color: color, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          widget.title,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: GlassTheme.textPrimary,
                          ),
                        ),
                      ),
                      if (widget.onAddPressed != null && _isExpanded)
                        IconButton(
                          icon: const Icon(Icons.add,
                              size: 20, color: GlassTheme.textPrimary),
                          onPressed: widget.onAddPressed,
                          tooltip: 'Add new',
                        ),
                      Icon(
                        _isExpanded
                            ? Icons.keyboard_arrow_up
                            : Icons.keyboard_arrow_down,
                        color: GlassTheme.textTertiary,
                      ),
                    ],
                  ),
                ),
              ),

              const Divider(height: 1, color: GlassTheme.cardBorder),

              // Content
              AnimatedCrossFade(
                firstChild: Padding(
                  padding: const EdgeInsets.all(16),
                  child: widget.collapsedChild,
                ),
                secondChild: Padding(
                  padding: const EdgeInsets.all(16),
                  child: widget.expandedChild,
                ),
                crossFadeState: _isExpanded
                    ? CrossFadeState.showSecond
                    : CrossFadeState.showFirst,
                duration: const Duration(milliseconds: 300),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
