import 'dart:math' as math;

import 'package:flutter/material.dart';

/// A single particle used in the burst animation.
class Particle {
  /// Creates a [Particle] with the given properties.
  Particle({
    required this.position,
    required this.velocity,
    required this.size,
    required this.color,
    required this.rotationSpeed,
    this.opacity = 1.0,
    this.rotation = 0.0,
  });

  /// Creates a randomised [Particle] originating from [origin].
  factory Particle.random({
    required Offset origin,
    required Color color,
    required math.Random rng,
  }) {
    final angle = rng.nextDouble() * 2 * math.pi;
    final speed = rng.nextDouble() * 2.5 + 1.0;
    return Particle(
      position: origin,
      velocity: Offset(
        math.cos(angle) * speed,
        math.sin(angle) * speed,
      ),
      size: rng.nextDouble() * 3.5 + 1.5,
      color: color,
      rotationSpeed: (rng.nextDouble() - 0.5) * 0.25,
    );
  }

  /// Current position of the particle on the canvas.
  Offset position;

  /// Movement vector applied each frame.
  final Offset velocity;

  /// Diameter of the particle in logical pixels.
  final double size;

  /// Colour of the particle.
  final Color color;

  /// Angular speed in radians per frame.
  final double rotationSpeed;

  /// Current opacity, in the range [0, 1].
  double opacity;

  /// Current rotation angle in radians.
  double rotation;

  /// Advances the particle state based on overall animation [progress] (0 → 1).
  void update(double progress) {
    final damping = 1.0 - progress;
    position += velocity * damping;
    opacity = (1.0 - progress).clamp(0.0, 1.0);
    rotation += rotationSpeed;
  }
}
