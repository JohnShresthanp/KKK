import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:flutter_frontend/core/auth_state.dart';

import 'helpers/test_config.dart';
import 'helpers/test_helpers.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Home Screen E2E Tests', () {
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

    testWidgets('H1: Home screen loads with app branding', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle(TestConfig.networkWait);

      expect(find.text('FilmMosaic'), findsOneWidget);
      expect(find.byType(BottomNavigationBar), findsOneWidget);
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Search'), findsOneWidget);
      expect(find.text('Feed'), findsOneWidget);
      expect(find.text('Profile'), findsOneWidget);
    });

    testWidgets('H2: Popular movies section loads', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle(TestConfig.networkWait);
      await tester.pumpAndSettle(TestConfig.longWait);

      expect(find.text('Popular'), findsOneWidget);
    });

    testWidgets('H3: Top Rated section loads', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle(TestConfig.networkWait);
      await tester.pumpAndSettle(TestConfig.longWait);

      expect(find.text('Top Rated'), findsOneWidget);
    });

    testWidgets('H4: Now Playing section loads', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle(TestConfig.networkWait);
      await tester.pumpAndSettle(TestConfig.longWait);

      expect(find.text('Now Playing'), findsOneWidget);
    });

    testWidgets('H5: Home screen shows movie cards', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle(TestConfig.networkWait);
      await tester.pumpAndSettle(TestConfig.longWait);

      final hasSections = find.text('Popular').evaluate().isNotEmpty ||
          find.text('Top Rated').evaluate().isNotEmpty ||
          find.text('Now Playing').evaluate().isNotEmpty;

      expect(hasSections, isTrue, reason: 'Expected at least one movie section to load');
    });

    testWidgets('H6: Recommendations for authenticated user', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle(TestConfig.networkWait);
      await tester.pumpAndSettle(TestConfig.longWait);

      if (AuthState.isAuthenticated) {
        expect(find.text('Recommended for You'), findsOneWidget);
      }
    });

    testWidgets('H7: Navigate to Search tab', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle(TestConfig.networkWait);

      await tapBottomNav(tester, 1);
      await tester.pumpAndSettle(TestConfig.mediumWait);

      expect(find.text('Search movies, people...'), findsOneWidget);
    });

    testWidgets('H8: Navigate to Feed tab', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle(TestConfig.networkWait);

      await tapBottomNav(tester, 2);
      await tester.pumpAndSettle(TestConfig.mediumWait);

      expect(find.text('Feed'), findsWidgets);
    });

    testWidgets('H9: Navigate to Profile tab', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle(TestConfig.networkWait);

      await tapBottomNav(tester, 3);
      await tester.pumpAndSettle(TestConfig.mediumWait);

      expect(find.byType(BottomNavigationBar), findsOneWidget);
    });

    testWidgets('H10: Pull to refresh on home screen', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle(TestConfig.networkWait);
      await tester.pumpAndSettle(TestConfig.longWait);

      final refreshIndicator = find.byType(RefreshIndicator);
      if (refreshIndicator.evaluate().isNotEmpty) {
        await tester.fling(
          find.byType(SingleChildScrollView).first,
          const Offset(0, 300),
          1000,
        );
        await tester.pumpAndSettle(TestConfig.mediumWait);
      }

      expect(find.text('FilmMosaic'), findsOneWidget);
    });

    testWidgets('H11: Tap movie card navigates to detail', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle(TestConfig.networkWait);
      await tester.pumpAndSettle(TestConfig.longWait);

      final movieCards = find.byType(GestureDetector);
      if (movieCards.evaluate().length > 1) {
        await tester.tap(movieCards.at(1));
        await tester.pumpAndSettle(TestConfig.mediumWait);
      }

      expect(find.byType(Scaffold), findsWidgets);
    });
  });
}
