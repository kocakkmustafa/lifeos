import 'dart:ui';
import 'package:flutter/material.dart';

class PremiumLockWidget extends StatelessWidget {
  final Widget child;
  final bool isLocked;
  final VoidCallback? onUnlockTap;

  const PremiumLockWidget({
    super.key,
    required this.child,
    this.isLocked = true,
    this.onUnlockTap,
  });

  @override
  Widget build(BuildContext context) {
    if (!isLocked) return child;

    return Stack(
      children: [
        // Content (Blurred)
        ImageFiltered(
          imageFilter: ImageFilter.blur(sigmaX: 0, sigmaY: 0),
          child: IgnorePointer(
            ignoring: true,
            child: Opacity(
              opacity: 0.6,
              child: child,
            ),
          ),
        ),

        // Overlay Pattern (Optional, for premium feel)
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withValues(alpha: 0.1),
                  Colors.white.withValues(alpha: 0.0),
                ],
              ),
            ),
          ),
        ),

        // Lock CTA
        Positioned.fill(
          child: Center(
            child: GestureDetector(
              onTap: onUnlockTap,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(
                      color: const Color(0xFFB88A3E).withValues(alpha: 0.5), width: 1),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withValues(alpha: 0.3),
                        blurRadius: 10,
                        offset: const Offset(0, 4)),
                  ],
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.lock_outline, color: Color(0xFFB88A3E), size: 20),
                    SizedBox(width: 8),
                    Text(
                      'Upgrade to Unlock',
                      style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 13),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
