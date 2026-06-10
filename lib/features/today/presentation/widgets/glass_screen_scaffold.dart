import 'package:flutter/material.dart';

import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';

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
      backgroundColor: LifeTokens.bgPrimary,
      appBar: AppBar(
        backgroundColor: LifeTokens.bgPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.chevron_left,
              color: LifeTokens.inkPrimary, size: 22),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          title,
          style: LifeType.h2(context).copyWith(fontSize: 17),
        ),
        centerTitle: true,
        actions: actions,
        shape: const Border(
          bottom: BorderSide(color: LifeTokens.line),
        ),
      ),
      body: SafeArea(child: child),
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
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: LifeTokens.bgElevated,
        borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
        border: Border.all(color: LifeTokens.line),
      ),
      child: child,
    );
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
          GestureDetector(
            onTap: () => setState(() => _expanded = !_expanded),
            child: Row(
              children: [
                Text(
                  AppLocalizations.of(context)!.todayHowComputedHeader,
                  style: LifeType.sectionLabel(context).copyWith(
                    color: LifeTokens.accent,
                  ),
                ),
                const Spacer(),
                Icon(
                  _expanded ? Icons.expand_less : Icons.expand_more,
                  color: LifeTokens.accent,
                  size: 18,
                ),
              ],
            ),
          ),
          if (_expanded) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: LifeTokens.bgInset,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                widget.explanation,
                style: LifeType.body(context).copyWith(
                  fontSize: 12,
                  color: LifeTokens.inkSecondary,
                  height: 1.5,
                  fontFamily: 'monospace',
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
