import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/education/domain/providers/education_dashboard_providers.dart';
import 'package:lifeos/features/education/domain/entities/education_badge.dart';

class EducationBadgesCard extends ConsumerWidget {
  const EducationBadgesCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final badgesAsync = ref.watch(educationBadgesProvider);

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Row(
              children: [
                Icon(Icons.military_tech, color: Color(0xFFB88A3E), size: 28),
                SizedBox(width: 8),
                Text(
                  "Achievements",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1F1E1B),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            badgesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, s) =>
                  Text("Error: $e", style: const TextStyle(color: Color(0xFFA84A3A))),
              data: (badges) {
                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 0.8,
                  ),
                  itemCount: badges.length,
                  itemBuilder: (context, index) {
                    final badge = badges[index];
                    return _BadgeItem(badge: badge);
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _BadgeItem extends StatelessWidget {
  final EducationBadge badge;

  const _BadgeItem({required this.badge});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: "${badge.name}\n${badge.description}",
      triggerMode: TooltipTriggerMode.tap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: badge.isUnlocked
                  ? badge.color.withValues(alpha: 0.1)
                  : Color(0xFF8A887F),
              border: Border.all(
                color: badge.isUnlocked ? badge.color : Color(0xFF8A887F),
                width: 2,
              ),
            ),
            child: Icon(
              badge.icon,
              color: badge.isUnlocked ? badge.color : Color(0xFF8A887F),
              size: 24,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            badge.name,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: badge.isUnlocked ? Color(0xFF1F1E1B) : Color(0xFF8A887F),
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
