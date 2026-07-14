import 'dart:convert';
import 'package:flutter_frontend/core/storage/secure_storage.dart';
import 'package:flutter_frontend/features/auth/data/datasource/auth_remote_datasource.dart';
import 'package:flutter_frontend/features/auth/data/models/auth_response.dart';
import 'package:flutter_frontend/features/auth/domain/entities/user.dart';
import 'package:flutter_frontend/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remoteDataSource = AuthRemoteDataSource();
  final SecureStorage _secureStorage = SecureStorage();

  @override
  Future<dynamic> login(String email, String password) async {
    final response = await _remoteDataSource.login(email, password);
    if (response['requiresVerification'] == true) {
      return response;
    }
    final authResponse = AuthResponse.fromJson(response);
    await _secureStorage.saveToken(authResponse.token);
    await _secureStorage.saveRefreshToken(authResponse.refreshToken);
    await _secureStorage.saveUserData(jsonEncode(authResponse.user));
    return authResponse.user;
  }

  @override
  Future<dynamic> register(String username, String email, String password) async {
    final response = await _remoteDataSource.register(username, email, password);
    if (response['requiresVerification'] == true) {
      return response;
    }
    final authResponse = AuthResponse.fromJson(response);
    await _secureStorage.saveToken(authResponse.token);
    await _secureStorage.saveRefreshToken(authResponse.refreshToken);
    await _secureStorage.saveUserData(jsonEncode(authResponse.user));
    return authResponse.user;
  }

  @override
  Future<AuthUser> verifyOtp(String email, String otp) async {
    final response = await _remoteDataSource.verifyOtp(email, otp);
    final authResponse = AuthResponse.fromJson(response);
    await _secureStorage.saveToken(authResponse.token);
    await _secureStorage.saveRefreshToken(authResponse.refreshToken);
    await _secureStorage.saveUserData(jsonEncode(authResponse.user));
    return authResponse.user;
  }

  @override
  Future<void> resendOtp(String email) async {
    await _remoteDataSource.resendOtp(email);
  }

  @override
  Future<void> forgotPassword(String email) async {
    await _remoteDataSource.forgotPassword(email);
  }

  @override
  Future<void> resetPassword(String token, String password, String confirmPassword) async {
    await _remoteDataSource.resetPassword(token, password, confirmPassword);
  }

  @override
  Future<void> logout() async {
    await _remoteDataSource.logout();
    await _secureStorage.clearAll();
  }

  @override
  Future<AuthUser> googleSignIn(String idToken) async {
    final response = await _remoteDataSource.googleSignIn(idToken);
    final authResponse = AuthResponse.fromJson(response);
    await _secureStorage.saveToken(authResponse.token);
    await _secureStorage.saveRefreshToken(authResponse.refreshToken);
    await _secureStorage.saveUserData(jsonEncode(authResponse.user));
    return authResponse.user;
  }

  Future<void> saveTokens(String token, String? refreshToken) async {
    await _secureStorage.saveToken(token);
    if (refreshToken != null) {
      await _secureStorage.saveRefreshToken(refreshToken);
    }
  }

  @override
  Future<AuthUser?> getCurrentUser() async {
    final userData = await _secureStorage.getUserData();
    final token = await _secureStorage.getToken();
    if (userData == null || token == null) return null;
    try {
      final userJson = await _secureStorage.getUserData();
      if (userJson == null) return null;
      final data = Map<String, dynamic>.from(jsonDecode(userJson) as Map);
      return AuthUser(
        id: data['id'] as int,
        username: data['username'] as String,
        email: data['email'] as String,
        displayName: data['display_name'] as String?,
        avatarUrl: data['avatar_url'] as String?,
        bio: data['bio'] as String?,
        role: data['role'] as String? ?? 'user',
        isVerified: data['is_verified'] as bool? ?? false,
        token: token,
        genrePreferences: (data['genrePreferences'] as List<dynamic>?)?.cast<String>() ?? [],
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Future<bool> isLoggedIn() async {
    final token = await _secureStorage.getToken();
    return token != null;
  }

  @override
  Future<String?> getToken() async {
    return await _secureStorage.getToken();
  }

  @override
  Future<AuthUser> updateGenres(List<String> genres) async {
    final response = await _remoteDataSource.updateGenres(genres);
    final userData = response['data'] as Map<String, dynamic>? ?? response;
    final currentData = await _secureStorage.getUserData();
    final current = currentData != null ? Map<String, dynamic>.from(jsonDecode(currentData) as Map) : {};
    current['genrePreferences'] = genres;
    final updatedUser = AuthUser(
      id: userData['id'] as int? ?? current['id'] as int? ?? 0,
      username: userData['username'] as String? ?? current['username'] as String? ?? '',
      email: current['email'] as String? ?? '',
      displayName: current['display_name'] as String?,
      avatarUrl: current['avatar_url'] as String?,
      bio: current['bio'] as String?,
      role: current['role'] as String? ?? 'user',
      isVerified: current['is_verified'] as bool? ?? false,
      genrePreferences: genres,
    );
    await _secureStorage.saveUserData(jsonEncode(updatedUser.toJson()));
    return updatedUser;
  }
}
