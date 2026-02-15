import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../application/providers.dart';


class WaterSheet extends ConsumerWidget {
  final String dayId;
  const WaterSheet({super.key, required this.dayId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshotAsync = ref.watch(dayControllerProvider);
    final currentWater = snapshotAsync.value?.health.water.effective['ml'] ?? 0;
    const int goal = 2500; // Mock goal or from config
    final double progress = (currentWater / goal).clamp(0.0, 1.0);
    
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
                const Text("Hydration", style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                Text("$currentWater / $goal ml", style: const TextStyle(color: Colors.blueAccent, fontSize: 16, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 16),
            LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.white10,
              color: Colors.blueAccent,
              minHeight: 8,
              borderRadius: BorderRadius.circular(4),
            ),
            const SizedBox(height: 32),
            Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                    _AddButton(amount: 250, icon: Icons.local_drink, onTap: () => _addWater(context, ref, 250)),
                    _AddButton(amount: 500, icon: Icons.water_drop, onTap: () => _addWater(context, ref, 500)),
                    _AddButton(amount: 1000, icon: Icons.local_cafe, onTap: () => _addWater(context, ref, 1000)),
                ],
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Close", style: TextStyle(color: Colors.white54)),
              ),
            ),
        ],
      ),
    );
  }

  void _addWater(BuildContext context, WidgetRef ref, int amount) {
    ref.read(dayControllerProvider.notifier).logWater(amount);
  }
}

class _AddButton extends StatelessWidget {
    final int amount;
    final IconData icon;
    final VoidCallback onTap;
    const _AddButton({required this.amount, required this.icon, required this.onTap});

    @override
    Widget build(BuildContext context) {
        return GestureDetector(
            onTap: onTap,
            child: Container(
                width: 100,
                padding: const EdgeInsets.symmetric(vertical: 20),
                decoration: BoxDecoration(
                    color: Colors.blueAccent.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.blueAccent.withValues(alpha: 0.3)),
                ),
                child: Column(
                  children: [
                    Icon(icon, color: Colors.blueAccent, size: 28),
                    const SizedBox(height: 8),
                    Text("+$amount ml", style: const TextStyle(color: Colors.blueAccent, fontSize: 13, fontWeight: FontWeight.bold)),
                  ],
                ),
            ),
        );
    }
}
