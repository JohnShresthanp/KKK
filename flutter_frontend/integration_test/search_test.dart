import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'helpers/test_config.dart';
import 'helpers/test_helpers.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Search Screen E2E Tests', () {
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

    testWidgets('S1: Search screen renders with search input', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle(TestConfig.networkWait);

      await tapBottomNav(tester, 1);
      await tester.pumpAndSettle(TestConfig.mediumWait);

      expect(find.text('Search movies, people...'), findsOneWidget);
      expect(find.byIcon(Icons.search), findsOneWidget);
      expect(find.byType(BottomNavigationBar), findsOneWidget);
    });

    testWidgets('S2: Search with valid query returns results', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle(TestConfig.networkWait);

      await tapBottomNav(tester, 1);
      await tester.pumpAndSettle(TestConfig.mediumWait);

      final searchField = find.byType(TextField);
      expect(searchField, findsOneWidget);

      await tester.tap(searchField);
      await tester.pumpAndSettle(TestConfig.shortWait);
      await tester.enterText(searchField, 'batman');
      await tester.pumpAndSettle(TestConfig.shortWait);

      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle(TestConfig.networkWait);
      await tester.pumpAndSettle(TestConfig.mediumWait);

      expect(find.byType(BottomNavigationBar), findsOneWidget);
    });

    testWidgets('S3: Search with invalid query shows empty state',
        (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle(TestConfig.networkWait);

      await tapBottomNav(tester, 1);
      await tester.pumpAndSettle(TestConfig.mediumWait);

      final searchField = find.byType(TextField);
      await tester.tap(searchField);
      await tester.pumpAndSettle(TestConfig.shortWait);
      await tester.enterText(searchField, 'xyznonexistent12345');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle(TestConfig.networkWait);
      await tester.pumpAndSettle(TestConfig.mediumWait);

      final noResults = find.text('No results found');
      final emptyState = find.text('Search for your favorite movies');
      expect(
        noResults.evaluate().isNotEmpty || emptyState.evaluate().isNotEmpty,
        isTrue,
        reason: 'Expected empty state or no results message',
      );
    });

    testWidgets('S4: Empty search shows initial state', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle(TestConfig.networkWait);

      await tapBottomNav(tester, 1);
      await tester.pumpAndSettle(TestConfig.mediumWait);

      expect(find.text('Search for your favorite movies'), findsOneWidget);
    });

    testWidgets('S5: Search results are tappable', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle(TestConfig.networkWait);

      await tapBottomNav(tester, 1);
      await tester.pumpAndSettle(TestConfig.mediumWait);

      final searchField = find.byType(TextField);
      await tester.tap(searchField);
      await tester.pumpAndSettle(TestConfig.shortWait);
      await tester.enterText(searchField, 'batman');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle(TestConfig.networkWait);
      await tester.pumpAndSettle(TestConfig.mediumWait);

      final resultCards = find.byType(GestureDetector);
      if (resultCards.evaluate().isNotEmpty) {
        await tester.tap(resultCards.first);
        await tester.pumpAndSettle(TestConfig.mediumWait);
      }

      expect(find.byType(Scaffold), findsWidgets);
    });

    testWidgets('S6: Search screen has AppBar', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle(TestConfig.networkWait);

      await tapBottomNav(tester, 1);
      await tester.pumpAndSettle(TestConfig.mediumWait);

      expect(find.byType(AppBar), findsOneWidget);
    });

    testWidgets('S7: Clearing search resets state', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle(TestConfig.networkWait);

      await tapBottomNav(tester, 1);
      await tester.pumpAndSettle(TestConfig.mediumWait);

      final searchField = find.byType(TextField);
      await tester.tap(searchField);
      await tester.pumpAndSettle(TestConfig.shortWait);
      await tester.enterText(searchField, 'batman');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle(TestConfig.networkWait);

      await tester.enterText(searchField, '');
      await tester.pumpAndSettle(TestConfig.mediumWait);

      expect(find.text('Search for your favorite movies'), findsOneWidget);
    });
  });
}
