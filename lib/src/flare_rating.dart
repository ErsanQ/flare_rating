import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'flare_rating_item.dart';

/// A beautiful animated star-rating widget with wave-fill and particle-burst
/// effects.
///
/// ## Basic usage
///
/// ```dart
/// FlareRating(
///   rating: 3.0,
///   onRatingUpdate: (value) => setState(() => _rating = value),
/// )
/// ```
///
/// ## Read-only display
///
/// ```dart
/// FlareRating(rating: 4.5, allowHalfRating: true)
/// ```
///
/// ## Custom appearance
///
/// ```dart
/// FlareRating(
///   rating: _rating,
///   itemCount: 7,
///   itemSize: 48,
///   filledColor: Colors.deepOrange,
///   unfilledColor: Colors.orange.shade100,
///   onRatingUpdate: (v) => setState(() => _rating = v),
/// )
/// ```
class FlareRating extends StatefulWidget {
  /// Creates a [FlareRating] widget.
  ///
  /// [rating] must be in the range `[0, itemCount]`.
  const FlareRating({
    required this.rating,
    this.itemCount = 5,
    this.itemSize = 40.0,
    this.itemPadding = 4.0,
    this.filledColor = Colors.amber,
    this.unfilledColor = const Color(0xFFDDDDDD),
    this.onRatingUpdate,
    this.allowHalfRating = false,
    this.animationDuration = const Duration(milliseconds: 350),
    this.showParticles = true,
    this.enableHaptics = true,
    super.key,
  }) : assert(
          rating >= 0 && rating <= itemCount,
          'rating must be in the range [0, itemCount].',
        );

  /// Current star rating. Must be in `[0, itemCount]`.
  final double rating;

  /// Total number of stars. Defaults to `5`.
  final int itemCount;

  /// Width and height of each star in logical pixels. Defaults to `40`.
  final double itemSize;

  /// Horizontal gap between stars in logical pixels. Defaults to `4`.
  final double itemPadding;

  /// Colour of the filled portion and outline. Defaults to [Colors.amber].
  final Color filledColor;

  /// Colour of the unfilled background. Defaults to `#DDDDDD`.
  final Color unfilledColor;

  /// Called whenever the user changes the rating.
  ///
  /// When `null` the widget is **read-only** and touch events are ignored.
  final ValueChanged<double>? onRatingUpdate;

  /// Whether the user can select half-star values. Defaults to `false`.
  final bool allowHalfRating;

  /// Duration of the wave-fill transition. Defaults to `350 ms`.
  final Duration animationDuration;

  /// Whether to show a particle burst when a star is selected.
  /// Defaults to `true`.
  final bool showParticles;

  /// Whether to trigger haptic feedback on interaction. Defaults to `true`.
  final bool enableHaptics;

  @override
  State<FlareRating> createState() => _FlareRatingState();
}

class _FlareRatingState extends State<FlareRating> {
  late double _currentRating;
  int _particleStar = -1;

  @override
  void initState() {
    super.initState();
    _currentRating = widget.rating;
  }

  @override
  void didUpdateWidget(FlareRating old) {
    super.didUpdateWidget(old);
    if (old.rating != widget.rating) {
      setState(() => _currentRating = widget.rating);
    }
  }

  // ─── input handling ────────────────────────────────────────────────────────

  double _ratingFromX(double localX) {
    final starWidth = widget.itemSize + widget.itemPadding;
    final index = (localX / starWidth).floor().clamp(0, widget.itemCount - 1);
    if (widget.allowHalfRating) {
      final posInStar = localX - index * starWidth;
      if (posInStar < widget.itemSize / 2) return index + 0.5;
    }
    return (index + 1).toDouble();
  }

  void _handleDrag(double localX) {
    if (widget.onRatingUpdate == null) return;
    final next = _ratingFromX(localX);
    if (next == _currentRating) return;
    if (widget.enableHaptics) HapticFeedback.selectionClick();
    setState(() {
      _currentRating = next;
      _particleStar = -1; // no burst while dragging
    });
  }

  void _handleTap(double localX) {
    if (widget.onRatingUpdate == null) return;
    final next = _ratingFromX(localX);
    if (widget.enableHaptics) HapticFeedback.mediumImpact();
    setState(() {
      _currentRating = next;
      _particleStar = next.ceil() - 1;
    });
    widget.onRatingUpdate!(next);
  }

  void _commitDrag() {
    if (widget.onRatingUpdate == null) return;
    setState(() => _particleStar = _currentRating.ceil() - 1);
    widget.onRatingUpdate!(_currentRating);
  }

  // ─── helpers ───────────────────────────────────────────────────────────────

  double _fillFor(int index) =>
      (_currentRating - index).clamp(0.0, 1.0);

  // ─── build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final totalWidth = widget.itemCount * widget.itemSize +
        (widget.itemCount - 1) * widget.itemPadding;

    return GestureDetector(
      onTapUp: (d) => _handleTap(d.localPosition.dx),
      onPanUpdate: (d) => _handleDrag(d.localPosition.dx),
      onPanEnd: (_) => _commitDrag(),
      child: SizedBox(
        width: totalWidth,
        height: widget.itemSize,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(widget.itemCount, (i) {
            final isLast = i == widget.itemCount - 1;
            return Padding(
              padding:
                  EdgeInsets.only(right: isLast ? 0.0 : widget.itemPadding),
              child: FlareRatingItem(
                key: ValueKey<int>(i),
                fillLevel: _fillFor(i),
                size: widget.itemSize,
                filledColor: widget.filledColor,
                unfilledColor: widget.unfilledColor,
                animationDuration: widget.animationDuration,
                showParticles:
                    widget.showParticles && i == _particleStar,
              ),
            );
          }),
        ),
      ),
    );
  }
}
