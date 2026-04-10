import 'package:flutter/material.dart';

import '../constants/animations.dart';
import '../theme/app_text_styles.dart';

/// Widget that animates number changes with a counting up/down effect.
class AnimatedCounter extends StatelessWidget {
  const AnimatedCounter({
    super.key,
    required this.value,
    this.style,
    this.decimalPlaces = 0,
    this.duration = kStandardDuration,
  });

  final double value;
  final TextStyle? style;
  final int decimalPlaces;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: value),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (context, animatedValue, child) {
        return Text(
          animatedValue.toStringAsFixed(decimalPlaces),
          style: style ?? AppTextStyles.headlineLarge,
        );
      },
    );
  }
}
