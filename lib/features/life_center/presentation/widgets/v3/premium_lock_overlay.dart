import 'package:flutter/material.dart';

class PremiumLockOverlay extends StatelessWidget {
  final bool isLocked;
  final Widget child;
  final VoidCallback? onUnlock;
  final String featureName;

  const PremiumLockOverlay({
    super.key,
    required this.isLocked,
    required this.child,
    this.onUnlock,
    this.featureName = 'Premium Feature',
  });

  @override
  Widget build(BuildContext context) {
    if (!isLocked) return child;

    return Stack(
      children: [
        // Blur/dim the child
        Opacity(
          opacity: 0.3,
          child: IgnorePointer(ignoring: true, child: child),
        ),
        
        // Lock UI
        Positioned.fill(
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              // subtle gradient or just transparent
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.workspace_premium, color: Colors.amberAccent, size: 32),
                const SizedBox(height: 12),
                Text(
                  'Unlock $featureName',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: onUnlock,
                  style: TextButton.styleFrom(
                    backgroundColor: Colors.white.withValues(alpha: 0.1),
                    foregroundColor: Colors.amberAccent,
                    side: BorderSide(color: Colors.amberAccent.withValues(alpha: 0.5)),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                  child: const Text('Get Premium'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
