import 'dart:io';
import 'package:flutter/material.dart';
import 'package:lifeos/features/health/models/visual_progress_models.dart';

class ComparisonView extends StatelessWidget {
  final BodyPhotoLog log;

  const ComparisonView({super.key, required this.log});

  @override
  Widget build(BuildContext context) {
    final analysis = log.analysis;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(log.angle.name.toUpperCase(),
            style: const TextStyle(color: Colors.white)),
      ),
      body: Column(
        children: [
          Expanded(
            flex: 3,
            child: Image.file(File(log.photoPath), fit: BoxFit.contain),
          ),
          Expanded(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(24),
                    topRight: Radius.circular(24)),
              ),
              child: analysis == null
                  ? const Center(
                      child: Text('Analyzing photo...',
                          style: TextStyle(color: Color(0xFF8A887F))))
                  : SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.auto_awesome,
                                  color: Color(0xFFB88A3E)),
                              const SizedBox(width: 8),
                              const Text('AI Analysis',
                                  style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold)),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                    color: const Color(0xFF5A6B8E),
                                    borderRadius: BorderRadius.circular(8)),
                                child: Text(
                                    'Est. Body Fat: ${analysis.bodyFatEstimate.toStringAsFixed(1)}%',
                                    style: const TextStyle(
                                        color: Color(0xFF5A6B8E),
                                        fontWeight: FontWeight.bold)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          _buildScoreRow('Muscle Definition',
                              analysis.muscleDefinitionScore),
                          _buildScoreRow('Symmetry', analysis.symmetryScore),
                          const Divider(height: 32),
                          const Text('Detected Changes:',
                              style: TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          ...analysis.detectedChanges.map((c) => Padding(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: Row(
                                  children: [
                                    const Icon(Icons.check_circle,
                                        size: 16, color: Color(0xFF6B8E5A)),
                                    const SizedBox(width: 8),
                                    Text(c),
                                  ],
                                ),
                              )),
                          const SizedBox(height: 16),
                          const Text('Regional Scores:',
                              style: TextStyle(fontWeight: FontWeight.bold)),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: analysis.regionScores.entries.map((e) {
                              return Chip(
                                label: Text(
                                    '${e.key.name}: ${e.value.toStringAsFixed(1)}'),
                                backgroundColor: const Color(0xFF8A887F),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScoreRow(String label, double score) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Row(
            children: [
              SizedBox(
                width: 100,
                child: LinearProgressIndicator(
                  value: score / 10,
                  backgroundColor: const Color(0xFF8A887F),
                  color: score > 7 ? const Color(0xFF6B8E5A) : const Color(0xFFC86B3C),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 8),
              Text(score.toStringAsFixed(1),
                  style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }
}
