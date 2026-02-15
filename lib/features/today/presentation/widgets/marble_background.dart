import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';

class MarbleBackground extends StatefulWidget {
  final Widget? child;
  
  const MarbleBackground({super.key, this.child});

  @override
  State<MarbleBackground> createState() => _MarbleBackgroundState();
}

class _MarbleBackgroundState extends State<MarbleBackground> with SingleTickerProviderStateMixin {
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
        // Base Deep Black/Navy
        Container(color: const Color(0xFF050505)),
        
        // Animated Orbs (The "Marble" veins)
        AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Stack(
              children: [
                // Top Right - Teal/Blue Glow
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
                          const Color(0xFF1A3A3A).withOpacity(0.4), // Dark Teal
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.7],
                      ),
                    ),
                  ),
                ),
                
                // Bottom Left - Purple/Indigo Glow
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
                          const Color(0xFF2A1A3A).withOpacity(0.3), // Dark Purple
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.7],
                      ),
                    ),
                  ),
                ),
                
                 // Center Moving - Subtle White/Blue
                Positioned(
                  top: MediaQuery.of(context).size.height * 0.3 + (sin(_controller.value * pi) * 100),
                  left: MediaQuery.of(context).size.width * 0.2 + (cos(_controller.value * pi) * 50),
                  width: 400,
                  height: 400,
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          const Color(0xFF203040).withOpacity(0.2), // Slate Blue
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
