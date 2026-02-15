import 'package:flutter/material.dart';

class AnimatedProgressBar extends StatelessWidget {
  const AnimatedProgressBar({
    super.key,
    required this.value,
    required this.color,
    required this.reduceMotion,
    this.duration = const Duration(milliseconds: 600),
  });

  final double value;
  final Color color;
  final bool reduceMotion;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    if (reduceMotion) {
      return LinearProgressIndicator(
        value: value.clamp(0, 1),
        color: color,
        backgroundColor: color.withOpacity(0.15),
      );
    }
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value),
      duration: duration,
      builder: (context, v, _) {
        return LinearProgressIndicator(
          value: v.clamp(0, 1),
          color: color,
          backgroundColor: color.withOpacity(0.15),
        );
      },
    );
  }
}
