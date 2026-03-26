import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';

import 'package:lifeos/shared/theme/glass_theme.dart';

class MarbleBackground extends StatefulWidget {
  final Widget? child;

  const MarbleBackground({super.key, this.child});

  @override
  State<MarbleBackground> createState() => _MarbleBackgroundState();
}

class _MarbleBackgroundState extends State<MarbleBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 20),
      vsync: this,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Base Deep Black
        Container(color: GlassTheme.black),

        // Animated Orbs (Soft light transitions in Dark Green)
        AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Stack(
              children: [
                // Top Right - Dark Green Glow
                Positioned(
                  top: -100 + (sin(_controller.value * 2 * pi) * 50),
                  right: -100 + (cos(_controller.value * 2 * pi) * 30),
                  width: 500,
                  height: 500,
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          GlassTheme.darkGreen.withValues(alpha: 0.5),
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.7],
                      ),
                    ),
                  ),
                ),

                // Bottom Left - Accent Green Glow
                Positioned(
                  bottom: -150 + (cos(_controller.value * 2 * pi) * 60),
                  left: -50 + (sin(_controller.value * 2 * pi) * 40),
                  width: 600,
                  height: 600,
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          GlassTheme.accentGreen.withValues(alpha: 0.15),
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.7],
                      ),
                    ),
                  ),
                ),

                // Center Moving - Subtle Dark Green
                Positioned(
                  top: MediaQuery.of(context).size.height * 0.3 +
                      (sin(_controller.value * pi) * 100),
                  left: MediaQuery.of(context).size.width * 0.2 +
                      (cos(_controller.value * pi) * 50),
                  width: 400,
                  height: 400,
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          GlassTheme.darkGreen.withValues(alpha: 0.4),
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.8],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),

        // Blur Mesh to fuse them
        Positioned.fill(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 60, sigmaY: 60),
            child: Container(color: Colors.transparent),
          ),
        ),

        // Content
        if (widget.child != null) widget.child!,
      ],
    );
  }
}
