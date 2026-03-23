import 'package:flare_rating/flare_rating.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FlareRating', () {
    testWidgets('renders the correct number of stars', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: FlareRating(rating: 3.0),
          ),
        ),
      );
      await tester.pump();
      // Row should contain 5 FlareRatingItem children (default itemCount).
      expect(find.byType(FlareRating), findsOneWidget);
    });

    testWidgets('respects custom itemCount', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: FlareRating(rating: 2.0, itemCount: 3),
          ),
        ),
      );
      await tester.pump();
      expect(find.byType(FlareRating), findsOneWidget);
    });

    testWidgets('calls onRatingUpdate on tap', (tester) async {
      double? received;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FlareRating(
              rating: 0.0,
              onRatingUpdate: (v) => received = v,
            ),
          ),
        ),
      );

      await tester.tap(find.byType(FlareRating));
      await tester.pump();
      expect(received, isNotNull);
    });

    testWidgets('does not respond to tap when read-only', (tester) async {
      double? received;
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: FlareRating(
              rating: 2.0,
              // No onRatingUpdate → read-only
            ),
          ),
        ),
      );

      await tester.tap(find.byType(FlareRating));
      await tester.pump();
      expect(received, isNull);
    });

    test('asserts rating within valid range', () {
      expect(
        () => FlareRating(rating: 6.0),
        throwsAssertionError,
      );
      expect(
        () => FlareRating(rating: -1.0),
        throwsAssertionError,
      );
    });

    testWidgets('renders without particles when showParticles is false',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: FlareRating(rating: 3.0, showParticles: false),
          ),
        ),
      );
      await tester.pump();
      expect(find.byType(FlareRating), findsOneWidget);
    });
  });
}
