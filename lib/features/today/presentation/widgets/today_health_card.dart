import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/common/presentation/widgets/dark_card.dart';
import 'package:lifeos/features/today/presentation/widgets/program_mini_tile.dart';

/// Today > Health card — interactive daily hub.
///
/// Layout:
///   Header
///   Body View (3 program tiles)
///   Diet (kcal) bar
///   Hydration (ml) bar
///   Sleep | Stress row
///   Meds & Supplements
class TodayHealthCard extends ConsumerWidget {
  const TodayHealthCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final date = ref.watch(todayDateProvider);
    final agg = ref.watch(healthAggregatesProvider(date));

    return DarkCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header ─────────────────────────────────────────────
          Row(
            children: [
              const Icon(Icons.favorite, color: Colors.redAccent, size: 20),
              const SizedBox(width: 8),
              const Text('HEALTH',
                  style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                      letterSpacing: 1.5,
                      fontWeight: FontWeight.bold)),
              const Spacer(),
              Text('Today',
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.5),
                      fontSize: 12)),
            ],
          ),
          const SizedBox(height: 16),

          // ── A) Body View — 3 Program Tiles ─────────────────────
          _buildBodyView(context, agg),
          const Divider(color: Colors.white10, height: 24),

          // ── B) Diet (kcal) bar ────────────────────────────────
          _buildDietBar(context, agg),
          const SizedBox(height: 12),

          // ── B) Hydration (ml) bar ─────────────────────────────
          _buildHydrationBar(context, agg),
          const Divider(color: Colors.white10, height: 24),

          // ── C & D) Sleep | Stress row ─────────────────────────
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _buildSleepSection(context, agg)),
              const SizedBox(width: 16),
              Expanded(child: _buildStressSection(context, agg)),
            ],
          ),
          const Divider(color: Colors.white10, height: 24),

          // ── E) Meds & Supplements ─────────────────────────────
          _buildMedsSection(context, agg),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════
  //  A) Body View — 3 mini tiles
  // ═══════════════════════════════════════════════════════════════════

  Widget _buildBodyView(BuildContext context, HealthAggregates agg) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Body View',
            style: TextStyle(
                color: Colors.white54,
                fontSize: 11,
                letterSpacing: 1,
                fontWeight: FontWeight.w600)),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: ProgramMiniTile(
                label: 'Workout',
                icon: Icons.fitness_center,
                accentColor: Colors.orangeAccent,
                progress: agg.workoutProgress,
                onTap: () => context.push('/today/health/program/workout'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ProgramMiniTile(
                label: 'Cardio',
                icon: Icons.directions_run,
                accentColor: Colors.blueAccent,
                progress: agg.cardioProgress,
                onTap: () => context.push('/today/health/program/cardio'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ProgramMiniTile(
                label: 'Stretch',
                icon: Icons.self_improvement,
                accentColor: Colors.tealAccent,
                progress: agg.stretchProgress,
                onTap: () => context.push('/today/health/program/stretch'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════════════
  //  B) Diet bar
  // ═══════════════════════════════════════════════════════════════════

  Widget _buildDietBar(BuildContext context, HealthAggregates agg) {
    return GestureDetector(
      onTap: () => context.push('/today/health/diet'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.restaurant,
                      size: 14, color: Colors.greenAccent),
                  SizedBox(width: 6),
                  Text('Diet',
                      style: TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                          fontWeight: FontWeight.w500)),
                ],
              ),
              Text('${agg.dietTargetKcal - agg.dietKcal} kcal left',
                  style: const TextStyle(color: Colors.white54, fontSize: 12)),
            ],
          ),
          const SizedBox(height: 6),
          _progressBar(
            agg.dietProgress.clamp(0.0, 1.0),
            const [Colors.greenAccent, Colors.tealAccent],
            Colors.greenAccent,
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('${agg.dietKcal} / ${agg.dietTargetKcal} kcal',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold)),
              if (agg.nextMeal.isNotEmpty)
                Text('Next: ${agg.nextMeal}',
                    style:
                        const TextStyle(color: Colors.white70, fontSize: 12)),
            ],
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════
  //  B) Hydration bar
  // ═══════════════════════════════════════════════════════════════════

  Widget _buildHydrationBar(BuildContext context, HealthAggregates agg) {
    return GestureDetector(
      onTap: () => context.push('/today/health/hydration'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.water_drop,
                      size: 14, color: Colors.blueAccent),
                  SizedBox(width: 6),
                  Text('Hydration',
                      style: TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                          fontWeight: FontWeight.w500)),
                ],
              ),
              Text('${agg.hydrationTargetMl - agg.hydrationMl} ml left',
                  style: const TextStyle(color: Colors.white54, fontSize: 12)),
            ],
          ),
          const SizedBox(height: 6),
          _progressBar(
            agg.hydrationProgress.clamp(0.0, 1.0),
            const [Colors.blueAccent, Colors.cyanAccent],
            Colors.blueAccent,
          ),
          const SizedBox(height: 4),
          Text('${agg.hydrationMl} / ${agg.hydrationTargetMl} ml',
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════
  //  C) Sleep
  // ═══════════════════════════════════════════════════════════════════

  Widget _buildSleepSection(BuildContext context, HealthAggregates agg) {
    return GestureDetector(
      onTap: () => context.push('/today/health/sleep'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Sleep',
              style: TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                  fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          Text('${agg.sleepHours.toStringAsFixed(1)}h',
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(
            agg.sleepTargetMet ? 'Target Met' : 'Below Target',
            style: TextStyle(
              color:
                  agg.sleepTargetMet ? Colors.blueAccent : Colors.amberAccent,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 2),
          Row(
            children: [
              const Icon(Icons.chevron_right, color: Colors.white24, size: 14),
              Text('Tap for details',
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.25),
                      fontSize: 9)),
            ],
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════
  //  D) Stress
  // ═══════════════════════════════════════════════════════════════════

  Widget _buildStressSection(BuildContext context, HealthAggregates agg) {
    Color stressColor = Colors.greenAccent;
    if (agg.stressScore > 40) stressColor = Colors.amberAccent;
    if (agg.stressScore > 70) stressColor = Colors.redAccent;

    return GestureDetector(
      onTap: () => context.push('/today/health/stress'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Stress Index',
              style: TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                  fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          Row(
            children: [
              SizedBox(
                height: 40,
                width: 40,
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: stressColor.withValues(alpha: 0.3),
                        blurRadius: 10,
                        spreadRadius: -2,
                      ),
                    ],
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CircularProgressIndicator(
                        value: agg.stressScore / 100,
                        backgroundColor: Colors.white10,
                        color: stressColor,
                        strokeWidth: 4,
                      ),
                      Text('${agg.stressScore}',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  agg.stressLabel,
                  style: TextStyle(
                      color: stressColor,
                      fontSize: 12,
                      fontWeight: FontWeight.bold),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════
  //  E) Meds
  // ═══════════════════════════════════════════════════════════════════

  Widget _buildMedsSection(BuildContext context, HealthAggregates agg) {
    final taken = agg.totalMedsDosesTaken;
    final total = agg.totalMedsDosesScheduled;

    return GestureDetector(
      onTap: () => context.push('/today/health/meds'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Meds & Supplements',
                  style: TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                      fontWeight: FontWeight.w500)),
              Text('$taken/$total Taken',
                  style: const TextStyle(color: Colors.white54, fontSize: 12)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: List.generate(
              total.clamp(0, 12),
              (index) {
                final isTaken = index < taken;
                return Container(
                  margin: const EdgeInsets.only(right: 6),
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isTaken
                        ? Colors.tealAccent.withValues(alpha: 0.2)
                        : Colors.white10,
                    border: Border.all(
                      color: isTaken ? Colors.tealAccent : Colors.white24,
                      width: 1.5,
                    ),
                  ),
                  child: isTaken
                      ? const Icon(Icons.check,
                          size: 12, color: Colors.tealAccent)
                      : null,
                );
              },
            ),
          ),
          if (taken < total) ...[
            const SizedBox(height: 8),
            const Text('Tap to manage',
                style: TextStyle(
                    color: Colors.white38,
                    fontSize: 11,
                    fontStyle: FontStyle.italic)),
          ],
        ],
      ),
    );
  }

  // ── Shared progress bar ────────────────────────────────────────

  Widget _progressBar(
      double progress, List<Color> gradientColors, Color glowColor) {
    return Stack(
      children: [
        Container(
          height: 8,
          decoration: BoxDecoration(
            color: Colors.white10,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        FractionallySizedBox(
          widthFactor: progress,
          child: Container(
            height: 8,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: gradientColors,
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
              borderRadius: BorderRadius.circular(4),
              boxShadow: [
                BoxShadow(
                    color: glowColor.withValues(alpha: 0.4), blurRadius: 8),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
