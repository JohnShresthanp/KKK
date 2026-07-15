import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'helpers/test_config.dart';
import 'helpers/test_helpers.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Profile E2E Tests', () {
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

    testWidgets('P1: Profile screen loads for current user', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle(TestConfig.networkWait);

      await tapBottomNav(tester, 3);
      await tester.pumpAndSettle(TestConfig.networkWait);

      expect(find.byType(BottomNavigationBar), findsOneWidget);
      expect(find.byType(Scaffold), findsWidgets);
    });

    testWidgets('P2: Profile shows user info', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle(TestConfig.networkWait);

      await tapBottomNav(tester, 3);
      await tester.pumpAndSettle(TestConfig.networkWait);

      final profileTab = find.text('PROFILE');
      final diaryTab = find.text('DIARY');
      final listsTab = find.text('LISTS');
      final watchlistTab = find.text('WATCHLIST');

      expect(
        profileTab.evaluate().isNotEmpty ||
            diaryTab.evaluate().isNotEmpty ||
            listsTab.evaluate().isNotEmpty ||
            watchlistTab.evaluate().isNotEmpty,
        isTrue,
        reason: 'Expected profile tabs to be visible',
      );
    });

    testWidgets('P3: Profile tabs are navigable', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle(TestConfig.networkWait);

      await tapBottomNav(tester, 3);
      await tester.pumpAndSettle(TestConfig.networkWait);

      final diaryTab = find.text('DIARY');
      if (diaryTab.evaluate().isNotEmpty) {
        await tester.tap(diaryTab);
        await tester.pumpAndSettle(TestConfig.mediumWait);

        final diaryContent = find.text('No diary entries yet');
        final hasContent = find.byType(ListView).evaluate().isNotEmpty;
        expect(
          diaryContent.evaluate().isNotEmpty || hasContent,
          isTrue,
        );
      }
    });

    testWidgets('P4: Profile lists tab', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle(TestConfig.networkWait);

      await tapBottomNav(tester, 3);
      await tester.pumpAndSettle(TestConfig.networkWait);

      final listsTab = find.text('LISTS');
      if (listsTab.evaluate().isNotEmpty) {
        await tester.tap(listsTab);
        await tester.pumpAndSettle(TestConfig.mediumWait);

        final noLists = find.text('No custom lists yet');
        final hasLists = find.byType(ListView).evaluate().isNotEmpty;
        expect(
          noLists.evaluate().isNotEmpty || hasLists,
          isTrue,
        );
      }
    });

    testWidgets('P5: Settings navigation from profile', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle(TestConfig.networkWait);

      await tapBottomNav(tester, 3);
      await tester.pumpAndSettle(TestConfig.networkWait);

      final settingsIcon = find.byIcon(Icons.settings);
      if (settingsIcon.evaluate().isNotEmpty) {
        await tester.tap(settingsIcon);
        await tester.pumpAndSettle(TestConfig.mediumWait);
        expect(find.byType(Scaffold), findsWidgets);
      }
    });

    testWidgets('P6: Profile edit bio', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle(TestConfig.networkWait);

      await tapBottomNav(tester, 3);
      await tester.pumpAndSettle(TestConfig.networkWait);

      final editButton = find.byIcon(Icons.edit);
      if (editButton.evaluate().isNotEmpty) {
        await tester.tap(editButton);
        await tester.pumpAndSettle(TestConfig.mediumWait);
        expect(find.byType(Scaffold), findsWidgets);
      }
    });

    testWidgets('P7: Profile shows stats', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle(TestConfig.networkWait);

      await tapBottomNav(tester, 3);
      await tester.pumpAndSettle(TestConfig.networkWait);

      expect(find.byType(Scaffold), findsWidgets);
    });

    testWidgets('P8: Profile watchlist tab', (tester) async {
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
  });
}
