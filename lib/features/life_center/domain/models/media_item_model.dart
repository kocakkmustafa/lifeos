import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

part 'media_item_model.g.dart';

@HiveType(typeId: 206)
class MediaItem {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String type; // 'book', 'movie', 'series', 'course', 'podcast'

  @HiveField(3)
  final String status; // 'todo', 'in_progress', 'completed'

  @HiveField(4)
  final double rating; // 0.0 to 5.0

  @HiveField(5)
  final String notes;

  @HiveField(6)
  final double progressPercent; // 0.0 to 1.0

  const MediaItem({
    required this.id,
    required this.title,
    required this.type,
    this.status = 'todo',
    this.rating = 0.0,
    this.notes = '',
    this.progressPercent = 0.0,
  });

  factory MediaItem.create({
    required String title,
    required String type,
    String status = 'todo',
  }) {
    return MediaItem(
      id: const Uuid().v4(),
      title: title,
      type: type,
      status: status,
    );
  }
}
