import 'package:flutter/material.dart';
import '../../../../home/presentation/widgets/glass_container.dart';

class ScientificSourcesModal extends StatelessWidget {
  const ScientificSourcesModal({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24.0),
      decoration: const BoxDecoration(
        color: Color(0xFF0F1115),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Scientific Validation',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          
          _buildSourceItem(
            'Freedom Score',
            'CFPB Financial Well-Being Scale',
            'Validated scale by Consumer Financial Protection Bureau measuring perceived financial security and freedom of choice.',
          ),
          _buildSourceItem(
            'Satisfaction Score',
            'SWLS + PANAS',
            'Satisfaction with Life Scale (Diener et al.) combined with Positive/Negative Affect Schedule (Watson et al.).',
          ),
          _buildSourceItem(
            'Discipline Score',
            'Brief Self-Control Scale (BSCS)',
            'Tangney et al. (2004) instrument measuring trait self-control and impulse regulation.',
          ),
          _buildSourceItem(
            'Alignment Score',
            'Valued Living Questionnaire (VLQ)',
            'Composite score of Importance × Consistency across 10 life domains (Wilson et al.).',
          ),
          _buildSourceItem(
            'Growth Score',
            'PERMA-Profiler',
            'Seligman’s model of well-being: Positive Emotion, Engagement, Relationships, Meaning, Accomplishment.',
          ),
          _buildSourceItem(
            'Energy Score',
            'AASM / WHO / PSQI',
            'Composite of Sleep Duration (AASM guidelines), Sleep Quality (PSQI structure), and Physical Activity (WHO guidelines).',
          ),
          
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildSourceItem(String title, String source, String description) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.tealAccent.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.science, color: Colors.tealAccent, size: 16),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  source,
                  style: const TextStyle(
                    color: Colors.tealAccent,
                    fontWeight: FontWeight.w500,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.6),
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
