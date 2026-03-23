/// A beautiful animated star-rating widget for Flutter.
///
/// Features:
/// - 🌊 Wave fill animation per star
/// - ✨ Particle burst on rating selection
/// - ½ Half-star support
/// - 📳 Haptic feedback
/// - 👁 Read-only display mode
/// - 🎨 Fully customisable colours, size, count and animation duration
///
/// ## Getting started
///
/// Add the package to your `pubspec.yaml`:
///
/// ```yaml
/// dependencies:
///   flare_rating: ^0.0.1
/// ```
///
/// Then import and use:
///
/// ```dart
/// import 'package:flare_rating/flare_rating.dart';
///
/// FlareRating(
///   rating: 3.0,
///   onRatingUpdate: (value) => setState(() => _rating = value),
/// )
/// ```
library;

export 'src/flare_rating.dart';
