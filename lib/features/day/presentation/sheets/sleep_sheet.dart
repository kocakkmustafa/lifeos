import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../application/providers.dart';

class SleepSheet extends ConsumerWidget {
  final String dayId;
  const SleepSheet({super.key, required this.dayId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshotAsync = ref.watch(dayControllerProvider);
    final health = snapshotAsync.value?.health;
    final currentSleep = (health?.sleep.effective['duration'] ?? 0.0).toDouble();
    final currentQuality = (health?.sleep.effective['quality'] ?? 80).toInt();
    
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
            const Text("Sleep Analysis", style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(currentSleep >= 7 ? "Target Met (${currentSleep}h)" : "Below Target (${currentSleep}h)", 
              style: TextStyle(color: currentSleep >= 7 ? Colors.blueAccent : Colors.orangeAccent, fontSize: 13)),
            
            const SizedBox(height: 32),
            const Text("Duration (Hours)", style: TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.bold)),
            Row(
              children: [
                SizedBox(
                  width: 60,
                  child: Text("$currentSleep", style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                ),
                Expanded(
                  child: Slider(
                    value: currentSleep.clamp(0.0, 12.0),
                    min: 0, max: 12, divisions: 24,
                    activeColor: Colors.blueAccent,
                    onChanged: (v) => _updateSleep(ref, duration: v),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 24),
            const Text("Quality Score", style: TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.bold)),
            Row(
              children: [
                SizedBox(
                  width: 60,
                  child: Text("$currentQuality", style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                ),
                Expanded(
                  child: Slider(
                    value: currentQuality.toDouble().clamp(0.0, 100.0),
                    min: 0, max: 100,
                    activeColor: Colors.purpleAccent,
                    onChanged: (v) => _updateSleep(ref, quality: v.toInt()),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 32),
            const Text("Sleep Stages", style: TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Container(
              height: 12,
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(6), color: Colors.white10),
              child: Row(
                children: [
                  Expanded(flex: 20, child: Container(decoration: const BoxDecoration(color: Colors.indigoAccent, borderRadius: BorderRadius.horizontal(left: Radius.circular(6))))),
                  Expanded(flex: 25, child: Container(color: Colors.purpleAccent)),
                  Expanded(flex: 55, child: Container(decoration: const BoxDecoration(color: Colors.blueAccent, borderRadius: BorderRadius.horizontal(right: Radius.circular(6))))),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _buildInsight(currentSleep),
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

  Widget _buildInsight(double hours) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blueAccent.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.blueAccent.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          const Icon(Icons.auto_awesome, color: Colors.blueAccent, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              hours < 7 ? "Increase deep sleep by avoiding screens 60min before bed." : "Optimal sleep duration achieved. Maintain consistency.",
              style: const TextStyle(color: Colors.blueAccent, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  void _updateSleep(WidgetRef ref, {double? duration, int? quality}) {
     final health = ref.read(dayControllerProvider).value?.health;
     final d = duration ?? (health?.sleep.effective['duration'] ?? 0.0).toDouble();
     final q = quality ?? (health?.sleep.effective['quality'] ?? 80).toInt();
     
     ref.read(dayControllerProvider.notifier).logSleep({
       'duration': d,
       'quality': q,
     });
  }
}

class _SleepButton extends StatelessWidget {
    final String label;
    final double value;
    final Function(double) onTap;
    const _SleepButton({required this.label, required this.value, required this.onTap});

    @override
    Widget build(BuildContext context) {
        return GestureDetector(
            onTap: () => onTap(value),
            child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                decoration: BoxDecoration(
                    color: Colors.deepPurple.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.deepPurple.withValues(alpha: 0.5)),
                ),
                child: Text(label, style: const TextStyle(color: Colors.deepPurpleAccent, fontWeight: FontWeight.bold)),
            ),
        );
    }
}
