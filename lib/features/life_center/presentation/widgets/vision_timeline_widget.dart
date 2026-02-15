import 'package:flutter/material.dart';
import '../../domain/models/vision_model.dart';
import 'package:intl/intl.dart';
import '../../../life/screens/vision_detail_screen.dart';
import '../../../life/models/life_models.dart' as legacy; // Alias legacy models if needed or just use current if compatible

class VisionTimelineWidget extends StatefulWidget {
  final List<VisionModel> visions;

  const VisionTimelineWidget({
    super.key,
    required this.visions,
  });

  @override
  State<VisionTimelineWidget> createState() => _VisionTimelineWidgetState();
}

class _VisionTimelineWidgetState extends State<VisionTimelineWidget> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    if (widget.visions.isEmpty) {
      return const Card(child: Padding(padding: EdgeInsets.all(16), child: Text("No Vision Set")));
    }

    // Sort visions by horizon
    final sortedVisions = List<VisionModel>.from(widget.visions)
      ..sort((a, b) => a.horizonYears.compareTo(b.horizonYears));

    final oneYearVision = sortedVisions.firstWhere(
      (v) => v.horizonYears == 1,
      orElse: () => sortedVisions.first,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "Vision Timeline",
              style: Theme.of(context).textTheme.titleLarge,
            ),
            IconButton(
              onPressed: () {
                setState(() {
                  _isExpanded = !_isExpanded;
                });
              },
              icon: Icon(_isExpanded ? Icons.expand_less : Icons.expand_more),
            ),
          ],
        ),
        const SizedBox(height: 8),
        // Always show 1-Year (or nearest)
        _buildVisionCard(oneYearVision, isPrimary: true),
        
        // Animated expansion for others
        AnimatedCrossFade(
          firstChild: const SizedBox(height: 0),
          secondChild: Column(
            children: sortedVisions
                .where((v) => v.id != oneYearVision.id)
                .map((v) => Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: _buildVisionCard(v),
                    ))
                .toList(),
          ),
          crossFadeState: _isExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
          duration: const Duration(milliseconds: 300),
        ),
      ],
    );
  }

  Widget _buildVisionCard(VisionModel vision, {bool isPrimary = false}) {
    final progress = _calculateProgress(vision);
    final color = isPrimary ? Theme.of(context).colorScheme.primaryContainer : Theme.of(context).cardColor;
    final textColor = isPrimary ? Theme.of(context).colorScheme.onPrimaryContainer : Theme.of(context).textTheme.bodyMedium?.color;

    return GestureDetector(
      onTap: () {
        // Map new VisionModel to legacy LifeVision for the detail screen
        // This is a temporary adapter to use existing detail screens
        final legacyVision = legacy.LifeVision(
          id: vision.id,
          timeframe: vision.horizonYears == 1 ? legacy.VisionTimeframe.year1 :
                     vision.horizonYears == 3 ? legacy.VisionTimeframe.year3 :
                     vision.horizonYears == 5 ? legacy.VisionTimeframe.year5 : legacy.VisionTimeframe.year10,
          desiredLifestyle: vision.description,
          successMetrics: vision.checkpoints.map((c) => c.title).toList(),
          pillarDescriptions: {}, // Legacy requires map, empty for now
        );
        Navigator.push(context, MaterialPageRoute(builder: (_) => VisionDetailScreen(vision: legacyVision)));
      },
      child: Card(
        color: color,
        elevation: isPrimary ? 4 : 1,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "${vision.horizonYears}-Year Horizon",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                  Text(
                    "${(progress * 100).toInt()}%",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                vision.title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                vision.description,
                maxLines: isPrimary ? 3 : 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: textColor?.withOpacity(0.8)),
              ),
              const SizedBox(height: 12),
              LinearProgressIndicator(
                value: progress,
                backgroundColor: Colors.black12,
                valueColor: AlwaysStoppedAnimation<Color>(
                  isPrimary ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.secondary,
                ),
              ),
              if (vision.checkpoints.isNotEmpty) ...[
                const SizedBox(height: 12),
                ...vision.checkpoints.take(3).map((c) => _buildCheckpointItem(c, textColor)),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCheckpointItem(VisionCheckpoint checkpoint, Color? textColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        children: [
          Icon(
            checkpoint.isCompleted ? Icons.check_circle : Icons.circle_outlined,
            size: 16,
            color: checkpoint.isCompleted ? Colors.green : textColor?.withOpacity(0.5),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              checkpoint.title,
              style: TextStyle(
                decoration: checkpoint.isCompleted ? TextDecoration.lineThrough : null,
                color: textColor?.withOpacity(0.8),
                fontSize: 12,
              ),
            ),
          ),
          if (checkpoint.dueDate != null)
            Text(
              DateFormat('MMM d').format(checkpoint.dueDate!),
              style: TextStyle(fontSize: 10, color: textColor?.withOpacity(0.6)),
            ),
        ],
      ),
    );
  }

  double _calculateProgress(VisionModel vision) {
    if (vision.checkpoints.isEmpty) return 0.0;
    final completed = vision.checkpoints.where((c) => c.isCompleted).length;
    return completed / vision.checkpoints.length;
  }
}
