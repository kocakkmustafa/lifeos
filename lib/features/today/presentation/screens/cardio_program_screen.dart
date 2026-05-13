import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/app/di/exports/today_models.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/domain/providers/today_viewmodels_provider.dart';
import 'package:lifeos/features/today/presentation/widgets/glass_screen_scaffold.dart';

class CardioProgramScreen extends ConsumerStatefulWidget {
  const CardioProgramScreen({super.key});

  @override
  ConsumerState<CardioProgramScreen> createState() =>
      _CardioProgramScreenState();
}

class _CardioProgramScreenState extends ConsumerState<CardioProgramScreen> {
  final _durationController = TextEditingController();

  @override
  void dispose() {
    _durationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final date = ref.watch(todayDateProvider);
    final vm = ref.watch(cardioProgramVMProvider(date));

    return GlassScreenScaffold(
      title: 'Cardio Program',
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Overview
          GlassSection(
            child: Row(
              children: [
                const Icon(Icons.directions_run,
                    color: Colors.blueAccent, size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(vm.programName,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(
                        '${vm.loggedMinutes} / ${vm.targetMinutes} min',
                        style: const TextStyle(
                            color: Colors.blueAccent, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                _ring(vm.progress),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Sessions
          ...vm.sessions.map((session) {
            final sessionDone = session.isDone;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: GlassSection(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          sessionDone
                              ? Icons.check_circle
                              : Icons.radio_button_unchecked,
                          color:
                              sessionDone ? Colors.blueAccent : Color(0xFF8A887F),
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(session.name,
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600)),
                              if (session.zone != null)
                                Text(session.zone!,
                                    style: const TextStyle(
                                        color: Color(0xFF8A887F), fontSize: 11)),
                            ],
                          ),
                        ),
                        Text(
                          '${session.loggedMinutes} / ${session.targetMinutes} min',
                          style: const TextStyle(
                              color: Color(0xFF8A887F), fontSize: 12),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Quick add buttons
                    Row(
                      children: [5, 10, 15, 30].map((min) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: _quickButton(
                            '+$min min',
                            Colors.blueAccent,
                            () => _logMinutes(
                                session.id, session.name, min.toDouble()),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            );
          }),

          const SizedBox(height: 16),
          // Custom add
          GlassSection(
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _durationController,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'Custom minutes',
                      hintStyle:
                          TextStyle(color: Colors.white.withValues(alpha: 0.3)),
                      border: InputBorder.none,
                    ),
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () {
                    final min = double.tryParse(_durationController.text) ?? 0;
                    if (min > 0) {
                      _logMinutes('custom', 'Custom Session', min);
                      _durationController.clear();
                    }
                  },
                  child: const Text('Log'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _logMinutes(
      String sessionId, String sessionName, double minutes) async {
    final date = ref.read(todayDateProvider);
    await ref.read(healthEntriesProvider(date).notifier).addEntry(
          DailyEntry(
            date: date,
            trackerType: TrackerTypes.cardioMinutes,
            value: minutes,
            unit: 'min',
            source: EntrySources.manual,
            meta: {
              'sessionId': sessionId,
              'sessionName': sessionName,
            },
          ),
        );
  }

  Widget _ring(double progress) {
    return SizedBox(
      width: 48,
      height: 48,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircularProgressIndicator(
            value: progress,
            backgroundColor: Colors.white10,
            color: Colors.blueAccent,
            strokeWidth: 4,
          ),
          Text('${(progress * 100).toInt()}%',
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _quickButton(String label, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Text(label,
            style: TextStyle(
                color: color, fontSize: 12, fontWeight: FontWeight.w600)),
      ),
    );
  }
}
