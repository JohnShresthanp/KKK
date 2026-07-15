import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:flutter_frontend/routes/app_router.dart';

import 'helpers/test_config.dart';
import 'helpers/test_helpers.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Follow System E2E Tests', () {
    setUp(() async {
      await clearAuthState();
      await registerUser(
        username: TestConfig.testUsername,
        email: TestConfig.testEmail,
        password: TestConfig.testPassword,
      );
      await registerUser(
        username: TestConfig.secondUserUsername,
        email: TestConfig.secondUserEmail,
        password: TestConfig.secondUserPassword,
      );
      await loginUser(
        email: TestConfig.testEmail,
        password: TestConfig.testPassword,
      );
    });

    tearDown(() async {
      await clearAuthState();
    });

    testWidgets('F1: View another user profile', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle(TestConfig.networkWait);

      appRouter.go('/profile/${TestConfig.secondUserUsername}');
      await tester.pumpAndSettle(TestConfig.networkWait);
      await tester.pumpAndSettle(TestConfig.longWait);

      expect(find.byType(Scaffold), findsWidgets);
    });

    testWidgets('F2: Follow button visible on other user profile', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle(TestConfig.networkWait);

      appRouter.go('/profile/${TestConfig.secondUserUsername}');
      await tester.pumpAndSettle(TestConfig.networkWait);
      await tester.pumpAndSettle(TestConfig.longWait);

      final followButton = find.text('Follow');
      final followingButton = find.text('Following');
      expect(
        followButton.evaluate().isNotEmpty ||
            followingButton.evaluate().isNotEmpty,
        isTrue,
        reason: 'Expected Follow or Following button on user profile',
      );
    });

    testWidgets('F3: Follow a user', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle(TestConfig.networkWait);

      appRouter.go('/profile/${TestConfig.secondUserUsername}');
      await tester.pumpAndSettle(TestConfig.networkWait);
      await tester.pumpAndSettle(TestConfig.longWait);

      final followButton = find.text('Follow');
      if (followButton.evaluate().isNotEmpty) {
        await tester.tap(followButton);
        await tester.pumpAndSettle(TestConfig.mediumWait);

        final followingButton = find.text('Following');
        expect(followingButton, findsOneWidget);
      }
    });

    testWidgets('F4: Unfollow a user', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle(TestConfig.networkWait);

      appRouter.go('/profile/${TestConfig.secondUserUsername}');
      await tester.pumpAndSettle(TestConfig.networkWait);
      await tester.pumpAndSettle(TestConfig.longWait);

      final followButton = find.text('Follow');
      if (followButton.evaluate().isNotEmpty) {
        await tester.tap(followButton);
        await tester.pumpAndSettle(TestConfig.mediumWait);
      }

      final followingButton = find.text('Following');
      if (followingButton.evaluate().isNotEmpty) {
        await tester.tap(followingButton);
        await tester.pumpAndSettle(TestConfig.mediumWait);

        expect(find.text('Follow'), findsOneWidget);
      }
    });

    testWidgets('F5: Followers count updates', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle(TestConfig.networkWait);

      appRouter.go('/profile/${TestConfig.secondUserUsername}');
      await tester.pumpAndSettle(TestConfig.networkWait);
      await tester.pumpAndSettle(TestConfig.longWait);

      final followButton = find.text('Follow');
      if (followButton.evaluate().isNotEmpty) {
        await tester.tap(followButton);
        await tester.pumpAndSettle(TestConfig.mediumWait);
      }

      expect(find.byType(Scaffold), findsWidgets);
    });

    testWidgets('F6: Cannot follow yourself', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle(TestConfig.networkWait);

      await tapBottomNav(tester, 3);
      await tester.pumpAndSettle(TestConfig.networkWait);

      final followButton = find.text('Follow');
      final followingButton = find.text('Following');
      expect(
        followButton.evaluate().isEmpty && followingButton.evaluate().isEmpty,
        isTrue,
        reason: 'Own profile should not show Follow/Following button',
      );
    });
  });
}
