import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:lifeos/features/education/domain/providers/education_dashboard_providers.dart';
import 'package:lifeos/features/education/domain/entities/growth_recommendation.dart';

class GrowthFeedCard extends ConsumerWidget {
  const GrowthFeedCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feedAsync = ref.watch(growthFeedProvider);

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.auto_awesome, color: Color(0xFF5A6B8E)),
                    SizedBox(width: 8),
                    Text(
                      "Growth Feed",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1F1E1B),
                      ),
                    ),
                  ],
                ),
                IconButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Growth Feed archive available with Premium.')),
                      );
                    },
                    icon: const Icon(Icons.arrow_forward,
                        color: Color(0xFF8A887F), size: 20)),
              ],
            ),
            const SizedBox(height: 16),
            feedAsync.when(
              loading: () => const Center(
                  child: Padding(
                      padding: EdgeInsets.all(16),
                      child: CircularProgressIndicator())),
              error: (e, s) => Text("Failed to load feed: $e",
                  style: const TextStyle(color: Color(0xFFA84A3A))),
              data: (feed) {
                if (feed.isEmpty) {
                  return _buildEmptyState();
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
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Color(0xFF8A887F),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Center(
        child: Text(
          "Complete your Growth Profile to get personalized recommendations.",
          textAlign: TextAlign.center,
          style: TextStyle(color: Color(0xFF8A887F)),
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
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        border: Border.all(color: Color(0xFF8A887F)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          leading: _buildIcon(item.type),
          title: Text(
            item.title,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4.0),
            child: Row(
              children: [
                _buildTag(item.reasonTag, Color(0xFF5A6B8E), Color(0xFF5A6B8E)),
                const SizedBox(width: 8),
                Text(
                  "${item.estimatedMinutes} min",
                  style: const TextStyle(fontSize: 11, color: Color(0xFF8A887F)),
                ),
              ],
            ),
          ),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Divider(),
                  Text(
                    item.description,
                    style: const TextStyle(fontSize: 13, color: Color(0xFF1F1E1B)),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Source: ${item.sourceName}",
                        style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF8A887F),
                            fontStyle: FontStyle.italic),
                      ),
                      ElevatedButton(
                        onPressed: _launchUrl,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xFF5A6B8E),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          visualDensity: VisualDensity.compact,
                        ),
                        child: const Text("Read Now"),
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
        color = Color(0xFF5A6B8E);
        break;
      case RecommendationType.book:
        icon = Icons.menu_book;
        color = Color(0xFFC86B3C);
        break;
      case RecommendationType.research:
        icon = Icons.science;
        color = Color(0xFF8E6BA0);
        break;
      case RecommendationType.talk:
        icon = Icons.mic;
        color = Color(0xFFA84A3A);
        break;
      case RecommendationType.podcast:
        icon = Icons.headphones;
        color = Color(0xFF6B8E5A);
        break;
      case RecommendationType.video:
        icon = Icons.play_circle_fill;
        color = Color(0xFFA84A3A);
        break;
    }
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(icon, color: color, size: 20),
    );
  }

  Widget _buildTag(String text, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(text,
          style:
              TextStyle(color: fg, fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }
}
