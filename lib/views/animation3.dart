import 'dart:math' as math;

import 'package:flutter/material.dart';

class Animation3Screen extends StatefulWidget {
  const Animation3Screen({super.key});

  @override
  State<Animation3Screen> createState() => _Animation3ScreenState();
}

class _Animation3ScreenState extends State<Animation3Screen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 60),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: InteractiveViewer(
        minScale: 0.5,
        maxScale: 4.0,
        boundaryMargin: const EdgeInsets.all(double.infinity),
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return CustomPaint(
              painter: SolarSystemPainter(_controller.value),
              size: Size.infinite,
            );
          },
        ),
      ),
    );
  }
}

class SolarSystemPainter extends CustomPainter {
  final double time;

  SolarSystemPainter(this.time);

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final minDimension = math.min(size.width, size.height);
    final scale = minDimension / 800; // Base scale for responsiveness

    // 1. Draw Galaxy Background (Stars)
    _drawStars(canvas, size);

    // 2. Draw Sun
    _drawSun(canvas, center, scale);

    // 3. Draw Planets
    // Data: distance, speed (relative), size, color
    final planets = [
      _PlanetData(60, 4.1, 4, Colors.grey), // Mercury
      _PlanetData(90, 1.6, 8, const Color(0xFFE0C090)), // Venus
      _PlanetData(130, 1.0, 9, Colors.blue), // Earth
      _PlanetData(170, 0.53, 7, Colors.redAccent), // Mars
      _PlanetData(260, 0.08, 25, const Color(0xFFD4A373)), // Jupiter
      _PlanetData(340, 0.03, 22, const Color(0xFFF4E4BA),
          hasRings: true), // Saturn
      _PlanetData(410, 0.01, 15, const Color(0xFFAEEEEE)), // Uranus
      _PlanetData(470, 0.006, 14, const Color(0xFF5D8AA8)), // Neptune
    ];

    for (var planet in planets) {
      _drawPlanet(canvas, center, planet, scale);
    }
  }

  void _drawStars(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white;
    final starRandom = math.Random(42); // Fixed seed for static stars

    for (int i = 0; i < 300; i++) {
      final x = starRandom.nextDouble() * size.width;
      final y = starRandom.nextDouble() * size.height;
      final brightness = starRandom.nextDouble();
      paint.color = Colors.white.withOpacity(brightness * 0.7);
      canvas.drawCircle(Offset(x, y), starRandom.nextDouble() * 1.5, paint);
    }
  }

  void _drawSun(Canvas canvas, Offset center, double scale) {
    final paint = Paint()
      ..color = Colors.orange
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 25);
    canvas.drawCircle(center, 45 * scale, paint); // Glow

    paint
      ..color = const Color(0xFFFFD700)
      ..maskFilter = null;
    canvas.drawCircle(center, 25 * scale, paint); // Core
  }

  void _drawPlanet(
      Canvas canvas, Offset center, _PlanetData data, double scale) {
    final angle = time * 2 * math.pi * data.speed * 5; // Speed multiplier
    final radius = data.distance * scale;

    final x = center.dx + radius * math.cos(angle);
    final y = center.dy + radius * math.sin(angle);
    final position = Offset(x, y);

    // Draw Orbit Path
    final orbitPaint = Paint()
      ..color = Colors.white.withOpacity(0.08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawCircle(center, radius, orbitPaint);

    // Draw Planet
    final planetPaint = Paint()..color = data.color;
    canvas.drawCircle(position, data.size * scale, planetPaint);

    // Draw Rings for Saturn
    if (data.hasRings) {
      final ringPaint = Paint()
        ..color = Colors.white.withOpacity(0.3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3 * scale;

      // Rotate rings to look 3D-ish
      canvas.save();
      canvas.translate(position.dx, position.dy);
      canvas.rotate(math.pi / 6);
      canvas.drawOval(
          Rect.fromCenter(
              center: Offset.zero,
              width: data.size * 3.0 * scale,
              height: data.size * 0.8 * scale),
          ringPaint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant SolarSystemPainter oldDelegate) => true;
}

class _PlanetData {
  final double distance;
  final double speed;
  final double size;
  final Color color;
  final bool hasRings;

  _PlanetData(this.distance, this.speed, this.size, this.color,
      {this.hasRings = false});
}
