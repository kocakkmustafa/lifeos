import 'package:flutter/material.dart';

class LifeInsightWidget extends StatelessWidget {
  const LifeInsightWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 24),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Theme.of(context).colorScheme.primary.withOpacity(0.3)),
      ),
      child: Row(
        children: [
           Icon(Icons.lightbulb_outline, color: Theme.of(context).colorScheme.primary),
           const SizedBox(width: 16),
           const Expanded(
             child: Text(
               "Insight: You are progressing faster in Growth compared to Discipline. Consider adding a habit for consistency.",
               style: TextStyle(fontStyle: FontStyle.italic),
             ),
           ),
        ],
      ),
    );
  }
}
