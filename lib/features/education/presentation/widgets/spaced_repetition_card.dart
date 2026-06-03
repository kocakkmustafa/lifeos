import 'package:flutter/material.dart';

import 'package:lifeos/features/education/domain/services/spaced_repetition_service.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/l10n/app_localizations.dart';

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
                  child: isFront ? _frontCard(context) : _backCard(context),
                );
              },
            ),
          ),
        ),
        if (_isFlipped) ...[
          const SizedBox(height: 16),
          _responseButtons(),
        ] else ...[
          const SizedBox(height: 12),
          Text(AppLocalizations.of(context)!.educationSrcTapToReveal,
              style: LifeType.caption(context)),
        ],
      ],
    );
  }

  Widget _frontCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: LifeTokens.bgInset,
        borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
        border: Border.all(color: LifeTokens.line),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.school_outlined,
                color: LifeTokens.accent, size: 36),
            const SizedBox(height: 14),
            Text(
              widget.item.title,
              style: LifeType.h2(context).copyWith(fontSize: 18),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              AppLocalizations.of(context)!.educationSrcRepetitionInterval(widget.item.repetitionCount, widget.item.intervalDays),
              style: LifeType.numCaption(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _backCard(BuildContext context) {
    return Transform(
      alignment: Alignment.center,
      transform: Matrix4.rotationY(3.14159),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: LifeTokens.accentSoft.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
          border: Border.all(color: LifeTokens.accent),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.lightbulb_outline,
                  color: LifeTokens.warning, size: 36),
              const SizedBox(height: 14),
              Text(
                widget.item.description ?? AppLocalizations.of(context)!.educationSrcNoDescription,
                style: LifeType.body(context),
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
        _responseButton(AppLocalizations.of(context)!.educationSrcResponseAgain, LifeTokens.danger, ReviewResponse.again),
        const SizedBox(width: 8),
        _responseButton(AppLocalizations.of(context)!.educationSrcResponseHard, LifeTokens.warning, ReviewResponse.hard),
        const SizedBox(width: 8),
        _responseButton(AppLocalizations.of(context)!.educationSrcResponseGood, LifeTokens.accent, ReviewResponse.good),
        const SizedBox(width: 8),
        _responseButton(AppLocalizations.of(context)!.educationSrcResponseEasy, LifeTokens.success, ReviewResponse.easy),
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
          backgroundColor: color.withValues(alpha: 0.18),
          foregroundColor: color,
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(LifeTokens.radiusInput)),
        ),
        child: Text(label,
            style: const TextStyle(
                fontSize: 13, fontWeight: FontWeight.w600)),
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
