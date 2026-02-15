import 'package:flutter/material.dart';

class AnimatedReveal extends StatefulWidget {
  const AnimatedReveal({
    super.key,
    required this.child,
    required this.reduceMotion,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 240),
    this.offsetY = 8,
  });

  final Widget child;
  final bool reduceMotion;
  final Duration delay;
  final Duration duration;
  final double offsetY;

  @override
  State<AnimatedReveal> createState() => _AnimatedRevealState();
}

class _AnimatedRevealState extends State<AnimatedReveal>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacity;
  late Animation<double> _offset;
  bool _played = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _opacity = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _offset = Tween<double>(begin: widget.offsetY, end: 0)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _play();
  }

  void _play() async {
    if (_played || widget.reduceMotion) {
      _controller.value = 1;
      return;
    }
    _played = true;
    if (widget.delay != Duration.zero) {
      await Future.delayed(widget.delay);
      if (!mounted) return;
    }
    _controller.forward(from: 0);
  }

  @override
  void didUpdateWidget(covariant AnimatedReveal oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.reduceMotion) {
      _controller.value = 1;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.reduceMotion) return widget.child;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Opacity(
          opacity: _opacity.value,
          child: Transform.translate(
            offset: Offset(0, _offset.value),
            child: child,
          ),
        );
      },
      child: widget.child,
    );
  }
}
