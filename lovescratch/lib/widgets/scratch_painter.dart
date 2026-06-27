import 'dart:math';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';

/// A single glitter particle spawned along the scratch path.
class GlitterParticle {
  Offset position;
  Offset velocity;
  double life; // 1.0 -> 0.0
  final double size;
  final Color color;

  GlitterParticle({
    required this.position,
    required this.velocity,
    required this.size,
    required this.color,
  }) : life = 1.0;

  void update(double dt) {
    position += velocity * dt;
    velocity += const Offset(0, 280) * dt; // gravity
    life -= dt * 1.6;
  }

  bool get isDead => life <= 0;
}

/// Tracks the erased path as a sequence of circular "stamps" and renders
/// the metallic foil with those stamps cut out via BlendMode.clear.
///
/// This avoids needing an external scratch-card package — it's a from
/// -scratch (pun intended) implementation so it's easy to theme and tune.
class ScratchPainter extends CustomPainter {
  final List<Offset> scratchPoints;
  final double brushRadius;
  final List<Color> foilGradient;
  final List<GlitterParticle> particles;

  ScratchPainter({
    required this.scratchPoints,
    required this.foilGradient,
    required this.particles,
    this.brushRadius = 28,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);

    // 1. Draw the metallic foil base as an offscreen layer so we can
    //    punch holes in it with BlendMode.clear.
    canvas.saveLayer(rect, Paint());

    final foilPaint = Paint()
      ..shader =
          ui.Gradient.linear(rect.topLeft, rect.bottomRight, foilGradient);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(28)),
      foilPaint,
    );

    // Subtle diagonal sheen lines for a "metallic" feel.
    final sheenPaint = Paint()
      ..color = Colors.white.withOpacity(0.12)
      ..strokeWidth = 6;
    for (double x = -size.height; x < size.width; x += 18) {
      canvas.drawLine(
        Offset(x, size.height),
        Offset(x + size.height, 0),
        sheenPaint,
      );
    }

    // 2. Punch out every scratched point.
    final erasePaint = Paint()
      ..blendMode = BlendMode.clear
      ..style = PaintingStyle.fill;
    for (final point in scratchPoints) {
      canvas.drawCircle(point, brushRadius, erasePaint);
    }

    canvas.restore(); // composites the punched foil onto the real canvas

    // 3. Glitter particles drawn on top, unaffected by the clear blend.
    for (final p in particles) {
      final opacity = p.life.clamp(0.0, 1.0);
      final particlePaint = Paint()
        ..color = p.color.withOpacity(opacity)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(p.position, p.size * opacity, particlePaint);
    }
  }

  @override
  bool shouldRepaint(covariant ScratchPainter oldDelegate) => true;
}

/// Helper to spawn a small burst of glitter particles at a point.
List<GlitterParticle> spawnGlitterBurst(Offset origin, {int count = 4}) {
  final rand = Random();
  const colors = [
    Color(0xFFFFD700),
    Color(0xFFFFFFFF),
    Color(0xFFFFE680),
  ];
  return List.generate(count, (_) {
    final angle = rand.nextDouble() * 2 * pi;
    final speed = 40 + rand.nextDouble() * 90;
    return GlitterParticle(
      position: origin,
      velocity: Offset(cos(angle), sin(angle)) * speed,
      size: 2 + rand.nextDouble() * 2.5,
      color: colors[rand.nextInt(colors.length)],
    );
  });
}
