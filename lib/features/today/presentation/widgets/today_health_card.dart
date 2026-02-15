import 'package:flutter/material.dart';
import '../../domain/models/daily_models.dart';
import '../../../common/presentation/widgets/dark_card.dart';
import '../modals/fitness_modal.dart';
import '../modals/diet_modal.dart';
import '../modals/sleep_modal.dart';
import '../modals/stress_modal.dart';
import '../modals/meds_modal.dart';

class TodayHealthCard extends StatelessWidget {
  final DailyHealthData data;

  const TodayHealthCard({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return DarkCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              const Icon(Icons.favorite, color: Colors.redAccent, size: 20),
              const SizedBox(width: 8),
              const Text('HEALTH', style: TextStyle(color: Colors.white70, fontSize: 12, letterSpacing: 1.5, fontWeight: FontWeight.bold)),
              const Spacer(),
              Text('Today', style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 12)),
            ],
          ),
          const SizedBox(height: 16),

          // 1. Fitness Section
          _buildFitnessSection(context),
          const Divider(color: Colors.white10, height: 24),

          // 2. Diet Section
          _buildDietSection(context),
          const Divider(color: Colors.white10, height: 24),

          // 3. Sleep & Stress Row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _buildSleepSection(context)),
              const SizedBox(width: 16),
              Expanded(child: _buildStressSection(context)),
            ],
          ),
          const Divider(color: Colors.white10, height: 24),

          // 4. Meds Section
          _buildMedsSection(context),
        ],
      ),
    );
  }

  Widget _buildFitnessSection(BuildContext context) {
    return GestureDetector(
      onTap: () {
        showModalBottomSheet(
          context: context,
          backgroundColor: Colors.transparent,
          isScrollControlled: true, // Needed for Expanded to work with height constraints
          builder: (context) => SizedBox(
            height: MediaQuery.of(context).size.height * 0.7,
            child: const FitnessModal(),
          ),
        );
      },
      child: Row(
        children: [
          SizedBox(
            width: 50,
            height: 50,
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.orangeAccent.withValues(alpha: 0.3),
                    blurRadius: 12,
                    spreadRadius: -2,
                  ),
                ],
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CircularProgressIndicator(
                    value: data.fitnessProgress,
                    backgroundColor: Colors.white10,
                    color: Colors.orangeAccent,
                    strokeWidth: 4,
                  ),
                  Icon(
                    data.isFitnessCompleted ? Icons.check : Icons.fitness_center,
                    color: data.isFitnessCompleted ? Colors.orangeAccent : Colors.white54,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(data.fitnessProgramName, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 15)),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      data.isFitnessCompleted ? 'Completed' : 'Tap to View',
                      style: TextStyle(
                        color: data.isFitnessCompleted ? Colors.greenAccent : Colors.orangeAccent,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (data.cardioDurationMinutes > 0)
                      Text('+ ${data.cardioDurationMinutes}m Cardio', style: const TextStyle(color: Colors.blueAccent, fontSize: 11)),
                  ],
                )
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: Colors.white24, size: 20),
        ],
      ),
    );
  }

  Widget _buildDietSection(BuildContext context) {
    return GestureDetector(
      onTap: () {
        showModalBottomSheet(
          context: context,
          backgroundColor: Colors.transparent,
          isScrollControlled: true,
          builder: (context) => SizedBox(
            height: MediaQuery.of(context).size.height * 0.75, // Taller for lists
            child: const DietModal(),
          ),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Diet & Hydration', style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w500)),
              Row(
                children: [
                   const Icon(Icons.water_drop, size: 12, color: Colors.blueAccent),
                   const SizedBox(width: 4),
                   Text('${data.waterIntakeMl.effective(0)} ml', style: const TextStyle(color: Colors.blueAccent, fontSize: 12)),
                   const SizedBox(width: 8),
                   Text('${data.caloriesRemaining} kcal left', style: const TextStyle(color: Colors.white54, fontSize: 12)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Stack(
            children: [
              Container(
                height: 8,
                decoration: BoxDecoration(
                  color: Colors.white10,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              FractionallySizedBox(
                widthFactor: data.dietProgress.clamp(0.0, 1.0),
                child: Container(
                  height: 8,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Colors.greenAccent, Colors.tealAccent],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                    borderRadius: BorderRadius.circular(4),
                    boxShadow: [BoxShadow(color: Colors.greenAccent.withValues(alpha: 0.4), blurRadius: 8)],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('${data.caloriesConsumed.effective(0)} / ${data.caloriesGoal} kcal', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
              Text('Next: ${data.nextMeal}', style: const TextStyle(color: Colors.white70, fontSize: 12)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSleepSection(BuildContext context) {
    return GestureDetector(
      onTap: () {
         showModalBottomSheet(
          context: context,
          backgroundColor: Colors.transparent,
          isScrollControlled: true,
          builder: (context) => SizedBox(
            height: MediaQuery.of(context).size.height * 0.6,
            child: const SleepModal(),
          ),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Sleep', style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          Text('${data.sleepDuration.effective(0.0)}h', style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(
            data.sleepTargetMet ? 'Target Met' : 'Below Target',
            style: TextStyle(
              color: data.sleepTargetMet ? Colors.blueAccent : Colors.amberAccent,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStressSection(BuildContext context) {
    // Simple mock radial for stress
    Color stressColor = Colors.greenAccent;
    if (data.stress.score > 40) stressColor = Colors.amberAccent;
    if (data.stress.score > 70) stressColor = Colors.redAccent;

    return GestureDetector(
      onTap: () {
        showModalBottomSheet(
          context: context,
          backgroundColor: Colors.transparent,
          isScrollControlled: true,
          builder: (context) => SizedBox(
            height: MediaQuery.of(context).size.height * 0.6,
            child: const StressModal(),
          ),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Stress Index', style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w500)),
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
                        value: data.stress.score / 100,
                        backgroundColor: Colors.white10,
                        color: stressColor,
                        strokeWidth: 4,
                      ),
                      Text('${data.stress.score}', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data.stress.label,
                    style: TextStyle(color: stressColor, fontSize: 13, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMedsSection(BuildContext context) {
    return GestureDetector(
      onTap: () {
        showModalBottomSheet(
          context: context,
          backgroundColor: Colors.transparent,
          isScrollControlled: true,
          builder: (context) => SizedBox(
            height: MediaQuery.of(context).size.height * 0.5,
            child: const MedsModal(),
          ),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Meds & Supplements', style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w500)),
              Text('${data.medsTaken}/${data.medsTotal} Taken', style: const TextStyle(color: Colors.white54, fontSize: 12)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: List.generate(data.medsTotal, (index) {
              final isTaken = index < data.medsTaken;
              return Container(
                margin: const EdgeInsets.only(right: 8),
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isTaken ? Colors.tealAccent.withValues(alpha: 0.2) : Colors.white10,
                  border: Border.all(
                    color: isTaken ? Colors.tealAccent : Colors.white24,
                    width: 1.5,
                  ),
                ),
                child: isTaken ? const Icon(Icons.check, size: 14, color: Colors.tealAccent) : null,
              );
            }),
          ),
          if (data.meds.any((m) => !m.isTaken)) ...[
             const SizedBox(height: 8),
             Text(
               'Tap to manage',
               style: const TextStyle(color: Colors.white38, fontSize: 11, fontStyle: FontStyle.italic),
             ),
          ],
        ],
      ),
    );
  }
}
