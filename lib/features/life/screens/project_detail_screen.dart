import 'package:flutter/material.dart';
import 'package:lifeos/features/life/models/life_models.dart';

class ProjectDetailScreen extends StatelessWidget {
  final LifeProject project;

  const ProjectDetailScreen({super.key, required this.project});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: Text(project.title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Color(0xFF5A6B8E),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Color(0xFF5A6B8E)),
              ),
              child: Row(
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      CircularProgressIndicator(
                          value: project.progress,
                          strokeWidth: 8,
                          backgroundColor: Colors.white,
                          color: Color(0xFF5A6B8E)),
                      Text("${(project.progress * 100).toInt()}%",
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 12)),
                    ],
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("Status",
                            style: TextStyle(color: Color(0xFF8A887F), fontSize: 12)),
                        Text(project.isCompleted ? "Completed" : "In Progress",
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 16)),
                        if (project.deadline != null)
                          Text(
                              "Deadline: ${project.deadline!.toString().split(' ')[0]}",
                              style: TextStyle(
                                  color: Color(0xFF5A6B8E), fontSize: 12)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Milestones
            const Text("Milestones",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            if (project.milestones.isEmpty) ...[
              // Mock Milestones if empty for UI demo
              _buildMilestone(true, "Research phase completed"),
              _buildMilestone(true, "Prototype validated"),
              _buildMilestone(false, "Launch MVP"),
              _buildMilestone(false, "Scale to 100 users"),
            ] else
              ...project.milestones.map((m) => _buildMilestone(false, m)),

            const SizedBox(height: 32),
            // Resources
            const Text("Resources Required",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            const ListTile(
                leading: Icon(Icons.attach_money),
                title: Text("\$5,000 Budget"),
                dense: true),
            const ListTile(
                leading: Icon(Icons.timer),
                title: Text("10 hours / week"),
                dense: true),
          ],
        ),
      ),
    );
  }

  Widget _buildMilestone(bool isDone, String title) {
    return ListTile(
      leading: Icon(isDone ? Icons.check_circle : Icons.radio_button_unchecked,
          color: isDone ? Color(0xFF6B8E5A) : Color(0xFF8A887F)),
      title: Text(title,
          style: TextStyle(
              decoration: isDone ? TextDecoration.lineThrough : null,
              color: isDone ? Color(0xFF8A887F) : Color(0xFF1F1E1B))),
      dense: true,
    );
  }
}
