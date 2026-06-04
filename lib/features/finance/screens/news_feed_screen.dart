import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:timeago/timeago.dart' as timeago;

import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/features/finance/providers/finance_provider.dart';
import 'package:lifeos/features/finance/models/finance_models.dart';
import 'package:lifeos/features/today/widgets/life_main_tabs.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/finance/news` — Claude Design V2.
///
/// Hero başlık + pill nav + AI yorumcu + haber kartları.
class NewsFeedScreen extends ConsumerStatefulWidget {
  const NewsFeedScreen({super.key});

  @override
  ConsumerState<NewsFeedScreen> createState() => _NewsFeedScreenState();
}

class _NewsFeedScreenState extends ConsumerState<NewsFeedScreen> {
  int _pill = 5;

  /// Display-only nav labels; navigation is index-driven (`_pill`), so these
  /// are localized at build time without affecting any state comparison.
  static List<String> _financePills(AppLocalizations l10n) => [
        l10n.financePillToday,
        l10n.financePillPortfolio,
        l10n.financePillBudget,
        l10n.financePillGoals,
        l10n.financePillSubscriptions,
        l10n.financePillNews,
      ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final newsAsync = ref.watch(marketNewsProvider);

    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: l10n.financeTopBarNews,
        sync: SyncStatus.synced,
      ),
      bottomBar: const LifeMainTabs(activeId: 'home'),
      child: newsAsync.when(
        data: (news) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            PillNav(
              items: _financePills(l10n),
              selectedIndex: _pill,
              onChanged: (i) {
                setState(() => _pill = i);
                switch (i) {
                  case 0:
                    context.go('/finance');
                  case 1:
                    context.go('/finance/portfolio');
                  case 2:
                    context.go('/finance/budget');
                  case 3:
                    context.go('/finance/goals');
                  case 4:
                    context.go('/finance/subscriptions');
                  default:
                    break;
                }
              },
            ),
            const SizedBox(height: LifeTokens.space5),
            Text(l10n.financeNewsSectionMarketSummary,
                style: LifeType.sectionLabel(context)),
            const SizedBox(height: 6),
            Text(l10n.financeNewsHeroTitle,
                style: LifeType.h1(context).copyWith(fontSize: 24)),
            const SizedBox(height: 16),
            AiCard(
              roleTag: l10n.financeRoleTagCommentator,
              body:
                  '"Bugünün ana teması: enflasyon — portföyünün %38\'i USD bazlı, korunaklı."',
            ),
            const SizedBox(height: LifeTokens.space5),
            if (news.isEmpty)
              Container(
                padding: const EdgeInsets.all(20),
                alignment: Alignment.center,
                child: Text(l10n.financeNewsEmptyState,
                    style: LifeType.body(context)
                        .copyWith(color: LifeTokens.inkTertiary)),
              )
            else
              ...news.map((n) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _NewsCard(news: n),
                  )),
          ],
        ),
        loading: () => const Center(
            child: CircularProgressIndicator(color: LifeTokens.accent)),
        error: (err, _) => Center(
          child: Text(l10n.financeNewsErrorPrefix(err.toString()),
              style: LifeType.body(context)
                  .copyWith(color: LifeTokens.danger)),
        ),
      ),
    );
  }
}

class _NewsCard extends StatelessWidget {
  final MarketNews news;

  const _NewsCard({required this.news});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: LifeTokens.bgInset,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: LifeTokens.inkPrimary,
                  borderRadius: BorderRadius.circular(3),
                ),
                child: Text(news.source,
                    style: LifeType.caption(context).copyWith(
                        color: LifeTokens.bgPrimary,
                        fontSize: 10,
                        fontWeight: FontWeight.w700)),
              ),
              const SizedBox(width: 6),
              if (news.relatedAssetTicker.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: LifeTokens.accent.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(3),
                  ),
                  child: Text(news.relatedAssetTicker,
                      style: LifeType.caption(context).copyWith(
                          color: LifeTokens.accent,
                          fontSize: 10,
                          fontWeight: FontWeight.w700)),
                ),
              const Spacer(),
              Text(
                timeago.format(news.timestamp, locale: 'tr'),
                style: LifeType.caption(context).copyWith(fontSize: 11),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            news.headline,
            style: LifeType.body(context).copyWith(
                fontWeight: FontWeight.w600, fontSize: 14, height: 1.3),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _SentimentTag(sentiment: news.sentiment),
              const Spacer(),
              const Icon(Icons.bookmark_border,
                  color: LifeTokens.inkTertiary, size: 18),
            ],
          ),
        ],
      ),
    );
  }
}

class _SentimentTag extends StatelessWidget {
  final NewsSentiment sentiment;

  const _SentimentTag({required this.sentiment});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    late final Color color;
    late final String text;
    late final IconData icon;

    switch (sentiment) {
      case NewsSentiment.positive:
        color = LifeTokens.success;
        text = l10n.financeNewsSentimentPositive;
        icon = Icons.trending_up;
      case NewsSentiment.negative:
        color = LifeTokens.danger;
        text = l10n.financeNewsSentimentNegative;
        icon = Icons.trending_down;
      case NewsSentiment.neutral:
        color = LifeTokens.inkTertiary;
        text = l10n.financeNewsSentimentNeutral;
        icon = Icons.remove;
    }

    return Row(
      children: [
        Icon(icon, color: color, size: 14),
        const SizedBox(width: 4),
        Text(text,
            style: LifeType.caption(context).copyWith(
                color: color, fontWeight: FontWeight.w700, fontSize: 11)),
      ],
    );
  }
}
