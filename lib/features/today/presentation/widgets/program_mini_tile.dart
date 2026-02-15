import 'dart:ui';
import 'package:flutter/material.dart';
import '../../data/models/plan_models.dart';

/// A compact glass tile used in the "Body View" row on the Health card.
/// Shows program name, tap hint, progress ring, and a unique icon.
class ProgramMiniTile extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color accentColor;
  final ProgramProgress progress;
  final VoidCallback onTap;

  const ProgramMiniTile({
    super.key,
    required this.label,
    required this.icon,
    required this.accentColor,
    required this.progress,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: accentColor.withValues(alpha: 0.2),
                width: 1,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Progress ring + icon
                SizedBox(
                  width: 40,
                  height: 40,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CircularProgressIndicator(
                        value: progress.fraction,
                        backgroundColor: Colors.white10,
                        color: accentColor,
                        strokeWidth: 3,
                      ),
                      Icon(
                        progress.isComplete ? Icons.check : icon,
                        color: progress.isComplete
                            ? accentColor
                            : Colors.white54,
                        size: 18,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  progress.total > 0
                      ? '${progress.completed}/${progress.total}  ${progress.percent}%'
                      : 'Rest',
                  style: TextStyle(
                    color: accentColor.withValues(alpha: 0.8),
                    fontSize: 9,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Tap to View',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.3),
                    fontSize: 8,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
