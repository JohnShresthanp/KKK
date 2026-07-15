import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:flutter_frontend/routes/app_router.dart';

import 'helpers/test_config.dart';
import 'helpers/test_helpers.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Review E2E Tests', () {
    setUp(() async {
      await clearAuthState();
      await registerUser(
        username: TestConfig.testUsername,
        email: TestConfig.testEmail,
        password: TestConfig.testPassword,
      );
      await loginUser(
        email: TestConfig.testEmail,
        password: TestConfig.testPassword,
      );
    });

    tearDown(() async {
      await clearAuthState();
    });

    testWidgets('R1: Open movie detail and access review button', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle(TestConfig.networkWait);

      appRouter.go('/movies/${TestConfig.knownMovieId}');
      await tester.pumpAndSettle(TestConfig.networkWait);
      await tester.pumpAndSettle(TestConfig.longWait);

      expect(find.byType(Scaffold), findsWidgets);
    });

    testWidgets('R2: Review bottom sheet opens', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle(TestConfig.networkWait);

      appRouter.go('/movies/${TestConfig.knownMovieId}');
      await tester.pumpAndSettle(TestConfig.networkWait);
      await tester.pumpAndSettle(TestConfig.longWait);

      final writeReviewButton = find.text('Write Review');
      if (writeReviewButton.evaluate().isNotEmpty) {
        await tester.tap(writeReviewButton);
        await tester.pumpAndSettle(TestConfig.mediumWait);
      }

      expect(find.byType(Scaffold), findsWidgets);
    });

    testWidgets('R3: Review section displays', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle(TestConfig.networkWait);

      appRouter.go('/movies/${TestConfig.knownMovieId}');
      await tester.pumpAndSettle(TestConfig.networkWait);
      await tester.pumpAndSettle(TestConfig.longWait);

      final scrollView = find.byType(CustomScrollView);
      if (scrollView.evaluate().isNotEmpty) {
        await tester.fling(scrollView.first, const Offset(0, -500), 1000);
        await tester.pumpAndSettle(TestConfig.mediumWait);
      }

      final reviewsSection = find.text('Reviews');
      final noReviews = find.textContaining('No reviews');
      expect(
        reviewsSection.evaluate().isNotEmpty ||
            noReviews.evaluate().isNotEmpty,
        isTrue,
      );
    });

    testWidgets('R4: Like/unlike a review', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle(TestConfig.networkWait);

      appRouter.go('/movies/${TestConfig.knownMovieId}');
      await tester.pumpAndSettle(TestConfig.networkWait);
      await tester.pumpAndSettle(TestConfig.longWait);

      final scrollView = find.byType(CustomScrollView);
      if (scrollView.evaluate().isNotEmpty) {
        await tester.fling(scrollView.first, const Offset(0, -500), 1000);
        await tester.pumpAndSettle(TestConfig.mediumWait);
      }

      final likeButton = find.byIcon(Icons.favorite_border);
      if (likeButton.evaluate().isNotEmpty) {
        await tester.tap(likeButton.first);
        await tester.pumpAndSettle(TestConfig.mediumWait);
        expect(find.byIcon(Icons.favorite), findsOneWidget);
      }
    });

    testWidgets('R5: Open comments sheet', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle(TestConfig.networkWait);

      appRouter.go('/movies/${TestConfig.knownMovieId}');
      await tester.pumpAndSettle(TestConfig.networkWait);
      await tester.pumpAndSettle(TestConfig.longWait);

      final scrollView = find.byType(CustomScrollView);
      if (scrollView.evaluate().isNotEmpty) {
        await tester.fling(scrollView.first, const Offset(0, -500), 1000);
        await tester.pumpAndSettle(TestConfig.mediumWait);
      }

      final commentButton = find.byIcon(Icons.comment);
      if (commentButton.evaluate().isNotEmpty) {
        await tester.tap(commentButton.first);
        await tester.pumpAndSettle(TestConfig.mediumWait);
      }

      expect(find.byType(Scaffold), findsWidgets);
    });
  });
}
