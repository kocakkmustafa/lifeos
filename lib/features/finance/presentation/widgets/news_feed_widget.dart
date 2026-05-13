import 'package:flutter/material.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:lifeos/features/finance/models/finance_models.dart';

class NewsFeedWidget extends StatelessWidget {
  final List<MarketNews> news;
  final ScrollController? scrollController;

  const NewsFeedWidget({super.key, required this.news, this.scrollController});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      controller: scrollController,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(), // Handled by parent
      itemCount: news.length,
      separatorBuilder: (context, index) =>
          const Divider(height: 1, color: Colors.white10),
      itemBuilder: (context, index) {
        final item = news[index];
        return InkWell(
          onTap: () {}, // Open detailed news view
          child: Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 4.0, vertical: 12.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white10,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    item.relatedAssetTicker,
                    style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF5C5A53)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.source.toUpperCase(),
                        style: const TextStyle(
                            fontSize: 10,
                            color: Color(0xFF8A887F),
                            fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.headline,
                        style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            height: 1.3,
                            color: Colors.white),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        timeago.format(item.timestamp),
                        style: const TextStyle(
                            fontSize: 11, color: Colors.white24),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
