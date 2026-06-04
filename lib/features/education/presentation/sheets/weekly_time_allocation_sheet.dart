import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/education/domain/entities/education_tracker.dart';
import 'package:lifeos/features/education/domain/providers/education_dashboard_providers.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/l10n/app_localizations.dart';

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
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: LifeTokens.bgPrimary,
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(LifeTokens.radiusSheet)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppLocalizations.of(context)!.educationWeeklyBudgetLabel,
                style: LifeType.sectionLabel(context)),
            const SizedBox(height: 6),
            Text(AppLocalizations.of(context)!.educationWeeklyBudgetTitle,
                style: LifeType.h1(context).copyWith(fontSize: 20)),
            const SizedBox(height: 8),
            Text(AppLocalizations.of(context)!.educationWeeklyBudgetPrompt,
                style: LifeType.caption(context)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [60, 120, 180, 240, 300].map((m) {
                final selected = _totalMinutes == m;
                return FilterChip(
                  label: Text('${m ~/ 60}sa'),
                  selected: selected,
                  onSelected: (_) => setState(() {
                    _totalMinutes = m;
                    _computed = false;
                  }),
                  backgroundColor: LifeTokens.bgInset,
                  selectedColor:
                      LifeTokens.accent.withValues(alpha: 0.18),
                  checkmarkColor: LifeTokens.accent,
                  side: BorderSide(
                      color: selected
                          ? LifeTokens.accent
                          : LifeTokens.line),
                  labelStyle: LifeType.body(context).copyWith(
                      fontSize: 13,
                      color: selected
                          ? LifeTokens.accent
                          : LifeTokens.inkSecondary),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            LifeButton.accent(
              label: AppLocalizations.of(context)!.educationWeeklyBudgetAutoAllocate,
              icon: Icons.auto_awesome,
              onPressed: () => _compute(ref),
            ),
            if (_computed) ...[
              const SizedBox(height: 16),
              Text(AppLocalizations.of(context)!.educationWeeklyBudgetSuggestedAllocation,
                  style: LifeType.sectionLabel(context)),
              const SizedBox(height: 8),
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
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: MetricRow(
                        label: t.title,
                        value: '${e.value} dk',
                        showTopBorder: false,
                        showBottomBorder: true,
                      ),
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
