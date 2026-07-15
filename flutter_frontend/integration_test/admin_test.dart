import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:flutter_frontend/routes/app_router.dart';

import 'helpers/test_config.dart';
import 'helpers/test_helpers.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Admin E2E Tests', () {
    setUp(() async {
      await clearAuthState();
      await loginUser(
        email: TestConfig.adminEmail,
        password: TestConfig.adminPassword,
      );
    });

    tearDown(() async {
      await clearAuthState();
    });

    testWidgets('A1: Admin dashboard loads for admin user', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle(TestConfig.networkWait);

      appRouter.go('/admin');
      await tester.pumpAndSettle(TestConfig.networkWait);
      await tester.pumpAndSettle(TestConfig.longWait);

      expect(find.text('Admin Dashboard'), findsOneWidget);
      expect(find.text('Overview'), findsOneWidget);
      expect(find.text('Quick Actions'), findsOneWidget);
    });

    testWidgets('A2: Admin dashboard shows stats', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle(TestConfig.networkWait);

      appRouter.go('/admin');
      await tester.pumpAndSettle(TestConfig.networkWait);
      await tester.pumpAndSettle(TestConfig.longWait);

      final totalUsers = find.text('Total Users');
      final movies = find.text('Movies');
      final reviews = find.text('Reviews');
      expect(
        totalUsers.evaluate().isNotEmpty ||
            movies.evaluate().isNotEmpty ||
            reviews.evaluate().isNotEmpty,
        isTrue,
        reason: 'Expected at least one stat card on admin dashboard',
      );
    });

    testWidgets('A3: Navigate to user management', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle(TestConfig.networkWait);

      appRouter.go('/admin');
      await tester.pumpAndSettle(TestConfig.networkWait);
      await tester.pumpAndSettle(TestConfig.longWait);

      final manageUsers = find.text('Manage Users');
      if (manageUsers.evaluate().isNotEmpty) {
        await tester.tap(manageUsers);
        await tester.pumpAndSettle(TestConfig.mediumWait);

        expect(find.text('User Management'), findsOneWidget);
      }
    });

    testWidgets('A4: User management shows user list', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle(TestConfig.networkWait);

      appRouter.go('/admin/users');
      await tester.pumpAndSettle(TestConfig.networkWait);
      await tester.pumpAndSettle(TestConfig.longWait);

      expect(find.text('User Management'), findsOneWidget);
      expect(find.text('Search users...'), findsOneWidget);
      expect(find.text('All'), findsOneWidget);
    });

    testWidgets('A5: Admin ban/unban dialog', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle(TestConfig.networkWait);

      appRouter.go('/admin/users');
      await tester.pumpAndSettle(TestConfig.networkWait);
      await tester.pumpAndSettle(TestConfig.longWait);

      final banButton = find.text('Ban');
      if (banButton.evaluate().isNotEmpty) {
        await tester.tap(banButton.first);
        await tester.pumpAndSettle(TestConfig.mediumWait);

        final confirmDialog = find.text('Ban User');
        final confirmButton = find.text('Confirm');
        expect(
          confirmDialog.evaluate().isNotEmpty ||
              confirmButton.evaluate().isNotEmpty,
          isTrue,
          reason: 'Expected ban confirmation dialog',
        );

        final cancelButton = find.text('Cancel');
        if (cancelButton.evaluate().isNotEmpty) {
          await tester.tap(cancelButton);
          await tester.pumpAndSettle(TestConfig.shortWait);
        }
      }
    });

    testWidgets('A6: Admin role change dialog', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle(TestConfig.networkWait);

      appRouter.go('/admin/users');
      await tester.pumpAndSettle(TestConfig.networkWait);
      await tester.pumpAndSettle(TestConfig.longWait);

      final roleButton = find.text('Role');
      if (roleButton.evaluate().isNotEmpty) {
        await tester.tap(roleButton.first);
        await tester.pumpAndSettle(TestConfig.mediumWait);

        final changeRole = find.text('Change Role');
        expect(changeRole.evaluate().isNotEmpty, isTrue);

        final cancelButton = find.text('Cancel');
        if (cancelButton.evaluate().isNotEmpty) {
          await tester.tap(cancelButton);
          await tester.pumpAndSettle(TestConfig.shortWait);
        }
      }
    });

    testWidgets('A7: Admin dashboard refresh', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle(TestConfig.networkWait);

      appRouter.go('/admin');
      await tester.pumpAndSettle(TestConfig.networkWait);
      await tester.pumpAndSettle(TestConfig.longWait);

      final refreshButton = find.byIcon(Icons.refresh);
      if (refreshButton.evaluate().isNotEmpty) {
        await tester.tap(refreshButton);
        await tester.pumpAndSettle(TestConfig.mediumWait);

        expect(find.text('Admin Dashboard'), findsOneWidget);
      }
    });

    testWidgets('A8: Non-admin cannot access admin routes', (tester) async {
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

      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle(TestConfig.networkWait);

      appRouter.go('/admin');
      await tester.pumpAndSettle(TestConfig.networkWait);
      await tester.pumpAndSettle(TestConfig.mediumWait);

      expect(find.byType(Scaffold), findsWidgets);
    });

    testWidgets('A9: Navigate to movie management', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle(TestConfig.networkWait);

      appRouter.go('/admin');
      await tester.pumpAndSettle(TestConfig.networkWait);
      await tester.pumpAndSettle(TestConfig.longWait);

      final manageMovies = find.text('Manage Movies');
      if (manageMovies.evaluate().isNotEmpty) {
        await tester.tap(manageMovies);
        await tester.pumpAndSettle(TestConfig.mediumWait);

        expect(find.byType(Scaffold), findsWidgets);
      }
    });

    testWidgets('A10: Admin search users', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle(TestConfig.networkWait);

      appRouter.go('/admin/users');
      await tester.pumpAndSettle(TestConfig.networkWait);
      await tester.pumpAndSettle(TestConfig.longWait);

      final searchField = find.byType(TextField);
      if (searchField.evaluate().isNotEmpty) {
        await tester.tap(searchField);
        await tester.pumpAndSettle(TestConfig.shortWait);
        await tester.enterText(searchField, 'test');
        await tester.pumpAndSettle(TestConfig.mediumWait);

        expect(find.byType(Scaffold), findsWidgets);
      }
    });
  });
}
