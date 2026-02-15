import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../application/providers.dart';

class StressSheet extends ConsumerWidget {
  final String dayId;
  const StressSheet({super.key, required this.dayId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshotAsync = ref.watch(dayControllerProvider);
    final health = snapshotAsync.value?.health;
    final currentScore = (health?.stress.effective['score'] ?? 0).toInt();
    
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
          color: Color(0xFF111111),
          borderRadius: BorderRadius.vertical(top: Radius.circular(32))
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Stress Index", style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _getScoreColor(currentScore).withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: _getScoreColor(currentScore).withValues(alpha: 0.5)),
                  ),
                  child: Text("$currentScore/100", style: TextStyle(color: _getScoreColor(currentScore), fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 32),
            _buildFactor("Baseline Load", 20, "Constant metabolic load"),
            _buildFactor("Sleep Debt", currentScore > 60 ? 30 : 10, "Impact from rest quality"),
            _buildFactor("Activity", currentScore > 40 ? 20 : 5, "Physical exertion load"),
            
            const SizedBox(height: 24),
            const Divider(color: Colors.white10),
            const SizedBox(height: 24),
            const Text("Recommendations", style: TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            if (currentScore > 50)
              _buildRec(Icons.self_improvement, "Mindfulness", "10 min breathing recommended.")
            else
              _buildRec(Icons.check_circle, "Optimal State", "Balanced stress load."),
              
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Done", style: TextStyle(color: Colors.white54)),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFactor(String label, int impact, String desc) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              Text(desc, style: const TextStyle(color: Colors.white38, fontSize: 11)),
            ],
          ),
          Text("+$impact", style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildRec(IconData icon, String title, String desc) {
    return Row(
      children: [
        Icon(icon, color: Colors.tealAccent, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(color: Colors.tealAccent, fontWeight: FontWeight.bold, fontSize: 13)),
              Text(desc, style: const TextStyle(color: Colors.white70, fontSize: 12)),
            ],
          ),
        ),
      ],
    );
  }

  Color _getScoreColor(int score) {
    if (score < 40) return Colors.greenAccent;
    if (score < 70) return Colors.orangeAccent;
    return Colors.redAccent;
  }
}
