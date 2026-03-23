import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'models/particle.dart';
import 'painters/particle_painter.dart';
import 'painters/star_painter.dart';

/// A single animated star that displays a wave-fill effect and can emit
/// a particle burst when it transitions from unfilled to filled.
///
/// This widget is an internal building block of the rating widget and is not
/// intended to be used directly.
class FlareRatingItem extends StatefulWidget {
  /// Creates a [FlareRatingItem].
  const FlareRatingItem({
    required this.fillLevel,
    required this.size,
    required this.filledColor,
    required this.unfilledColor,
    required this.animationDuration,
    required this.showParticles,
    super.key,
  });

  /// How much of the star is filled, in the range [0, 1].
  final double fillLevel;

  /// The width and height of the star in logical pixels.
  final double size;

  /// Colour of the filled region and outline when filled.
  final Color filledColor;

  /// Colour of the unfilled background and outline when empty.
  final Color unfilledColor;

  /// Duration of the fill-level transition animation.
  final Duration animationDuration;

  /// Whether to trigger a particle burst on this frame.
  final bool showParticles;

  @override
  State<FlareRatingItem> createState() => _FlareRatingItemState();
}

class _FlareRatingItemState extends State<FlareRatingItem>
    with TickerProviderStateMixin {
  late final AnimationController _waveController;
  late final AnimationController _fillController;
  late final AnimationController _particleController;
  late Animation<double> _fillAnimation;

  double _previousFill = 0.0;
  final List<Particle> _particles = [];
  final math.Random _rng = math.Random();

  @override
  void initState() {
    super.initState();
    _previousFill = widget.fillLevel;

    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    _fillController = AnimationController(
      vsync: this,
      duration: widget.animationDuration,
    );

    _fillAnimation = _buildFillTween(widget.fillLevel, widget.fillLevel);

    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    )..addListener(_updateParticles);
  }

  Animation<double> _buildFillTween(double from, double to) =>
      Tween<double>(begin: from, end: to).animate(
        CurvedAnimation(
          parent: _fillController,
          curve: Curves.easeOutCubic,
        ),
      );

  void _updateParticles() {
    for (final p in _particles) {
      p.update(_particleController.value);
    }
  }

  @override
  void didUpdateWidget(FlareRatingItem old) {
    super.didUpdateWidget(old);

    if (old.fillLevel != widget.fillLevel) {
      _fillAnimation = _buildFillTween(_previousFill, widget.fillLevel);
      _fillController.forward(from: 0);
      _previousFill = widget.fillLevel;
    }

    if (!old.showParticles && widget.showParticles && widget.fillLevel > 0) {
      _triggerBurst();
    }
  }

  void _triggerBurst() {
    final center = Offset(widget.size / 2, widget.size / 2);
    _particles
      ..clear()
      ..addAll(
        List.generate(14, (_) {
          final hsl = HSLColor.fromColor(widget.filledColor);
          final palette = [
            widget.filledColor,
            hsl.withLightness((hsl.lightness + 0.2).clamp(0.0, 1.0)).toColor(),
            hsl.withSaturation((hsl.saturation - 0.3).clamp(0.0, 1.0)).toColor(),
            Colors.white,
          ];
          return Particle.random(
            origin: center,
            color: palette[_rng.nextInt(palette.length)],
            rng: _rng,
          );
        }),
      );
    _particleController.forward(from: 0);
  }

  @override
  void dispose() {
    _waveController.dispose();
    _fillController.dispose();
    _particleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([
        _waveController,
        _fillAnimation,
        _particleController,
      ]),
      builder: (_, __) => SizedBox.square(
        dimension: widget.size,
        child: Stack(
          children: [
            CustomPaint(
              size: Size.square(widget.size),
              painter: StarWavePainter(
                fillLevel: _fillAnimation.value,
                wavePhase: _waveController.value * 2 * math.pi,
                filledColor: widget.filledColor,
                unfilledColor: widget.unfilledColor,
              ),
            ),
            if (_particles.isNotEmpty && _particleController.isAnimating)
              CustomPaint(
                size: Size.square(widget.size),
                painter: ParticlePainter(particles: _particles),
              ),
          ],
        ),
      ),
    );
  }
}
