import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/finance/providers/finance_provider.dart';
import 'package:lifeos/features/finance/models/finance_models.dart';
import 'package:timeago/timeago.dart' as timeago;

class NewsFeedScreen extends ConsumerWidget {
  const NewsFeedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final newsAsync = ref.watch(marketNewsProvider);

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(title: const Text("Market Intelligence")),
      body: newsAsync.when(
        data: (news) {
          if (news.isEmpty) {
            return const Center(child: Text('No news available'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: news.length,
            separatorBuilder: (_, __) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              return _NewsCard(news: news[index]);
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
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
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(news.source,
                    style: TextStyle(
                        color: Colors.grey.shade700,
                        fontSize: 11,
                        fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 8),
              if (news.relatedAssetTicker.isNotEmpty)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(news.relatedAssetTicker,
                      style: TextStyle(
                          color: Colors.blue.shade800,
                          fontSize: 11,
                          fontWeight: FontWeight.bold)),
                ),
              const Spacer(),
              Text(
                timeago.format(news.timestamp),
                style: TextStyle(color: Colors.grey.shade500, fontSize: 11),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            news.headline,
            style: const TextStyle(
                fontWeight: FontWeight.w600, fontSize: 16, height: 1.3),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _SentimentTag(sentiment: news.sentiment),
              const Spacer(),
              Icon(Icons.bookmark_border,
                  color: Colors.grey.shade400, size: 20),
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
    Color color;
    String text;
    IconData icon;

    switch (sentiment) {
      case NewsSentiment.positive:
        color = Colors.green;
        text = "Bullish";
        icon = Icons.trending_up;
        break;
      case NewsSentiment.negative:
        color = Colors.red;
        text = "Bearish";
        icon = Icons.trending_down;
        break;
      case NewsSentiment.neutral:
        color = Colors.grey;
        text = "Neutral";
        icon = Icons.remove;
        break;
    }

    return Row(
      children: [
        Icon(icon, color: color, size: 16),
        const SizedBox(width: 4),
        Text(text,
            style: TextStyle(
                color: color, fontWeight: FontWeight.bold, fontSize: 12)),
      ],
    );
  }
}
