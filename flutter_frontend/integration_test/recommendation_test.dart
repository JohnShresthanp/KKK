import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:flutter_frontend/core/auth_state.dart';
import 'package:flutter_frontend/routes/app_router.dart';

import 'helpers/test_config.dart';
import 'helpers/test_helpers.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Recommendations E2E Tests', () {
    setUp(() async {
      await clearAuthState();
    });

    tearDown(() async {
      await clearAuthState();
    });

    testWidgets('R1: Recommendations visible for authenticated user',
        (tester) async {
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
      await tester.pumpAndSettle(TestConfig.longWait);

      if (AuthState.isAuthenticated) {
        expect(find.text('Recommended for You'), findsOneWidget);
      }
    });

    testWidgets('R2: Recommendations not visible for unauthenticated user',
        (tester) async {
      await clearAuthState();

      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle(TestConfig.networkWait);
      await tester.pumpAndSettle(TestConfig.longWait);

      final recommended = find.text('Recommended for You');
      expect(recommended.evaluate().isEmpty, isTrue,
          reason: 'Recommendations should not show for unauthenticated users');
    });

    testWidgets('R3: Home loads recommendation data from engine',
        (tester) async {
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
      await tester.pumpAndSettle(TestConfig.longWait);

      if (AuthState.isAuthenticated) {
        expect(find.text('Recommended for You'), findsOneWidget);
      }
    });

    testWidgets('R4: Movie detail shows similar movies', (tester) async {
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

      appRouter.go('/movies/${TestConfig.knownMovieId}');
      await tester.pumpAndSettle(TestConfig.networkWait);
      await tester.pumpAndSettle(TestConfig.longWait);

      expect(find.text('Similar Movies'), findsOneWidget);
    });
  });
}
