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
                    Icon(Icons.auto_awesome, color: Colors.indigoAccent),
                    SizedBox(width: 8),
                    Text(
                      "Growth Feed",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
                IconButton(
                    tooltip: 'İleri',
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Growth Feed archive available with Premium.')),
                      );
                    },
                    icon: const Icon(Icons.arrow_forward,
                        color: Colors.grey, size: 20)),
              ],
            ),
            const SizedBox(height: 16),
            feedAsync.when(
              loading: () => const Center(
                  child: Padding(
                      padding: EdgeInsets.all(16),
                      child: CircularProgressIndicator())),
              error: (e, s) => Text("Failed to load feed: $e",
                  style: const TextStyle(color: Colors.red)),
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
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Center(
        child: Text(
          "Complete your Growth Profile to get personalized recommendations.",
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey),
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
        border: Border.all(color: Colors.grey.shade200),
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
                _buildTag(item.reasonTag, Colors.indigo.shade50, Colors.indigo),
                const SizedBox(width: 8),
                Text(
                  "${item.estimatedMinutes} min",
                  style: const TextStyle(fontSize: 11, color: Colors.grey),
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
                    style: const TextStyle(fontSize: 13, color: Colors.black87),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Source: ${item.sourceName}",
                        style: const TextStyle(
                            fontSize: 11,
                            color: Colors.grey,
                            fontStyle: FontStyle.italic),
                      ),
                      ElevatedButton(
                        onPressed: _launchUrl,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.indigo,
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
        color = Colors.blue;
        break;
      case RecommendationType.book:
        icon = Icons.menu_book;
        color = Colors.orange;
        break;
      case RecommendationType.research:
        icon = Icons.science;
        color = Colors.purple;
        break;
      case RecommendationType.talk:
        icon = Icons.mic;
        color = Colors.red;
        break;
      case RecommendationType.podcast:
        icon = Icons.headphones;
        color = Colors.teal;
        break;
      case RecommendationType.video:
        icon = Icons.play_circle_fill;
        color = Colors.redAccent;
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
