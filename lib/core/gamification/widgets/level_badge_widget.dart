import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/gamification/gamification_provider.dart';

/// A circular badge that displays the user's current gamification level.
///
/// The colour tier changes based on level:
///   1-5   Bronze
///   6-10  Silver
///   11-20 Gold
///   21+   Diamond
class LevelBadgeWidget extends ConsumerWidget {
  /// Outer diameter of the badge circle.
  final double size;

  const LevelBadgeWidget({super.key, this.size = 48});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(
      gamificationProvider.select((s) => s.profile),
    );

    final level = profile.level;
    final tierColors = _tierColors(level);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: tierColors,
        ),
        boxShadow: [
          BoxShadow(
            color: tierColors.first.withValues(alpha: 0.4),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Center(
        child: Text(
          '$level',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: size * 0.42,
            height: 1,
            shadows: const [
              Shadow(
                color: Color(0xFFECE9E2),
                blurRadius: 2,
                offset: Offset(0, 1),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Color> _tierColors(int level) {
    if (level >= 21) {
      // Diamond
      return const [Color(0xFFB9F2FF), Color(0xFF4FC3F7), Color(0xFF0288D1)];
    } else if (level >= 11) {
      // Gold
      return const [Color(0xFFFFD54F), Color(0xFFFFA000), Color(0xFFE65100)];
    } else if (level >= 6) {
      // Silver
      return const [Color(0xFFE0E0E0), Color(0xFF9E9E9E), Color(0xFF616161)];
    } else {
      // Bronze
      return const [Color(0xFFD7A86E), Color(0xFFB8763E), Color(0xFF8D5524)];
    }
  }
}
