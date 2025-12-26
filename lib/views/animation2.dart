import 'dart:math' as math;

import 'package:flutter/material.dart';

class Animation2Screen extends StatefulWidget {
  const Animation2Screen({super.key});

  @override
  State<Animation2Screen> createState() => _Animation2ScreenState();
}

class _Animation2ScreenState extends State<Animation2Screen>
    with TickerProviderStateMixin {
  late AnimationController _mainController;
  late AnimationController _pulseController;

  // Simulation state for 3D rotation
  double _rotationX = 0.0;
  double _rotationY = 0.0;
  double _energyLevel = 1.0;

  @override
  void initState() {
    super.initState();
    _mainController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _mainController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  void _onPanUpdate(DragUpdateDetails details) {
    setState(() {
      _rotationY -= details.delta.dx * 0.01;
      _rotationX += details.delta.dy * 0.01;
    });
  }

  void _onTap() {
    setState(() {
      // Toggle energy level on tap
      _energyLevel = _energyLevel > 1.5 ? 1.0 : 3.0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF050505),
      body: GestureDetector(
        onPanUpdate: _onPanUpdate,
        onTap: _onTap,
        child: AnimatedBuilder(
          animation: Listenable.merge([_mainController, _pulseController]),
          builder: (context, child) {
            return CustomPaint(
              painter: QuantumFluxPainter(
                time: _mainController.value,
                pulse: _pulseController.value,
                rotationX: _rotationX,
                rotationY: _rotationY,
                energy: _energyLevel,
              ),
              size: Size.infinite,
            );
          },
        ),
      ),
    );
  }
}

class QuantumFluxPainter extends CustomPainter {
  final double time;
  final double pulse;
  final double rotationX;
  final double rotationY;
  final double energy;

  QuantumFluxPainter({
    required this.time,
    required this.pulse,
    required this.rotationX,
    required this.rotationY,
    required this.energy,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);

    // 1. Draw Background Nebula Glow
    final nebulaGradient = RadialGradient(
      colors: [
        Colors.cyanAccent.withOpacity(0.1 * energy.clamp(0.5, 1.0)),
        Colors.deepPurple.withOpacity(0.05),
        Colors.transparent
      ],
      stops: const [0.0, 0.6, 1.0],
    ).createShader(Rect.fromCircle(center: center, radius: size.width * 0.8));

    canvas.drawRect(Offset.zero & size, Paint()..shader = nebulaGradient);

    // 2. Draw 3D Gyroscopic Rings
    for (int i = 0; i < 4; i++) {
      double ringRadius = 80.0 + (i * 50);
      // Each ring rotates on a different axis offset
      double speed = (i % 2 == 0 ? 1 : -1) * (0.5 + i * 0.2) * energy;
      double ringTime = time * 2 * math.pi * speed;

      _draw3DRing(
        canvas,
        center,
        ringRadius,
        rotationX + ringTime,
        rotationY + (ringTime * 0.7),
        Colors.primaries[i % Colors.primaries.length].withOpacity(0.8),
        strokeWidth: 2.0 + (pulse * 2),
      );
    }

    // 3. Draw Central Core
    final corePaint = Paint()
      ..color = Color.lerp(Colors.blue, Colors.white, pulse)!
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 15);
    canvas.drawCircle(center, 20 + (pulse * 10 * energy), corePaint);
    canvas.drawCircle(center, 10, Paint()..color = Colors.white);
  }

  void _draw3DRing(Canvas canvas, Offset center, double radius, double rotX,
      double rotY, Color color,
      {double strokeWidth = 1.0}) {
    final path = Path();
    final steps = 90;

    for (int i = 0; i <= steps; i++) {
      double theta = (i / steps) * 2 * math.pi;
      double x = radius * math.cos(theta);
      double y = radius * math.sin(theta);

      // Project 3D point to 2D
      Offset p = _project3D(
          x: x,
          y: y,
          z: 0,
          centerX: center.dx,
          centerY: center.dy,
          rotX: rotX,
          rotY: rotY);

      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }

    canvas.drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth);
  }

  Offset _project3D({
    required double x,
    required double y,
    required double z,
    required double centerX,
    required double centerY,
    required double rotX,
    required double rotY,
  }) {
    // 1. Rotate around Y axis
    double x1 = x * math.cos(rotY) - z * math.sin(rotY);
    double z1 = x * math.sin(rotY) + z * math.cos(rotY);

    // 2. Rotate around X axis
    double y2 = y * math.cos(rotX) - z1 * math.sin(rotX);
    double z2 = y * math.sin(rotX) + z1 * math.cos(rotX);

    // 3. Apply Perspective
    double fov = 400;
    double scale = fov / (fov + z2);

    return Offset(
      centerX + x1 * scale,
      centerY + y2 * scale,
    );
  }

  @override
  bool shouldRepaint(covariant QuantumFluxPainter oldDelegate) => true;
}
