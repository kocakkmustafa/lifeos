import 'package:flutter/material.dart';

import 'package:lifeos/shared/design/tokens.dart';

/// `GlassBottomSheet` — Claude Design V2 alias.
///
/// Was a dark backdrop-blur modal. Now a flat warm-paper bottom sheet.
class GlassBottomSheet extends StatelessWidget {
  final Widget child;
  final double? height;

  const GlassBottomSheet({super.key, required this.child, this.height});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: LifeTokens.bgPrimary,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),
      child: child,
    );
  }
}
