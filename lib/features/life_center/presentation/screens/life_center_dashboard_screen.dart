import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../application/providers/life_center_providers.dart';
import '../widgets/life_radar_chart_widget.dart';
import '../widgets/vision_timeline_widget.dart';
import '../widgets/strategic_goals_widget.dart';
import '../widgets/character_evolution_widget.dart';
import '../widgets/completed_achievements_widget.dart';
import '../widgets/media_tracker_widget.dart';
import '../widgets/life_insight_widget.dart';
import '../../../../app/drawer/app_drawer.dart';
import '../../../life/screens/lifestyle_activities_screen.dart';

class LifeCenterDashboardScreen extends ConsumerWidget {
  const LifeCenterDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch providers
    final pillarsAsync = ref.watch(lifePillarsProvider);
    final visionsAsync = ref.watch(visionTimelineProvider);
    final goalsByDomain = ref.watch(goalsByDomainProvider);
    final traitsAsync = ref.watch(characterTraitsProvider);
    final achievementsAsync = ref.watch(achievementsProvider);
    final mediaAsync = ref.watch(mediaTrackerProvider);

    // Initial loading check (simplistic)
    if (pillarsAsync.isLoading || visionsAsync.isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      drawer: AppDrawer(),
      appBar: AppBar(
        title: const Text('Life Center'),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () {
               Navigator.push(context, MaterialPageRoute(builder: (_) => LifestyleActivitiesScreen()));
            }, 
            icon: const Icon(Icons.movie_filter_outlined),
            tooltip: 'Lifestyle Hub',
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {},
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
            // Invalidate providers to refresh
            ref.refresh(lifePillarsProvider);
            ref.refresh(visionTimelineProvider);
            ref.refresh(strategicGoalsProvider);
            ref.refresh(characterTraitsProvider);
            ref.refresh(achievementsProvider);
            ref.refresh(mediaTrackerProvider);
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Radar Chart
              _buildSection(
                context, 
                child: pillarsAsync.when(
                  data: (pillars) => LifeRadarChartWidget(pillars: pillars),
                  error: (e, _) => Text('Error: $e'),
                  loading: () => const CircularProgressIndicator(),
                ),
              ),
              
              const SizedBox(height: 24),

              // 7. Insight (Placeholder) - Moving up as requested "Top section ... then Insight" or just put it where it fits best.
              // Request said "AI Insight Placeholder Section" at end, but usually insights are good at top. 
              // I will follow the requested order: Radar -> Vision -> Goals -> Character -> Achievements -> Media -> Insight
              // Wait, the request structure said:
              // 1. Radar
              // 2. Vision
              // 3. Goals
              // 4. Character
              // 5. Achievements
              // 6. Media
              // 7. Insight
              
              // 2. Vision Timeline
               visionsAsync.when(
                  data: (visions) => VisionTimelineWidget(visions: visions),
                  error: (e, _) => Text('Error loading vision: $e'),
                  loading: () => const SizedBox.shrink(),
                ),

              const SizedBox(height: 24),

              // 3. Strategic Goals
              StrategicGoalsWidget(goalsByDomain: goalsByDomain),

              const SizedBox(height: 24),

              // 4. Character Evolution
              traitsAsync.when(
                  data: (traits) => CharacterEvolutionWidget(traits: traits),
                  error: (e, _) => Text('Error loading traits: $e'),
                  loading: () => const SizedBox.shrink(),
              ),

              const SizedBox(height: 24),

              // 5. Completed Achievements
              achievementsAsync.when(
                  data: (achievements) => CompletedAchievementsWidget(achievements: achievements),
                  error: (e, _) => Text('Error loading achievements: $e'),
                  loading: () => const SizedBox.shrink(),
              ),

              const SizedBox(height: 24),

              // 6. Media Tracker
              mediaAsync.when(
                  data: (media) => MediaTrackerWidget(mediaItems: media),
                  error: (e, _) => Text('Error loading media: $e'),
                  loading: () => const SizedBox.shrink(),
              ),
              
              const SizedBox(height: 24),

              // 7. Insight
              const LifeInsightWidget(),

              const SizedBox(height: 48), // Bottom padding
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection(BuildContext context, {required Widget child}) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 300),
      child: child,
    );
  }
}
