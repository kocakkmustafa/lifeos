import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../application/providers.dart';

class MedsSheet extends ConsumerWidget {
  final String dayId;
  const MedsSheet({super.key, required this.dayId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshotAsync = ref.watch(dayControllerProvider);
    final health = snapshotAsync.value?.health;
    final medsMap = (health?.meds.effective['items'] as Map<String, dynamic>?) ?? {
      'Multivitamin': {'taken': false, 'time': '08:00'},
      'Omega-3': {'taken': false, 'time': '08:00'},
      'Magnesium': {'taken': false, 'time': '21:00'},
    };
    
    final int takenCount = medsMap.values.where((v) => v['taken'] == true).length;
    final int totalCount = medsMap.length;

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
                const Text("Meds & Supps", style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                Text("$takenCount/$totalCount Taken", style: const TextStyle(color: Colors.tealAccent, fontSize: 14, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 24),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                children: medsMap.entries.map((e) => _MedItem(
                  name: e.key,
                  data: Map<String, dynamic>.from(e.value),
                  onToggle: (val) => _toggleMed(ref, e.key, val),
                )).toList(),
              ),
            ),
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

  void _toggleMed(WidgetRef ref, String key, bool taken) {
    ref.read(dayControllerProvider.notifier).logMeds({
      'items': {
        key: {'taken': taken}
      }
    });
  }
}

class _MedItem extends StatelessWidget {
  final String name;
  final Map<String, dynamic> data;
  final Function(bool) onToggle;

  const _MedItem({required this.name, required this.data, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    final bool taken = data['taken'] ?? false;
    final String time = data['time'] ?? '00:00';

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: taken ? Colors.tealAccent.withValues(alpha: 0.1) : Colors.white10, shape: BoxShape.circle),
            child: Icon(Icons.medication, color: taken ? Colors.tealAccent : Colors.white24, size: 18),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: TextStyle(color: taken ? Colors.white54 : Colors.white, fontWeight: FontWeight.bold, decoration: taken ? TextDecoration.lineThrough : null)),
                Text(time, style: const TextStyle(color: Colors.white24, fontSize: 11)),
              ],
            ),
          ),
          Checkbox(
            value: taken,
            onChanged: (val) => onToggle(val ?? false),
            activeColor: Colors.tealAccent,
            checkColor: Colors.black,
            shape: const CircleBorder(),
          ),
        ],
      ),
    );
  }
}
