import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/education/domain/providers/education_dashboard_providers.dart';
import 'package:lifeos/features/education/domain/entities/education_badge.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';

class EducationBadgesCard extends ConsumerWidget {
  const EducationBadgesCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final badgesAsync = ref.watch(educationBadgesProvider);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: LifeTokens.bgInset,
        borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
        border: Border.all(color: LifeTokens.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.military_tech,
                  color: LifeTokens.warning, size: 18),
              const SizedBox(width: 8),
              Text(l10n.educationBadgesTitle,
                  style: LifeType.sectionLabel(context)),
            ],
          ),
          const SizedBox(height: 12),
          badgesAsync.when(
            loading: () => const Center(
                child: CircularProgressIndicator(
                    color: LifeTokens.accent)),
            error: (e, s) => Text(l10n.educationBadgesError(e.toString()),
                style: LifeType.body(context)
                    .copyWith(color: LifeTokens.danger)),
            data: (badges) {
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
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
    );
  }
}

class _BadgeItem extends StatelessWidget {
  final EducationBadge badge;

  const _BadgeItem({required this.badge});

  @override
  Widget build(BuildContext context) {
    final color = badge.isUnlocked ? badge.color : LifeTokens.inkTertiary;
    return Tooltip(
      message: '${badge.name}\n${badge.description}',
      triggerMode: TooltipTriggerMode.tap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: badge.isUnlocked
                  ? color.withValues(alpha: 0.12)
                  : LifeTokens.bgPrimary,
              border: Border.all(color: color, width: 1.5),
            ),
            child: Icon(badge.icon, color: color, size: 22),
          ),
          const SizedBox(height: 8),
          Text(
            badge.name,
            style: LifeType.caption(context).copyWith(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: badge.isUnlocked
                  ? LifeTokens.inkPrimary
                  : LifeTokens.inkTertiary,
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
