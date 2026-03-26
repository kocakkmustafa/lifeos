import 'dart:ui';
import 'package:flutter/material.dart';

class AnimatedLaunchpadCard extends StatefulWidget {
  final String title;
  final String microStatus;
  final IconData icon;
  final Color baseColor;
  final VoidCallback onTap;
  final int index; // For staggered animation

  const AnimatedLaunchpadCard({
    super.key,
    required this.title,
    required this.microStatus,
    required this.icon,
    required this.baseColor,
    required this.onTap,
    required this.index,
  });

  @override
  State<AnimatedLaunchpadCard> createState() => _AnimatedLaunchpadCardState();
}

class _AnimatedLaunchpadCardState extends State<AnimatedLaunchpadCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.96).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    if (mounted) _controller.forward();
  }

  void _onTapUp(TapUpDetails details) {
    if (mounted) _controller.reverse();
    widget.onTap();
  }

  void _onTapCancel() {
    if (mounted) _controller.reverse();
  }

  @override
  Widget build(BuildContext context) {
    // Respect system 'Reduce Motion' settings.
    final reduceMotion = MediaQuery.of(context).disableAnimations;

    Widget cardContent = ScaleTransition(
      scale: reduceMotion ? const AlwaysStoppedAnimation(1.0) : _scaleAnimation,
      child: MouseRegion(
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: GestureDetector(
          onTapDown: _onTapDown,
          onTapUp: _onTapUp,
          onTapCancel: _onTapCancel,
          behavior: HitTestBehavior.opaque,
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              color: const Color(0xFF1A1D24).withValues(alpha: 0.6),
              border: Border.all(
                color:
                    widget.baseColor.withValues(alpha: _isHovered ? 0.5 : 0.2),
                width: 1,
              ),
              boxShadow: _isHovered
                  ? [
                      BoxShadow(
                        color: widget.baseColor.withValues(alpha: 0.2),
                        blurRadius: 20,
                        spreadRadius: -5,
                      )
                    ]
                  : null,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: widget.baseColor.withValues(alpha: 0.15),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(widget.icon,
                              color: widget.baseColor, size: 28),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: widget.baseColor.withValues(alpha: 0.5),
                          size: 24,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.title,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          widget.microStatus,
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.white.withValues(alpha: 0.7),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );

    // If reduce motion is on, skip the staggered fade/slide entirely
    if (reduceMotion) {
      return cardContent;
    }

    // Wrap in a staggered builder for the appear animation
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 600),
      // Delay stagger based on index
      curve: Interval((widget.index * 0.1).clamp(0.0, 1.0), 1.0,
          curve: Curves.easeOutCubic),
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 30 * (1 - value)),
            child: child,
          ),
        );
      },
      child: cardContent,
    );
  }
}
