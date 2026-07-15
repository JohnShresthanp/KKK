/// Test configuration for FilmMosaic integration tests.
///
/// All tests run against a live backend. The backend must be running
/// on localhost:3000 before executing these tests.
class TestConfig {
  TestConfig._();

  /// Backend base URL.
  /// Android emulator uses 10.0.2.2 to reach host localhost.
  static const String baseUrl = 'http://10.0.2.2:3000/api';

  /// Test user credentials (pre-seeded in database).
  static const String testEmail = 'e2e_test_user@filmmosaic.com';
  static const String testPassword = 'E2ETest123!';
  static const String testUsername = 'e2e_test_user';

  /// Admin user credentials.
  static const String adminEmail = 'admin@test.com';
  static const String adminPassword = 'TestPass123!';
  static const String adminUsername = 'testadmin';

  /// Second test user for follow tests.
  static const String secondUserEmail = 'e2e_test_user2@filmmosaic.com';
  static const String secondUserPassword = 'E2ETest123!';
  static const String secondUserUsername = 'e2e_test_user2';

  /// Duration to wait for async operations.
  static const Duration shortWait = Duration(milliseconds: 500);
  static const Duration mediumWait = Duration(seconds: 2);
  static const Duration longWait = Duration(seconds: 5);
  static const Duration networkWait = Duration(seconds: 10);

  /// Timeout for pumpAndSettle (animations, page transitions).
  static const Duration settleTimeout = Duration(seconds: 15);

  /// Known movie ID in the database (Toy Story 5).
  static const String knownMovieId = '5c8ab4b6-4f9c-4c5f-b5ab-84ef7b2eb4be';

  /// Known movie title for assertions.
  static const String knownMovieTitle = 'Toy Story 5';
}
