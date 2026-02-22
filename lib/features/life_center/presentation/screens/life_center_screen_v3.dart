import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../home/domain/aggregators/strategic_aggregator.dart';
import '../../../home/presentation/widgets/glass_container.dart';
import '../widgets/v3/identity_radar_chart.dart';
import '../widgets/v3/vision_architecture_card.dart';
import '../widgets/v3/vision_architecture_card.dart';
import '../widgets/v3/strategic_pull_card.dart';
import '../widgets/v3/gap_analysis_card.dart';
import '../widgets/v3/future_projection_card.dart';
import '../widgets/v3/character_evolution_card.dart';
import '../widgets/v3/trophy_room_card.dart';
import '../widgets/v3/meta_performance_graph.dart';
import '../widgets/v3/weekly_review_card.dart';
import '../widgets/v3/premium_lock_overlay.dart';
import '../widgets/v3/scientific_sources_modal.dart';
import '../widgets/v3/scientific_incomplete_banner.dart';
import 'scientific_onboarding_wizard.dart';

class LifeCenterScreenV3 extends ConsumerWidget {
  const LifeCenterScreenV3({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strategicAsync = ref.watch(strategicSummaryProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF0F1115),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('LIFE CENTER', style: TextStyle(fontSize: 12, letterSpacing: 2, color: Colors.white54)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.science_outlined, color: Colors.white54, size: 20),
            onPressed: () {
              showModalBottomSheet(
                context: context,
                backgroundColor: Colors.transparent,
                isScrollControlled: true,
                builder: (context) => const ScientificSourcesModal(),
              );
            },
          ),
        ],
      ),
      extendBodyBehindAppBar: true,
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.topLeft,
            radius: 1.5,
            colors: [
              Color(0xFF2E1065), // Deep Violet
              Color(0xFF0F1115),
            ],
          ),
        ),
        child: strategicAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, stack) => Center(child: Text('Error: $e')),
          data: (data) => SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
            child: SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                   // 0. Incomplete Banner
                   ScientificIncompleteBanner(
                     completenessPercentage: data.life.scientificProfile.completenessPercentage,
                     onTap: () {
                        // Navigate to Onboarding
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const ScientificOnboardingWizard()),
                        );
                     },
                   ),

                   // 1. Identity Radar V3
                   // 1. LifeOS Index & Identity Radar (Side-by-Side)
                   GlassContainer(
                     child: Padding(
                       padding: const EdgeInsets.all(20.0),
                       child: Row(
                         children: [
                           // LEFT: LifeOS Index Score
                           Expanded(
                             flex: 4,
                             child: Column(
                               crossAxisAlignment: CrossAxisAlignment.start,
                               children: [
                                 Text(
                                   'LIFE OS INDEX',
                                   style: TextStyle(
                                     color: Colors.white.withValues(alpha: 0.5),
                                     fontSize: 10,
                                     letterSpacing: 1.5,
                                     fontWeight: FontWeight.bold,
                                   ),
                                 ),
                                 const SizedBox(height: 8),
                                 Text(
                                   data.life.lifeOsIndex.toString(),
                                   style: const TextStyle(
                                     color: Colors.white,
                                     fontSize: 48,
                                     fontWeight: FontWeight.bold,
                                     height: 1.0,
                                   ),
                                 ),
                                 const SizedBox(height: 8),
                                 // Weekly Change
                                 Container(
                                   padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                   decoration: BoxDecoration(
                                     color: (data.life.lifeOsIndexWeeklyChange >= 0 
                                         ? Colors.greenAccent 
                                         : Colors.redAccent).withValues(alpha: 0.1),
                                     borderRadius: BorderRadius.circular(8),
                                   ),
                                   child: Row(
                                     mainAxisSize: MainAxisSize.min,
                                     children: [
                                       Icon(
                                         data.life.lifeOsIndexWeeklyChange >= 0 ? Icons.arrow_upward : Icons.arrow_downward,
                                         color: data.life.lifeOsIndexWeeklyChange >= 0 ? Colors.greenAccent : Colors.redAccent,
                                         size: 12,
                                       ),
                                       const SizedBox(width: 4),
                                       Text(
                                         '${data.life.lifeOsIndexWeeklyChange.abs()}%',
                                         style: TextStyle(
                                           color: data.life.lifeOsIndexWeeklyChange >= 0 ? Colors.greenAccent : Colors.redAccent,
                                           fontSize: 12,
                                           fontWeight: FontWeight.bold,
                                         ),
                                       ),
                                     ],
                                   ),
                                 ),
                                 
                                 // Partial Calibration Badge
                                 if (data.life.scientificProfile.completenessPercentage < 1.0) ...[
                                   const SizedBox(height: 16),
                                   Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                                      decoration: BoxDecoration(
                                        color: Colors.orangeAccent.withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(6),
                                        border: Border.all(color: Colors.orangeAccent.withValues(alpha: 0.3)),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(Icons.info_outline, color: Colors.orangeAccent, size: 12),
                                          const SizedBox(width: 6),
                                          const Flexible(
                                            child: Text(
                                              'Partial\nCalibration', 
                                              style: TextStyle(color: Colors.orangeAccent, fontSize: 10, height: 1.2),
                                            ),
                                          ),
                                        ],
                                      ),
                                   ),
                                 ],
                               ],
                             ),
                           ),
                           
                           // RIGHT: Radar Chart
                           Expanded(
                             flex: 6,
                             child: SizedBox(
                               height: 180,
                               child: IdentityRadarChart(
                                 data: data.radarData,
                                 lifeOsIndex: data.life.lifeOsIndex,
                                 weeklyChange: data.life.lifeOsIndexWeeklyChange,
                               ),
                             ),
                           ),
                         ],
                       ),
                     ),
                   ),
                   
                   const SizedBox(height: 24),
                   
                   // 2. Vision Architecture
                   VisionArchitectureCard(goals: data.life.longTermGoals),
                   
                   const SizedBox(height: 24),

                   // 3. Strategic Pull System
                   StrategicPullCard(milestones: data.milestones),
                   
                   const SizedBox(height: 24),

                   // 4. Gap Analysis (Premium)
                   PremiumLockOverlay(
                     isLocked: true, // TODO: Connect to PaywallService
                     featureName: 'Gap Analysis',
                     child: GapAnalysisCard(data: data.life.gapAnalysis),
                   ),

                   const SizedBox(height: 24),

                   // 5. Future Simulator (Premium)
                   PremiumLockOverlay(
                     isLocked: true, // TODO: Connect to PaywallService
                     featureName: 'Future Simulator',
                     child: FutureProjectionCard(projections: data.futureProjections),
                   ),

                   const SizedBox(height: 24),

                   // 6. Character Evolution
                   CharacterEvolutionCard(traits: data.characterTraits),

                   const SizedBox(height: 24),

                   // 7. Trophy Room (Premium)
                   PremiumLockOverlay(
                     isLocked: false, // Semi-locked internally
                     featureName: 'Trophy Room',
                     child: TrophyRoomCard(achievements: data.achievements),
                   ),

                   const SizedBox(height: 24),

                   // 8. Meta Performance Graph (Premium)
                   PremiumLockOverlay(
                     isLocked: false, 
                     featureName: 'Meta Performance',
                     child: MetaPerformanceGraph(history: data.lifeOsIndexHistory),
                   ),
                   
                   const SizedBox(height: 24),

                   // 9. Strategic Weekly Review (Premium)
                   WeeklyReviewCard(
                     report: data.weeklyReview,
                     isLocked: false,
                     onUnlock: () {
                       // TODO: Navigate to Paywall
                     },
                   ),

                   const SizedBox(height: 48), // Bottom padding

                   // TODO: Other Engines...
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
