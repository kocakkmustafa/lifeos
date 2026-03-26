import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/education/domain/entities/education_tracker.dart';
import 'package:lifeos/features/education/domain/providers/education_dashboard_providers.dart';

/// Premium: "I have X minutes this week" — distribute across trackers by priority/deadline/behind.
class WeeklyTimeAllocationSheet extends ConsumerStatefulWidget {
  const WeeklyTimeAllocationSheet({super.key});

  @override
  ConsumerState<WeeklyTimeAllocationSheet> createState() =>
      _WeeklyTimeAllocationSheetState();
}

class _WeeklyTimeAllocationSheetState
    extends ConsumerState<WeeklyTimeAllocationSheet> {
  int _totalMinutes = 180; // 3h default
  Map<String, int> _allocation = {};
  bool _computed = false;

  void _compute(WidgetRef ref) {
    final trackers =
        ref.read(educationTrackersWithProgressProvider).valueOrNull ?? [];
    final active = trackers.where((t) => t.isActive).toList();
    if (active.isEmpty) {
      setState(() => _computed = true);
      return;
    }
    final withTarget =
        active.where((t) => t.goal.weeklyTargetMinutes > 0).toList();
    final behind = withTarget.where((t) => t.behindByMinutes > 0).toList()
      ..sort((a, b) => b.behindByMinutes.compareTo(a.behindByMinutes));
    final remaining = withTarget.where((t) => t.behindByMinutes <= 0).toList();
    int left = _totalMinutes;
    final alloc = <String, int>{};
    for (final t in behind) {
      final share = (t.behindByMinutes * 2).clamp(15, left).clamp(0, 90);
      if (share > 0 && left >= share) {
        alloc[t.id] = share;
        left -= share;
      }
    }
    for (final t in remaining) {
      if (left <= 0) break;
      final share = (left / remaining.length).round().clamp(0, 60);
      if (share > 0) {
        alloc[t.id] = (alloc[t.id] ?? 0) + share;
        left -= share;
      }
    }
    if (left > 0 && alloc.isNotEmpty) {
      final first = alloc.keys.first;
      alloc[first] = (alloc[first] ?? 0) + left;
    }
    setState(() {
      _allocation = alloc;
      _computed = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final trackersAsync = ref.watch(educationTrackersWithProgressProvider);
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Color(0xFF1E1E24),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Weekly Time Budget Allocation',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'I have … minutes this week',
              style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.7), fontSize: 13),
            ),
            const SizedBox(height: 12),
            Row(
              children: [60, 120, 180, 240, 300].map((m) {
                final selected = _totalMinutes == m;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text('${m ~/ 60}h'),
                    selected: selected,
                    onSelected: (_) => setState(() {
                      _totalMinutes = m;
                      _computed = false;
                    }),
                    selectedColor: Colors.purpleAccent.withValues(alpha: 0.3),
                    checkmarkColor: Colors.purpleAccent,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () => _compute(ref),
              icon: const Icon(Icons.auto_awesome, size: 18),
              label: const Text('Distribute automatically'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.purpleAccent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
            if (_computed) ...[
              const SizedBox(height: 20),
              ...trackersAsync.when(
                data: (trackers) {
                  EducationTracker? find(String id) {
                    for (final t in trackers) {
                      if (t.id == id) return t;
                    }
                    return null;
                  }

                  return _allocation.entries.map((e) {
                    final t = find(e.key);
                    if (t == null) return const SizedBox.shrink();
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(t.title,
                          style: const TextStyle(
                              color: Colors.white, fontSize: 14)),
                      trailing: Text('${e.value} min',
                          style: const TextStyle(
                              color: Colors.purpleAccent,
                              fontWeight: FontWeight.w600)),
                    );
                  }).toList();
                },
                loading: () => [const SizedBox.shrink()],
                error: (_, __) => [const SizedBox.shrink()],
              ),
            ],
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
