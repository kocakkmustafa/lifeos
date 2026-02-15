import 'package:flutter/material.dart';

class AnimatedCounter extends StatefulWidget {
  const AnimatedCounter({
    super.key,
    required this.value,
    required this.reduceMotion,
    this.prefix = '',
    this.suffix = '',
    this.duration = const Duration(milliseconds: 600),
    this.curve = Curves.easeOutCubic,
    this.textStyle,
  });

  final double value;
  final bool reduceMotion;
  final String prefix;
  final String suffix;
  final Duration duration;
  final Curve curve;
  final TextStyle? textStyle;

  @override
  State<AnimatedCounter> createState() => _AnimatedCounterState();
}

class _AnimatedCounterState extends State<AnimatedCounter>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  double _lastValue = 0;

  @override
  void initState() {
    super.initState();
    _lastValue = widget.value;
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _animation = Tween<double>(begin: 0, end: widget.value)
        .animate(CurvedAnimation(parent: _controller, curve: widget.curve));
    _play();
  }

  @override
  void didUpdateWidget(covariant AnimatedCounter oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != _lastValue) {
      _lastValue = widget.value;
      _animation = Tween<double>(begin: 0, end: widget.value)
          .animate(CurvedAnimation(parent: _controller, curve: widget.curve));
      _play();
    }
  }

  void _play() {
    if (widget.reduceMotion) {
      _controller.value = 1;
      return;
    }
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.reduceMotion) {
      return Text(
        '${widget.prefix}${_format(widget.value)}${widget.suffix}',
        style: widget.textStyle,
      );
    }
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, _) {
        return Text(
          '${widget.prefix}${_format(_animation.value)}${widget.suffix}',
          style: widget.textStyle,
        );
      },
    );
  }

  String _format(double v) {
    if (v.abs() >= 1000) return v.toStringAsFixed(0);
    return v.toStringAsFixed(1);
  }
}
