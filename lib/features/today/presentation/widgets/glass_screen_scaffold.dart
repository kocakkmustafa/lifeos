import 'package:flutter/material.dart';

import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/shared/design/aurora_glass.dart';

/// `GlassScreenScaffold` — Claude Design V2 alias.
///
/// Was a dark glassmorphism scaffold with radial glow background.
/// Now a flat warm-paper page using `LifePageScaffold`. Class signature
/// preserved for backward compatibility with ~12 callers (Health front
/// screens, etc.).
class GlassScreenScaffold extends StatelessWidget {
  final String title;
  final Widget child;
  final List<Widget>? actions;

  const GlassScreenScaffold({
    super.key,
    required this.title,
    required this.child,
    this.actions,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LifePalette.of(context).bgPrimary,
      appBar: AppBar(
        backgroundColor: LifePalette.of(context).bgPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          icon: Icon(
            Icons.chevron_left,
            color: LifePalette.of(context).inkPrimary,
            size: 22,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(title, style: LifeType.h2(context).copyWith(fontSize: 17)),
        centerTitle: true,
        actions: actions,
        shape: Border(bottom: BorderSide(color: LifePalette.of(context).line)),
      ),
      body: AuroraBackdrop(child: SafeArea(child: child)),
    );
  }
}

/// `GlassSection` — Claude Design V2 alias.
///
/// Flat bg-elevated container with hairline border.
class GlassSection extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const GlassSection({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) {
    return LifeGlass(padding: padding, child: child);
  }
}

/// `HowComputedSection` — Claude Design V2 explainer block.
class HowComputedSection extends StatefulWidget {
  final String explanation;

  const HowComputedSection({super.key, required this.explanation});

  @override
  State<HowComputedSection> createState() => _HowComputedSectionState();
}

class _HowComputedSectionState extends State<HowComputedSection> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return GlassSection(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            button: true,
            expanded: _expanded,
            child: GestureDetector(
              onTap: () => setState(() => _expanded = !_expanded),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      AppLocalizations.of(context)!.todayHowComputedHeader,
                      style: LifeType.sectionLabel(
                        context,
                      ).copyWith(color: LifePalette.of(context).accent),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Icon(
                    _expanded ? Icons.expand_less : Icons.expand_more,
                    color: LifePalette.of(context).accent,
                    size: 18,
                  ),
                ],
              ),
            ),
          ),
          if (_expanded) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: LifePalette.of(context).bgInset,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                widget.explanation,
                style: LifeType.body(context).copyWith(
                  fontSize: 12,
                  color: LifePalette.of(context).inkSecondary,
                  height: 1.5,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
