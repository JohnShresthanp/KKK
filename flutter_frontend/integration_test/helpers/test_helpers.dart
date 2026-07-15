import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:flutter_frontend/main.dart';
import 'package:flutter_frontend/core/auth_state.dart';
import 'package:flutter_frontend/core/storage/secure_storage.dart';
import 'package:flutter_frontend/routes/app_router.dart';

import 'test_config.dart';

/// Wraps the app with all required providers for integration testing.
Widget createTestApp() {
  return const FilmMosaicApp();
}

/// Clears all stored auth data and resets auth state.
Future<void> clearAuthState() async {
  final storage = SecureStorage();
  await storage.clearAll();
  AuthState.setAuthenticated(false);
}

/// Creates a Dio instance configured for test API calls.
Dio _testDio() {
  return Dio(BaseOptions(
    baseUrl: TestConfig.baseUrl,
    connectTimeout: TestConfig.networkWait,
    receiveTimeout: TestConfig.networkWait,
  ));
}

/// Logs in a user via the real API and saves tokens to SecureStorage.
/// Returns the Dio response, or null on failure.
Future<Response?> loginUser({
  required String email,
  required String password,
}) async {
  try {
    final dio = _testDio();
    final response = await dio.post('/auth/login', data: {
      'email': email,
      'password': password,
    });

    if (response.statusCode == 200) {
      final data = response.data;
      final storage = SecureStorage();
      await storage.saveToken(data['token'] as String);
      await storage.saveRefreshToken(data['refreshToken'] as String);
      await storage.saveUserData(jsonEncode(data['user']));
      AuthState.setAuthenticated(true);
    }

    return response;
  } catch (e) {
    return null;
  }
}

/// Registers a new user via the real API.
/// Returns the Dio response, or null on failure.
Future<Response?> registerUser({
  required String username,
  required String email,
  required String password,
}) async {
  try {
    final dio = _testDio();
    return await dio.post('/auth/register', data: {
      'username': username,
      'email': email,
      'password': password,
      'confirmPassword': password,
    });
  } catch (e) {
    return null;
  }
}

/// Verifies OTP via the real API.
/// Returns the Dio response, or null on failure.
Future<Response?> verifyOtpCode({
  required String email,
  required String otp,
}) async {
  try {
    final dio = _testDio();
    return await dio.post('/auth/verify-otp', data: {
      'email': email,
      'otp': otp,
    });
  } catch (e) {
    return null;
  }
}

/// Logs out the current user via the real API.
Future<void> logoutUser() async {
  try {
    final storage = SecureStorage();
    final token = await storage.getToken();
    if (token != null) {
      final dio = _testDio();
      dio.options.headers['Authorization'] = 'Bearer $token';
      await dio.post('/auth/logout');
    }
  } catch (_) {
    // Logout is best-effort
  }
  await clearAuthState();
}

/// Deletes a test user from the database via admin API.
Future<void> deleteTestUser(String email) async {
  try {
    final dio = _testDio();
    final loginResp = await dio.post('/auth/login', data: {
      'email': TestConfig.adminEmail,
      'password': TestConfig.adminPassword,
    });
    final adminToken = loginResp.data['token'] as String;

    final usersResp = await dio.get('/admin/users',
        options: Options(headers: {'Authorization': 'Bearer $adminToken'}));
    final users = (usersResp.data['data']['data'] as List);
    for (final user in users) {
      if (user['email'] == email) {
        await dio.delete('/admin/users/${user['id']}',
            options: Options(headers: {'Authorization': 'Bearer $adminToken'}),
            data: {'reason': 'E2E test cleanup'});
        break;
      }
    }
  } catch (_) {
    // Cleanup is best-effort
  }
}

