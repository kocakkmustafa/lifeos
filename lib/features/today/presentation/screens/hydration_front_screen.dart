import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/app/di/exports/today_models.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/domain/providers/today_viewmodels_provider.dart';
import 'package:lifeos/features/today/presentation/widgets/glass_screen_scaffold.dart';

class HydrationFrontScreen extends ConsumerStatefulWidget {
  const HydrationFrontScreen({super.key});

  @override
  ConsumerState<HydrationFrontScreen> createState() =>
      _HydrationFrontScreenState();
}

class _HydrationFrontScreenState extends ConsumerState<HydrationFrontScreen> {
  final _customMlCtrl = TextEditingController();

  @override
  void dispose() {
    _customMlCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final date = ref.watch(todayDateProvider);
    final vm = ref.watch(hydrationFrontVMProvider(date));

    return GlassScreenScaffold(
      title: 'Hydration',
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Progress overview
          GlassSection(
            child: Column(
              children: [
                // Big number
                Text(
                  '${vm.totalMl}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'of ${vm.targetMl} ml',
                  style:
                      const TextStyle(color: Color(0xFF5A6B8E), fontSize: 14),
                ),
                const SizedBox(height: 16),
                // Progress bar
                Stack(
                  children: [
                    Container(
                      height: 12,
                      decoration: BoxDecoration(
                        color: Colors.white10,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    FractionallySizedBox(
                      widthFactor: vm.progress.clamp(0.0, 1.0),
                      child: Container(
                        height: 12,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF5A6B8E), Color(0xFF6B8E5A)],
                          ),
                          borderRadius: BorderRadius.circular(6),
                          boxShadow: [
                            BoxShadow(
                              color: Color(0xFF5A6B8E).withValues(alpha: 0.4),
                              blurRadius: 10,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '${(vm.progress * 100).toInt()}%',
                  style: const TextStyle(color: Color(0xFF8A887F), fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Quick add buttons
          GlassSection(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Quick Add',
                    style: TextStyle(
                        color: Color(0xFF5C5A53),
                        fontWeight: FontWeight.bold,
                        fontSize: 14)),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _quickButton(context, 250, Icons.local_drink),
                    _quickButton(context, 500, Icons.water_drop),
                    _quickButton(context, 750, Icons.local_cafe),
                  ],
                ),
                const SizedBox(height: 16),
                // Custom
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _customMlCtrl,
                        keyboardType: TextInputType.number,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: 'Custom ml',
                          hintStyle: TextStyle(
                              color: Colors.white.withValues(alpha: 0.3)),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFF5A6B8E),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () {
                        final ml = int.tryParse(_customMlCtrl.text) ?? 0;
                        if (ml > 0) {
                          _addWater(ml);
                          _customMlCtrl.clear();
                        }
                      },
                      child: const Text('Add'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // History log
          GlassSection(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Today's Log",
                        style: TextStyle(
                            color: Color(0xFF5C5A53),
                            fontWeight: FontWeight.bold,
                            fontSize: 14)),
                    Text('${vm.entries.length} entries',
                        style: const TextStyle(
                            color: Color(0xFF8A887F), fontSize: 12)),
                  ],
                ),
                const SizedBox(height: 12),
                if (vm.entries.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Center(
                      child: Text('No entries yet.',
                          style: TextStyle(color: Colors.white24)),
                    ),
                  )
                else
                  ...vm.entries.map((entry) => _EntryRow(
                        entry: entry,
                        onDelete: () => _deleteEntry(entry.id),
                      )),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _quickButton(BuildContext context, int ml, IconData icon) {
    return GestureDetector(
      onTap: () => _addWater(ml),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          color: Color(0xFF5A6B8E).withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Color(0xFF5A6B8E).withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: Color(0xFF5A6B8E), size: 24),
            const SizedBox(height: 6),
            Text('+$ml ml',
                style: const TextStyle(
                    color: Color(0xFF5A6B8E),
                    fontSize: 13,
                    fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Future<void> _addWater(int ml) async {
    final date = ref.read(todayDateProvider);
    await ref.read(healthEntriesProvider(date).notifier).addEntry(
          DailyEntry(
            date: date,
            trackerType: TrackerTypes.hydrationMl,
            value: ml.toDouble(),
            unit: 'ml',
            source: EntrySources.manual,
          ),
        );
  }

  Future<void> _deleteEntry(String id) async {
    final date = ref.read(todayDateProvider);
    await ref.read(healthEntriesProvider(date).notifier).deleteEntry(id);
  }
}

class _EntryRow extends StatelessWidget {
  final DailyEntry entry;
  final VoidCallback onDelete;

  const _EntryRow({required this.entry, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final time =
        '${entry.createdAt.hour.toString().padLeft(2, '0')}:${entry.createdAt.minute.toString().padLeft(2, '0')}';
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          const Icon(Icons.water_drop, color: Color(0xFF5A6B8E), size: 16),
          const SizedBox(width: 10),
          Text('+${entry.value.toInt()} ml',
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.w500)),
          const SizedBox(width: 8),
          Text(time,
              style: const TextStyle(color: Color(0xFF8A887F), fontSize: 12)),
          const Spacer(),
          GestureDetector(
            onTap: onDelete,
            child: const Icon(Icons.close, color: Colors.white24, size: 16),
          ),
        ],
      ),
    );
  }
}
