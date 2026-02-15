import 'package:flutter/material.dart';
import '../../domain/models/character_trait_model.dart';
import '../../../life/screens/character_detail_screen.dart';
import '../../../life/models/life_models.dart' as legacy;

class CharacterEvolutionWidget extends StatefulWidget {
  final List<CharacterTrait> traits;

  const CharacterEvolutionWidget({
    super.key,
    required this.traits,
  });

  @override
  State<CharacterEvolutionWidget> createState() => _CharacterEvolutionWidgetState();
}

class _CharacterEvolutionWidgetState extends State<CharacterEvolutionWidget> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    if (widget.traits.isEmpty) {
      return const SizedBox.shrink();
    }

    final displayedTraits = _isExpanded ? widget.traits : widget.traits.take(3).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "Character Evolution",
              style: Theme.of(context).textTheme.titleLarge,
            ),
             if (widget.traits.length > 3)
              TextButton(
                onPressed: () {
                  setState(() {
                    _isExpanded = !_isExpanded;
                  });
                },
                child: Text(_isExpanded ? "Show Less" : "See All"),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: displayedTraits.map((trait) => _buildTraitChip(trait)).toList(),
        ),
      ],
    );
  }

  Widget _buildTraitChip(CharacterTrait trait) {
    final isMastered = trait.status == 'mastered';
    return ActionChip(
      onPressed: () {
        // Adapt to legacy CharacterTrait
        final legacyTrait = legacy.CharacterTrait(
          id: trait.id,
          name: trait.name,
          currentLevel: trait.level,
          targetLevel: 10,
          // progress: trait.level / 10.0, // Calculated getter in legacy
          description: "Enhance your ${trait.name} through daily practice.", // visual placeholder
          linkedHabits: [],
        );
        Navigator.push(context, MaterialPageRoute(builder: (_) => CharacterDetailScreen(trait: legacyTrait)));
      },
      avatar: CircleAvatar(
        backgroundColor: Colors.white24,
        radius: 10,
        child: Text(
          "${trait.level}",
          style: const TextStyle(fontSize: 10, color: Colors.white),
        ),
      ),
      label: Text(trait.name),
      backgroundColor: isMastered ? Colors.amber.shade700 : Theme.of(context).colorScheme.primaryContainer,
      labelStyle: TextStyle(
        color: isMastered ? Colors.black : Theme.of(context).colorScheme.onPrimaryContainer,
        fontWeight: FontWeight.bold,
      ),
      side: BorderSide.none,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    );
  }
}
