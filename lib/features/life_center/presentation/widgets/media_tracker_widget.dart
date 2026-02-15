import 'package:flutter/material.dart';
import '../../domain/models/media_item_model.dart';

class MediaTrackerWidget extends StatelessWidget {
  final List<MediaItem> mediaItems;

  const MediaTrackerWidget({
    super.key,
    required this.mediaItems,
  });

  @override
  Widget build(BuildContext context) {
    if (mediaItems.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Text(
            "Consumption Log",
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        SizedBox(
          height: 180,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: mediaItems.length,
            itemBuilder: (context, index) {
              final item = mediaItems[index];
              return _buildMediaCard(context, item);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildMediaCard(BuildContext context, MediaItem item) {
    return Container(
      width: 120,
      margin: const EdgeInsets.only(right: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 120,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(8),
            ),
            alignment: Alignment.center,
             child: Icon(_getIconForType(item.type), size: 40, color: Colors.grey.shade600,),
          ),
          const SizedBox(height: 8),
          Text(
            item.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
          ),
          Text(
            item.type.toUpperCase(),
            style: TextStyle(fontSize: 10, color: Theme.of(context).colorScheme.primary),
          ),
        ],
      ),
    );
  }

  IconData _getIconForType(String type) {
    switch (type.toLowerCase()) {
      case 'book': return Icons.book;
      case 'movie': return Icons.movie;
      case 'series': return Icons.tv;
      case 'podcast': return Icons.mic;
      case 'course': return Icons.school;
      default: return Icons.article;
    }
  }
}
