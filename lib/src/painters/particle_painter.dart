import 'package:flutter/material.dart';

import '../models/particle.dart';

/// [CustomPainter] that renders a list of [Particle] objects.
class ParticlePainter extends CustomPainter {
  /// Creates a [ParticlePainter] for the given [particles].
  const ParticlePainter({required this.particles});

  /// The particles to render.
  final List<Particle> particles;

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in particles) {
      if (p.opacity <= 0) continue;

      final paint = Paint()
        ..color = p.color.withAlpha((p.opacity * 255).round())
        ..style = PaintingStyle.fill;

      canvas.save();
      canvas.translate(p.position.dx, p.position.dy);
      canvas.rotate(p.rotation);

      // Small diamond shape
      final s = p.size;
      canvas.drawPath(
        Path()
          ..moveTo(0, -s)
          ..lineTo(s * 0.45, 0)
          ..lineTo(0, s)
          ..lineTo(-s * 0.45, 0)
          ..close(),
        paint,
      );

      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(ParticlePainter _) => true;
}
