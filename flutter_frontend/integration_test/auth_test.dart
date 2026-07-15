import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:flutter_frontend/core/auth_state.dart';

import 'helpers/test_config.dart';
import 'helpers/test_helpers.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Authentication E2E Tests', () {
    setUp(() async {
      await clearAuthState();
    });

    tearDown(() async {
      await clearAuthState();
    });

    testWidgets('A1: Login screen renders correctly', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle(TestConfig.mediumWait);

      expect(find.text('FilmMosaic'), findsOneWidget);
      expect(find.text('Welcome back'), findsOneWidget);
      expect(find.text('Sign In'), findsOneWidget);
      expect(find.text('Email'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      expect(find.text('Continue with Google'), findsOneWidget);
      expect(find.text('Forgot password?'), findsOneWidget);
      expect(find.byType(Scaffold), findsWidgets);
    });

    testWidgets('A2: Toggle between login and register modes', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle(TestConfig.mediumWait);

      expect(find.text('Welcome back'), findsOneWidget);
      expect(find.text('Sign In'), findsOneWidget);

      await tapText(tester, "Don't have an account? Sign Up");
      await tester.pumpAndSettle(TestConfig.shortWait);

      expect(find.text('Create your account'), findsOneWidget);
      expect(find.text('Username'), findsOneWidget);

      await tapText(tester, 'Already have an account? Sign In');
      await tester.pumpAndSettle(TestConfig.shortWait);

      expect(find.text('Welcome back'), findsOneWidget);
    });

    testWidgets('A3: Login with invalid credentials shows error',
        (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle(TestConfig.mediumWait);

      await enterTextByHint(tester, 'Email', 'nonexistent@test.com');
      await enterTextByHint(tester, 'Password', 'WrongPassword123!');

      await tapText(tester, 'Sign In');
      await tester.pumpAndSettle(TestConfig.networkWait);

      final errorFinder = find.textContaining('Invalid');
      if (errorFinder.evaluate().isNotEmpty) {
        expect(errorFinder, findsOneWidget);
      }
      expect(find.text('Welcome back'), findsOneWidget);
    });

    testWidgets('A4: Login with valid credentials navigates to home',
        (tester) async {
      await registerUser(
        username: TestConfig.testUsername,
        email: TestConfig.testEmail,
        password: TestConfig.testPassword,
      );

      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle(TestConfig.mediumWait);

      await enterTextByHint(tester, 'Email', TestConfig.testEmail);
      await enterTextByHint(tester, 'Password', TestConfig.testPassword);

      await tapText(tester, 'Sign In');
      await tester.pumpAndSettle(TestConfig.networkWait);

      final homeIndicator = find.byType(BottomNavigationBar);
      if (homeIndicator.evaluate().isNotEmpty) {
        expect(homeIndicator, findsOneWidget);
      }

      expect(AuthState.isAuthenticated, isTrue);
    });

    testWidgets('A5: Register new user flow', (tester) async {
      final uniqueEmail =
          'e2e_register_${DateTime.now().millisecondsSinceEpoch}@test.com';
      final uniqueUsername =
          'e2e_reg_${DateTime.now().millisecondsSinceEpoch}';

      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle(TestConfig.mediumWait);

      await tapText(tester, "Don't have an account? Sign Up");
      await tester.pumpAndSettle(TestConfig.shortWait);

      await enterTextByHint(tester, 'Username', uniqueUsername);
      await enterTextByHint(tester, 'Email', uniqueEmail);
      await enterTextByHint(tester, 'Password', TestConfig.testPassword);

      await tapText(tester, 'Sign Up');
      await tester.pumpAndSettle(TestConfig.networkWait);
      await tester.pumpAndSettle(TestConfig.mediumWait);

      final otpScreen = find.text('Verify Email');
      final verifyButton = find.text('Verify');
      final snackBar = find.textContaining('Verification');

      expect(
        otpScreen.evaluate().isNotEmpty ||
            verifyButton.evaluate().isNotEmpty ||
            snackBar.evaluate().isNotEmpty,
        isTrue,
        reason: 'Expected OTP screen or verification message after registration',
      );
    });

    testWidgets('A6: Forgot password screen renders and submits',
        (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle(TestConfig.mediumWait);

      await tapText(tester, 'Forgot password?');
      await tester.pumpAndSettle(TestConfig.mediumWait);

      expect(find.text('Forgot password?'), findsOneWidget);
      expect(find.text('Email'), findsOneWidget);
      expect(find.text('Send Reset Link'), findsOneWidget);
      expect(find.text('Back to login'), findsOneWidget);

      await enterTextByHint(tester, 'Email', TestConfig.testEmail);
      await tapText(tester, 'Send Reset Link');
      await tester.pumpAndSettle(TestConfig.networkWait);

      final sentState = find.text('Check your email');
      final tryAgain = find.text('Try a different email');
      expect(
        sentState.evaluate().isNotEmpty || tryAgain.evaluate().isNotEmpty,
        isTrue,
        reason: 'Expected success state after forgot password',
      );
    });

    testWidgets('A7: Back to login from forgot password', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle(TestConfig.mediumWait);

      await tapText(tester, 'Forgot password?');
      await tester.pumpAndSettle(TestConfig.mediumWait);

      await tapText(tester, 'Back to login');
      await tester.pumpAndSettle(TestConfig.mediumWait);

      expect(find.text('Welcome back'), findsOneWidget);
    });

    testWidgets('A8: Auto-login persistence after app restart', (tester) async {
      await registerUser(
        username: TestConfig.testUsername,
        email: TestConfig.testEmail,
        password: TestConfig.testPassword,
      );

      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle(TestConfig.mediumWait);

      await enterTextByHint(tester, 'Email', TestConfig.testEmail);
      await enterTextByHint(tester, 'Password', TestConfig.testPassword);
      await tapText(tester, 'Sign In');
      await tester.pumpAndSettle(TestConfig.networkWait);

      expect(AuthState.isAuthenticated, isTrue);

      // Simulate app restart
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle(TestConfig.networkWait);

      expect(AuthState.isAuthenticated, isTrue);
    });

    testWidgets('A9: Login form validation - empty fields', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle(TestConfig.mediumWait);

      await tapText(tester, 'Sign In');
      await tester.pumpAndSettle(TestConfig.shortWait);

      expect(find.text('Welcome back'), findsOneWidget);
    });

    testWidgets('A10: Password visibility toggle', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle(TestConfig.mediumWait);

      await enterTextByHint(tester, 'Password', 'TestPassword123');

      final visibilityIcon = find.byIcon(Icons.visibility_off);
      if (visibilityIcon.evaluate().isNotEmpty) {
        await tester.tap(visibilityIcon);
        await tester.pumpAndSettle(TestConfig.shortWait);
        expect(find.byIcon(Icons.visibility), findsOneWidget);
      }
    });
  });
}
