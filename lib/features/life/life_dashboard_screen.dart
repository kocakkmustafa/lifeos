import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/life/providers/life_provider.dart';
import 'package:lifeos/features/life/widgets/meta_score_panel.dart';
import 'package:lifeos/features/life/models/life_models.dart';
import 'screens/vision_detail_screen.dart';
import 'screens/character_detail_screen.dart';
import 'screens/project_detail_screen.dart';
import 'screens/freedom_simulator_screen.dart';
import 'screens/lifestyle_activities_screen.dart';
import '../../app/drawer/app_drawer.dart';

class LifeDashboardScreen extends ConsumerWidget {
  const LifeDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(lifeProvider);

    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(
        title: const Text('Life Center'),
        actions: [
          IconButton(
            onPressed: () {
               Navigator.push(context, MaterialPageRoute(builder: (_) => const LifestyleActivitiesScreen()));
            }, 
            icon: const Icon(Icons.movie_filter_outlined),
            tooltip: 'Lifestyle Hub',
          ),
          IconButton(onPressed: () {}, icon: const Icon(Icons.history)),
        ],
      ),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   // 1. Meta Score Panel (Radar/Grid)
                   GestureDetector(
                     onDoubleTap: () {
                        // Secret shortcut or specific tap area to Freedom Simulator
                        Navigator.push(context, MaterialPageRoute(builder: (_) => FreedomSimulatorScreen(
                          freedomScore: state.freedomScore,
                          currentRunway: state.financialRunwayMonths,
                        )));
                     },
                     child: MetaScorePanel(state: state),
                   ),
                   const SizedBox(height: 24),

                   // 2. Vision Snapshot
                   _buildVisionSnapshot(context, state.visions.firstOrNull),
                   const SizedBox(height: 24),

                   // 3. Active Projects High-Level
                   const Text("Active Projects", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                   const SizedBox(height: 12),
                   ...state.projects.map((p) => GestureDetector(
                     onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => ProjectDetailScreen(project: p)));
                     },
                     child: _buildProjectCard(context, p),
                   )),
                   
                   const SizedBox(height: 24),
                   // 4. Character Traits Snapshot
                   const Text("Character Evolution", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                   const SizedBox(height: 12),
                   Wrap(
                     spacing: 8,
                     runSpacing: 8,
                     children: state.traits.map((t) => ActionChip(
                       onPressed: () {
                         Navigator.push(context, MaterialPageRoute(builder: (_) => CharacterDetailScreen(trait: t)));
                       },
                       label: Text('${t.name} (Lvl ${t.currentLevel})'),
                       backgroundColor: Colors.purple.shade50,
                       side: BorderSide.none,
                     )).toList(),
                   ),

                   const SizedBox(height: 40),
                ],
              ),
            ),
    );
  }

  Widget _buildVisionSnapshot(BuildContext context, LifeVision? vision) {
    if (vision == null) return const SizedBox();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [Colors.purple.shade700, Colors.deepPurple.shade900]),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () {
               Navigator.push(context, MaterialPageRoute(builder: (_) => VisionDetailScreen(vision: vision)));
            },
            child: Row(
              children: [
                Icon(Icons.auto_awesome, color: Colors.amber),
                SizedBox(width: 8),
                Text("3-Year Vision", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(vision.desiredLifestyle, style: const TextStyle(color: Colors.white70)),
          const SizedBox(height: 12),
          LinearProgressIndicator(value: 0.65, backgroundColor: Colors.white10, color: Colors.amber),
          const SizedBox(height: 4),
          const Text("Trajectory: On Track", style: TextStyle(color: Colors.amber, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildProjectCard(BuildContext context, LifeProject project) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircularProgressIndicator(value: project.progress, backgroundColor: Colors.grey.shade100, strokeWidth: 4),
        title: Text(project.title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(project.category.name.toUpperCase(), style: const TextStyle(fontSize: 10)),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}
