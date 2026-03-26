import 'dart:ui';
import 'package:flutter/material.dart';

class GlassBottomSheet extends StatelessWidget {
  final Widget child;
  final double? height;

  const GlassBottomSheet({super.key, required this.child, this.height});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24), topRight: Radius.circular(24)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          height: height,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color(0xFF101014)
                .withValues(alpha: 0.85), // Darker glass for modal
            borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(24), topRight: Radius.circular(24)),
            border: const Border(
              top: BorderSide(color: Colors.white12, width: 1),
              left: BorderSide(color: Colors.white10, width: 0.5),
              right: BorderSide(color: Colors.white10, width: 0.5),
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}