/// Waits for a widget with the given text to appear, then returns the finder.
Future<Finder> waitForText(
  WidgetTester tester,
  String text, {
  int maxRetries = 10,
  Duration retryDelay = const Duration(milliseconds: 500),
}) async {
  for (var i = 0; i < maxRetries; i++) {
    await tester.pumpAndSettle(TestConfig.shortWait);
    final finder = find.text(text);
    if (finder.evaluate().isNotEmpty) return finder;
    await tester.pump(retryDelay);
  }
  return find.text(text);
}

/// Waits for a widget of type [T] to appear.
Future<Finder> waitForWidget<T extends Widget>(
  WidgetTester tester, {
  int maxRetries = 10,
}) async {
  for (var i = 0; i < maxRetries; i++) {
    await tester.pumpAndSettle(TestConfig.shortWait);
    final finder = find.byType(T);
    if (finder.evaluate().isNotEmpty) return finder;
    await tester.pump(TestConfig.shortWait);
  }
  return find.byType(T);
}

/// Taps a text widget and pumps.
Future<void> tapText(WidgetTester tester, String text) async {
  final finder = find.text(text);
  expect(finder, findsOneWidget, reason: 'Expected to find text "$text"');
  await tester.tap(finder);
  await tester.pumpAndSettle(TestConfig.shortWait);
}

/// Enters text into a TextField identified by its hint text.
Future<void> enterTextByHint(
  WidgetTester tester,
  String hintText,
  String text,
) async {
  final hintTextFinder = find.text(hintText);
  expect(hintTextFinder, findsOneWidget,
      reason: 'Expected to find hint text "$hintText"');

  final textField = find.widgetWithText(TextField, hintText);
  if (textField.evaluate().isNotEmpty) {
    await tester.tap(textField);
    await tester.pumpAndSettle(TestConfig.shortWait);
    await tester.enterText(textField, text);
    await tester.pumpAndSettle(TestConfig.shortWait);
    return;
  }

  await tester.tap(hintTextFinder);
  await tester.pumpAndSettle(TestConfig.shortWait);
  await tester.enterText(hintTextFinder, text);
  await tester.pumpAndSettle(TestConfig.shortWait);
}

/// Enters text into a TextField found by its finder.
Future<void> enterTextInField(
  WidgetTester tester,
  Finder finder,
  String text,
) async {
  await tester.tap(finder);
  await tester.pumpAndSettle(TestConfig.shortWait);
  await tester.enterText(finder, text);
  await tester.pumpAndSettle(TestConfig.shortWait);
}

/// Scrolls until a widget is visible, then taps it.
Future<void> scrollAndTap(
  WidgetTester tester,
  Finder finder, {
  Finder? scrollable,
}) async {
  final scroll = scrollable ?? find.byType(Scrollable).first;
  await tester.scrollUntilVisible(finder, 100.0, scrollable: scroll);
  await tester.pumpAndSettle(TestConfig.shortWait);
  await tester.tap(finder);
  await tester.pumpAndSettle(TestConfig.shortWait);
}

/// Generates a unique string for test isolation.
String uniqueString(String prefix) {
  return '${prefix}_${DateTime.now().millisecondsSinceEpoch}';
}

/// Ensures the app is at the home screen.
Future<void> ensureAtHome(WidgetTester tester) async {
  await tester.pumpAndSettle(TestConfig.mediumWait);
  if (find.text('FilmMosaic').evaluate().isEmpty) {
    appRouter.go('/home');
    await tester.pumpAndSettle(TestConfig.mediumWait);
  }
}

/// Taps the bottom navigation item at the given index.
Future<void> tapBottomNav(WidgetTester tester, int index) async {
  final icons = [
    Icons.home,
    Icons.search,
    Icons.dynamic_feed,
    Icons.person,
  ];
  await tester.tap(find.byIcon(icons[index]));
  await tester.pumpAndSettle(TestConfig.mediumWait);
}

/// Takes a screenshot for debugging (only works in integration tests).
Future<void> takeScreenshot(
    IntegrationTestWidgetsFlutterBinding binding, String name) async {
  await binding.takeScreenshot('$name.png');
}
