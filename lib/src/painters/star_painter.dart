import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Builds a five-pointed star [Path] centred within a square of [size].
Path buildStarPath(double size) {
  const points = 5;
  final path = Path();
  final cx = size / 2;
  final cy = size / 2;
  final outerR = size / 2 * 0.95;
  final innerR = outerR * 0.42;

  for (var i = 0; i < points * 2; i++) {
    final r = i.isEven ? outerR : innerR;
    final angle = (i * math.pi / points) - math.pi / 2;
    final x = cx + r * math.cos(angle);
    final y = cy + r * math.sin(angle);
    if (i == 0) {
      path.moveTo(x, y);
    } else {
      path.lineTo(x, y);
    }
  }
  path.close();
  return path;
}

/// [CustomPainter] that draws a star with an animated wave fill.
///
/// The star outline is always drawn; the interior is filled with a wave
/// effect that rises from the bottom according to [fillLevel].
class StarWavePainter extends CustomPainter {
  /// Creates a [StarWavePainter].
  const StarWavePainter({
    required this.fillLevel,
    required this.wavePhase,
    required this.filledColor,
    required this.unfilledColor,
    this.strokeWidth = 1.5,
  });

  /// How much of the star is filled, in the range [0, 1].
  final double fillLevel;

  /// Current phase of the wave animation, in radians.
  final double wavePhase;

  /// Colour used for the filled portion.
  final Color filledColor;

  /// Colour used for the unfilled (background) portion.
  final Color unfilledColor;

  /// Width of the star outline stroke.
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final starPath = buildStarPath(size.width);

    // --- background (unfilled) ---
    canvas.drawPath(
      starPath,
      Paint()
        ..color = unfilledColor
        ..style = PaintingStyle.fill,
    );

    // --- wave fill ---
    if (fillLevel > 0.0) {
      canvas.save();
      canvas.clipPath(starPath);

      final fillHeight = size.height * fillLevel;
      final amplitude = size.height * 0.055;
      final wavePath = Path()
        ..moveTo(0, size.height)
        ..lineTo(0, size.height - fillHeight);

      // Sine wave at the water-line
      for (var x = 0.0; x <= size.width; x++) {
        final y = size.height -
            fillHeight +
            amplitude *
                math.sin(
                  (x / size.width * 2 * math.pi) + wavePhase,
                );
        wavePath.lineTo(x, y);
      }

      wavePath
        ..lineTo(size.width, size.height)
        ..close();

      canvas.drawPath(
        wavePath,
        Paint()
          ..color = filledColor
          ..style = PaintingStyle.fill,
      );
      canvas.restore();
    }

    // --- outline ---
    final outlineColor = fillLevel >= 0.5 ? filledColor : unfilledColor;
    canvas.drawPath(
      starPath,
      Paint()
        ..color = outlineColor.withAlpha(180)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(StarWavePainter old) =>
      fillLevel != old.fillLevel ||
      wavePhase != old.wavePhase ||
      filledColor != old.filledColor ||
      unfilledColor != old.unfilledColor;
}
