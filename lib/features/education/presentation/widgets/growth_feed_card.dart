import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:lifeos/features/education/domain/providers/education_dashboard_providers.dart';
import 'package:lifeos/features/education/domain/entities/growth_recommendation.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/l10n/app_localizations.dart';

class GrowthFeedCard extends ConsumerWidget {
  const GrowthFeedCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feedAsync = ref.watch(growthFeedProvider);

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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(AppLocalizations.of(context)!.educationGrowthFeedTitle,
                  style: LifeType.sectionLabel(context)),
              InkWell(
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                        content: Text(
                            AppLocalizations.of(context)!.educationGrowthFeedArchivePremium)),
                  );
                },
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(Icons.arrow_forward,
                      color: LifeTokens.inkSecondary, size: 16),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          feedAsync.when(
            loading: () => const Center(
                child: Padding(
                    padding: EdgeInsets.all(16),
                    child: CircularProgressIndicator(
                        color: LifeTokens.accent))),
            error: (e, s) => Text(AppLocalizations.of(context)!.educationGrowthFeedLoadError(e),
                style: LifeType.body(context)
                    .copyWith(color: LifeTokens.danger)),
            data: (feed) {
              if (feed.isEmpty) {
                return _buildEmptyState(context);
              }
              return Column(
                children: feed
                    .take(3)
                    .map((item) => _RecommendationItem(item: item))
                    .toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Center(
        child: Text(
          AppLocalizations.of(context)!.educationGrowthFeedEmptyState,
          textAlign: TextAlign.center,
          style:
              LifeType.caption(context).copyWith(color: LifeTokens.inkTertiary),
        ),
      ),
    );
  }
}

class _RecommendationItem extends StatelessWidget {
  final GrowthRecommendation item;

  const _RecommendationItem({required this.item});

  Future<void> _launchUrl() async {
    final uri = Uri.parse(item.url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: LifeTokens.bgPrimary,
        border: Border.all(color: LifeTokens.line),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          leading: _buildIcon(item.type),
          title: Text(
            item.title,
            style: LifeType.body(context).copyWith(
                fontSize: 14, fontWeight: FontWeight.w600),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Row(
              children: [
                _buildTag(context, item.reasonTag),
                const SizedBox(width: 8),
                Text(
                  '${item.estimatedMinutes} dk',
                  style: LifeType.numCaption(context),
                ),
              ],
            ),
          ),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Divider(color: LifeTokens.line, height: 12),
                  Text(item.description,
                      style: LifeType.caption(context)),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          AppLocalizations.of(context)!.educationGrowthFeedSource(item.sourceName),
                          style: LifeType.caption(context).copyWith(
                              fontStyle: FontStyle.italic,
                              color: LifeTokens.inkTertiary),
                        ),
                      ),
                      const SizedBox(width: 8),
                      LifeButton(
                        label: AppLocalizations.of(context)!.educationGrowthFeedReadNow,
                        style: LifeButtonStyle.accent,
                        onPressed: _launchUrl,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIcon(RecommendationType type) {
    IconData icon;
    Color color;
    switch (type) {
      case RecommendationType.article:
        icon = Icons.article;
        color = LifeTokens.accent;
        break;
      case RecommendationType.book:
        icon = Icons.menu_book;
        color = LifeTokens.warning;
        break;
      case RecommendationType.research:
        icon = Icons.science;
        color = LifeTokens.domainLife;
        break;
      case RecommendationType.talk:
        icon = Icons.mic;
        color = LifeTokens.danger;
        break;
      case RecommendationType.podcast:
        icon = Icons.headphones;
        color = LifeTokens.success;
        break;
      case RecommendationType.video:
        icon = Icons.play_circle_fill;
        color = LifeTokens.danger;
        break;
    }
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(icon, color: color, size: 18),
    );
  }

  Widget _buildTag(BuildContext context, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: LifeTokens.accent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(text,
          style: LifeType.caption(context).copyWith(
              color: LifeTokens.accent,
              fontSize: 10,
              fontWeight: FontWeight.w700)),
    );
  }
}
