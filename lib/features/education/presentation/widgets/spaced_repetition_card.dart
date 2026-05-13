import 'package:flutter/material.dart';

import 'package:lifeos/features/education/domain/services/spaced_repetition_service.dart';
import 'package:lifeos/shared/widgets/glass_card.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';

/// Anki-style card flip review widget.
class SpacedRepetitionReviewCard extends StatefulWidget {
  final ReviewItem item;
  final void Function(ReviewResponse response) onResponse;

  const SpacedRepetitionReviewCard({
    super.key,
    required this.item,
    required this.onResponse,
  });

  @override
  State<SpacedRepetitionReviewCard> createState() =>
      _SpacedRepetitionReviewCardState();
}

class _SpacedRepetitionReviewCardState
    extends State<SpacedRepetitionReviewCard>
    with SingleTickerProviderStateMixin {
  bool _isFlipped = false;
  late AnimationController _flipController;
  late Animation<double> _flipAnimation;

  @override
  void initState() {
    super.initState();
    _flipController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _flipAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _flipController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _flipController.dispose();
    super.dispose();
  }

  void _flip() {
    setState(() => _isFlipped = !_isFlipped);
    if (_isFlipped) {
      _flipController.forward();
    } else {
      _flipController.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: _flip,
            child: AnimatedBuilder(
              listenable: _flipAnimation,
              builder: (context, child) {
                final angle = _flipAnimation.value * 3.14159;
                final isFront = angle < 1.5708;
                return Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.rotationY(angle),
                  child: isFront ? _frontCard() : _backCard(),
                );
              },
            ),
          ),
        ),
        if (_isFlipped) ...[
          const SizedBox(height: 16),
          _responseButtons(),
        ] else ...[
          const SizedBox(height: 16),
          const Text('Tap the card to reveal',
              style: TextStyle(color: Color(0xFF8A887F), fontSize: 13)),
        ],
      ],
    );
  }

  Widget _frontCard() {
    return GlassCard(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.school_outlined,
                color: GlassTheme.accentGreen, size: 40),
            const SizedBox(height: 16),
            Text(
              widget.item.title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Rep #${widget.item.repetitionCount} • '
              'Interval: ${widget.item.intervalDays}d',
              style: const TextStyle(color: Color(0xFF8A887F), fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _backCard() {
    return Transform(
      alignment: Alignment.center,
      transform: Matrix4.rotationY(3.14159),
      child: GlassCard(
        baseColor: GlassTheme.accentGreen.withValues(alpha: 0.1),
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.lightbulb_outline,
                  color: GlassTheme.accentOrange, size: 40),
              const SizedBox(height: 16),
              Text(
                widget.item.description ?? 'No description',
                style: const TextStyle(
                    color: Colors.white, fontSize: 16, height: 1.5),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _responseButtons() {
    return Row(
      children: [
        _responseButton('Again', Color(0xFFA84A3A), ReviewResponse.again),
        const SizedBox(width: 8),
        _responseButton('Hard', GlassTheme.accentOrange, ReviewResponse.hard),
        const SizedBox(width: 8),
        _responseButton('Good', GlassTheme.accentGreen, ReviewResponse.good),
        const SizedBox(width: 8),
        _responseButton('Easy', Color(0xFF6B8E5A), ReviewResponse.easy),
      ],
    );
  }

  Widget _responseButton(
      String label, Color color, ReviewResponse response) {
    return Expanded(
      child: FilledButton(
        onPressed: () {
          widget.onResponse(response);
          setState(() => _isFlipped = false);
          _flipController.reverse();
        },
        style: FilledButton.styleFrom(
          backgroundColor: color.withValues(alpha: 0.3),
          foregroundColor: color,
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12)),
        ),
        child: Text(label,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
      ),
    );
  }
}

/// Helper to use AnimatedBuilder pattern.
class AnimatedBuilder extends AnimatedWidget {
  final Widget Function(BuildContext, Widget?) builder;

  const AnimatedBuilder({
    super.key,
    required super.listenable,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) => builder(context, null);
}
