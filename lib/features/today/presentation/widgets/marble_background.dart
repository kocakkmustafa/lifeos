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
      duration: const Duration(seconds: 25),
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
        // Base navy/charcoal
        Container(color: GlassTheme.bgPrimary),

        // Animated Orbs — soft, warm tones
        AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Stack(
              children: [
                // Top Right — Teal glow
                Positioned(
                  top: -120 + (sin(_controller.value * 2 * pi) * 40),
                  right: -80 + (cos(_controller.value * 2 * pi) * 25),
                  width: 450,
                  height: 450,
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          GlassTheme.primary.withValues(alpha: 0.12),
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.7],
                      ),
                    ),
                  ),
                ),

                // Bottom Left — Coral glow
                Positioned(
                  bottom: -140 + (cos(_controller.value * 2 * pi) * 50),
                  left: -60 + (sin(_controller.value * 2 * pi) * 30),
                  width: 500,
                  height: 500,
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          GlassTheme.secondary.withValues(alpha: 0.08),
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.7],
                      ),
                    ),
                  ),
                ),

                // Center Moving — Purple hint
                Positioned(
                  top: MediaQuery.of(context).size.height * 0.35 +
                      (sin(_controller.value * pi) * 80),
                  left: MediaQuery.of(context).size.width * 0.25 +
                      (cos(_controller.value * pi) * 40),
                  width: 350,
                  height: 350,
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          GlassTheme.lifeColor.withValues(alpha: 0.06),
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

        // Blur mesh to fuse the orbs
        Positioned.fill(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 70, sigmaY: 70),
            child: Container(color: Colors.transparent),
          ),
        ),

        // Content
        if (widget.child != null) widget.child!,
      ],
    );
  }
}
