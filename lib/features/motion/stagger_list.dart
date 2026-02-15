import 'package:flutter/material.dart';

import 'animated_reveal.dart';

class StaggerListReveal extends StatelessWidget {
  const StaggerListReveal({
    super.key,
    required this.children,
    required this.reduceMotion,
    this.stagger = const Duration(milliseconds: 40),
  });

  final List<Widget> children;
  final bool reduceMotion;
  final Duration stagger;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (int i = 0; i < children.length; i++)
          AnimatedReveal(
            reduceMotion: reduceMotion,
            delay: Duration(milliseconds: stagger.inMilliseconds * i),
            child: children[i],
          ),
      ],
    );
  }
}
