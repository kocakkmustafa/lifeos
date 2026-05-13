import 'package:flutter/material.dart';

import 'package:lifeos/shared/design/tokens.dart';

/// `MarbleBackground` — Claude Design V2 alias.
///
/// Was an animated orb / blur background. Now a flat warm-paper
/// surface. Class kept for compatibility with screens that still
/// wrap their content in it.
class MarbleBackground extends StatelessWidget {
  final Widget? child;

  const MarbleBackground({super.key, this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: LifeTokens.bgPrimary,
      child: child,
    );
  }
}
