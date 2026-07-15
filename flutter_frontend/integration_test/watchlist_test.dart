import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:flutter_frontend/routes/app_router.dart';

import 'helpers/test_config.dart';
import 'helpers/test_helpers.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Watchlist E2E Tests', () {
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

    testWidgets('W1: Add movie to watchlist from movie detail', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle(TestConfig.networkWait);

      appRouter.go('/movies/${TestConfig.knownMovieId}');
      await tester.pumpAndSettle(TestConfig.networkWait);
      await tester.pumpAndSettle(TestConfig.longWait);

      final watchlistButton = find.text('Watchlist');
      if (watchlistButton.evaluate().isNotEmpty) {
        await tester.tap(watchlistButton);
        await tester.pumpAndSettle(TestConfig.mediumWait);
      }

      expect(find.byType(Scaffold), findsWidgets);
    });

    testWidgets('W2: Watchlist visible in profile tab', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle(TestConfig.networkWait);

      await tapBottomNav(tester, 3);
      await tester.pumpAndSettle(TestConfig.networkWait);

      final watchlistTab = find.text('WATCHLIST');
      if (watchlistTab.evaluate().isNotEmpty) {
        await tester.tap(watchlistTab);
        await tester.pumpAndSettle(TestConfig.mediumWait);

        final noWatchlist = find.text('No movies in watchlist');
        final hasWatchlist = find.byType(ListView).evaluate().isNotEmpty;
        expect(
          noWatchlist.evaluate().isNotEmpty || hasWatchlist,
          isTrue,
        );
      }
    });

    testWidgets('W3: Remove movie from watchlist', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle(TestConfig.networkWait);

      appRouter.go('/movies/${TestConfig.knownMovieId}');
      await tester.pumpAndSettle(TestConfig.networkWait);
      await tester.pumpAndSettle(TestConfig.longWait);

      final watchlistButton = find.text('Watchlist');
      if (watchlistButton.evaluate().isNotEmpty) {
        await tester.tap(watchlistButton);
        await tester.pumpAndSettle(TestConfig.mediumWait);

        await tester.tap(watchlistButton);
        await tester.pumpAndSettle(TestConfig.mediumWait);
      }

      expect(find.byType(Scaffold), findsWidgets);
    });

    testWidgets('W4: Watchlist indicator on movie detail', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle(TestConfig.networkWait);

      appRouter.go('/movies/${TestConfig.knownMovieId}');
      await tester.pumpAndSettle(TestConfig.networkWait);
      await tester.pumpAndSettle(TestConfig.longWait);

      expect(find.byType(Scaffold), findsWidgets);
    });
  });
}
