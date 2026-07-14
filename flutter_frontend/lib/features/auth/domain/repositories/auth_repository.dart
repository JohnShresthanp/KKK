import 'package:flutter_frontend/features/auth/domain/entities/user.dart';

abstract class AuthRepository {
  Future<dynamic> login(String email, String password);
  Future<dynamic> register(String username, String email, String password);
  Future<AuthUser> verifyOtp(String email, String otp);
  Future<void> resendOtp(String email);
  Future<void> forgotPassword(String email);
  Future<void> resetPassword(String token, String password, String confirmPassword);
  Future<AuthUser> googleSignIn(String idToken);
  Future<void> logout();
  Future<AuthUser?> getCurrentUser();
  Future<bool> isLoggedIn();
  Future<String?> getToken();
  Future<AuthUser> updateGenres(List<String> genres);
}
