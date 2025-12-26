import 'dart:math' as math;

import 'package:flutter/material.dart';

class AnimationScreen extends StatefulWidget {
  const AnimationScreen({super.key});

  @override
  State<AnimationScreen> createState() => _AnimationScreenState();
}

class _AnimationScreenState extends State<AnimationScreen>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late AnimationController _particleController;
  final List<Animation<double>> _menuAnimations = [];
  final int _menuItemCount = 8;

  @override
  void initState() {
    super.initState();
    // Controller for the menu interaction
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    // Controller for the background particles (infinite loop)
    _particleController = AnimationController(
      duration: const Duration(seconds: 20),
      vsync: this,
    )..repeat();

    // Create staggered animations for each menu item
    for (int i = 0; i < _menuItemCount; i++) {
      final start = i * 0.05;
      final end = start + 0.6;
      _menuAnimations.add(
        Tween<double>(begin: 0.0, end: 1.0).animate(
          CurvedAnimation(
            parent: _controller,
            curve: Interval(
              start.clamp(0.0, 1.0),
              end.clamp(0.0, 1.0),
              curve: Curves.elasticOut,
            ),
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _particleController.dispose();
    super.dispose();
  }

  void _toggleMenu() {
    if (_controller.status == AnimationStatus.dismissed) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF101015),
      body: Stack(
        children: [
          // 1. Background Particle Network
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _particleController,
              builder: (context, child) {
                return CustomPaint(
                  painter: ParticleNetworkPainter(_particleController.value),
                );
              },
            ),
          ),
          // 2. Interactive 3D Menu
          Center(
            child: SizedBox(
              width: 300,
              height: 300,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Expanding Menu Items
                  ...List.generate(_menuItemCount, (index) {
                    final angle = (2 * math.pi / _menuItemCount) * index;
                    return AnimatedBuilder(
                      animation: _controller,
                      builder: (context, child) {
                        final value = _menuAnimations[index].value;
                        final radius = 120.0 * value;
                        final x = radius * math.cos(angle);
                        final y = radius * math.sin(angle);

                        return Transform(
                          transform: Matrix4.identity()
                            ..translate(x, y)
                            ..scale(value)
                            ..setEntry(3, 2, 0.001) // Perspective
                            ..rotateZ(value * 2 * math.pi) // Spin
                            ..rotateY(value * math.pi), // Flip
                          alignment: Alignment.center,
                          child: Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              color: Colors
                                  .primaries[index % Colors.primaries.length],
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.primaries[
                                          index % Colors.primaries.length]
                                      .withOpacity(0.6),
                                  blurRadius: 12,
                                  spreadRadius: 2,
                                )
                              ],
                            ),
                            child: const Icon(Icons.widgets,
                                color: Colors.white, size: 20),
                          ),
                        );
                      },
                    );
                  }),
                  // Central Toggle Button
                  GestureDetector(
                    onTap: _toggleMenu,
                    child: AnimatedBuilder(
                      animation: _controller,
                      builder: (context, child) {
                        return Transform.rotate(
                          angle: _controller.value * math.pi / 4,
                          child: Container(
                            width: 70,
                            height: 70,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [
                                  Colors.blueAccent,
                                  Colors.purpleAccent
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.blueAccent.withOpacity(0.4),
                                  blurRadius: 20,
                                  spreadRadius: 5,
                                )
                              ],
                            ),
                            child: const Icon(
                              Icons.add,
                              size: 36,
                              color: Colors.white,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ParticleNetworkPainter extends CustomPainter {
  final double animationValue;
  final int particleCount = 40;

  ParticleNetworkPainter(this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withOpacity(0.3);
    final linePaint = Paint()
      ..color = Colors.cyan.withOpacity(0.15)
      ..strokeWidth = 1.5;

    List<Offset> particles = [];

    // Generate particles based on animation value to create smooth looping motion
    for (int i = 0; i < particleCount; i++) {
      // Use sine/cosine with different offsets to create organic movement
      final offset = i * 13.5;
      final speed = 1.0 + (i % 3);

      final x =
          (math.sin((animationValue * 2 * math.pi * speed) + offset) + 1) /
              2 *
              size.width;
      final y = (math.cos(
                  (animationValue * 2 * math.pi * (speed * 0.5)) + offset * 2) +
              1) /
          2 *
          size.height;

      particles.add(Offset(x, y));
      canvas.drawCircle(Offset(x, y), 3, paint);
    }

    // Draw connections between close particles
    for (int i = 0; i < particleCount; i++) {
      for (int j = i + 1; j < particleCount; j++) {
        final p1 = particles[i];
        final p2 = particles[j];
        final distance = (p1 - p2).distance;

        if (distance < 120) {
          // Fade line based on distance
          final opacity = (1 - (distance / 120)).clamp(0.0, 1.0) * 0.5;
          linePaint.color = Colors.cyan.withOpacity(opacity);
          canvas.drawLine(p1, p2, linePaint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant ParticleNetworkPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue;
  }
}
