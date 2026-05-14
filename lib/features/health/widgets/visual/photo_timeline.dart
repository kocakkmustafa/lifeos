import 'dart:io';
import 'package:flutter/material.dart';
import 'package:lifeos/features/health/models/visual_progress_models.dart';
import 'package:intl/intl.dart';

class PhotoTimelineWidget extends StatelessWidget {
  final List<BodyPhotoLog> logs;
  final VoidCallback onAddPressed;
  final Function(BodyPhotoLog) onPhotoTap;

  const PhotoTimelineWidget({
    super.key,
    required this.logs,
    required this.onAddPressed,
    required this.onPhotoTap,
  });

  @override
  Widget build(BuildContext context) {
    // Sort logs by date descending
    final sortedLogs = List<BodyPhotoLog>.from(logs)
      ..sort((a, b) => b.date.compareTo(a.date));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Visual Progress',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            TextButton(onPressed: onAddPressed, child: const Text('Add Photo')),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 160,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: sortedLogs.length + 1,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              if (index == 0) {
                return _buildAddButton();
              }
              final log = sortedLogs[index - 1];
              return _buildPhotoItem(context, log);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildAddButton() {
    return GestureDetector(
      onTap: onAddPressed,
      child: Container(
        width: 100,
        decoration: BoxDecoration(
          color: const Color(0xFF8A887F),
          borderRadius: BorderRadius.circular(12),
          border:
              Border.all(color: const Color(0xFF8A887F), style: BorderStyle.solid),
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_a_photo, color: Color(0xFF8A887F)),
            SizedBox(height: 4),
            Text('Log', style: TextStyle(color: Color(0xFF8A887F))),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotoItem(BuildContext context, BodyPhotoLog log) {
    final hasAnalysis = log.analysis != null;
    return GestureDetector(
      onTap: () => onPhotoTap(log),
      child: Container(
        width: 100,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          image: DecorationImage(
            image: FileImage(File(log.photoPath)),
            fit: BoxFit.cover,
          ),
        ),
        child: Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.black12, Color(0xFF5C5A53)],
                ),
              ),
            ),
            Positioned(
              bottom: 8,
              left: 8,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    DateFormat('MMM d').format(log.date),
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12),
                  ),
                  Text(
                    log.angle.name.toUpperCase(),
                    style: const TextStyle(color: Color(0xFF5C5A53), fontSize: 10),
                  ),
                ],
              ),
            ),
            if (hasAnalysis)
              const Positioned(
                top: 4,
                right: 4,
                child: Icon(Icons.auto_awesome, color: Color(0xFFB88A3E), size: 16),
              ),
          ],
        ),
      ),
    );
  }
}
