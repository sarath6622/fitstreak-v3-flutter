import 'package:flutter/material.dart';
import 'dart:math' as math;

class ParticlesPainter extends CustomPainter {
  final Animation<double> animation;
  final List<Particle> particles;

  ParticlesPainter({required this.animation}) : particles = List.generate(
    20,
    (index) => Particle(
      x: math.Random().nextDouble(),
      y: math.Random().nextDouble(),
      size: 2 + math.Random().nextDouble() * 3,
      speedX: (math.Random().nextDouble() - 0.5) * 0.0005,
      speedY: (math.Random().nextDouble() - 0.5) * 0.0005,
      opacity: 0.1 + math.Random().nextDouble() * 0.3,
    ),
  ) {
    animation.addListener(() {
      for (var particle in particles) {
        particle.update();
      }
    });
  }

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    for (var particle in particles) {
      paint.color = Colors.white.withValues(alpha: particle.opacity);
      canvas.drawCircle(
        Offset(particle.x * size.width, particle.y * size.height),
        particle.size,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(ParticlesPainter oldDelegate) => true;
}

class Particle {
  double x;
  double y;
  final double size;
  final double speedX;
  final double speedY;
  final double opacity;

  Particle({
    required this.x,
    required this.y,
    required this.size,
    required this.speedX,
    required this.speedY,
    required this.opacity,
  });

  void update() {
    x += speedX;
    y += speedY;

    // Wrap around edges
    if (x < 0) x = 1.0;
    if (x > 1) x = 0.0;
    if (y < 0) y = 1.0;
    if (y > 1) y = 0.0;
  }
}
