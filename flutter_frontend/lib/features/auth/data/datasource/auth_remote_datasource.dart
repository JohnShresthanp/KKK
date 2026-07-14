import 'package:flutter_frontend/core/network/api_constants.dart';
import 'package:flutter_frontend/core/network/dio_client.dart';

class AuthRemoteDataSource {
  final DioClient _dioClient = DioClient();

  Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await _dioClient.post(
      ApiConstants.login,
      data: {'email': email, 'password': password},
    );
    return response.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> register(String username, String email, String password) async {
    final response = await _dioClient.post(
      ApiConstants.register,
      data: {
        'username': username,
        'email': email,
        'password': password,
        'confirmPassword': password,
      },
    );
    return response.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> verifyOtp(String email, String otp) async {
    final response = await _dioClient.post(
      '/auth/verify-otp',
      data: {'email': email, 'otp': otp},
    );
    return response.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> resendOtp(String email) async {
    final response = await _dioClient.post(
      '/auth/resend-otp',
      data: {'email': email},
    );
    return response.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> forgotPassword(String email) async {
    final response = await _dioClient.post(
      '/auth/forgot-password',
      data: {'email': email},
    );
    return response.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> resetPassword(String token, String password, String confirmPassword) async {
    final response = await _dioClient.post(
      '/auth/reset-password',
      data: {
        'token': token,
        'password': password,
        'confirmPassword': confirmPassword,
      },
    );
    return response.data as Map<String, dynamic>;
  }

  Future<void> logout() async {
    try {
      await _dioClient.post(ApiConstants.logout);
    } catch (_) {}
  }

  Future<Map<String, dynamic>> refreshToken(String refreshToken) async {
    final response = await _dioClient.post(
      ApiConstants.refreshToken,
      data: {'refreshToken': refreshToken},
    );
    return response.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> googleSignIn(String idToken) async {
    final response = await _dioClient.post(
      '/auth/google/mobile',
      data: {'idToken': idToken},
    );
    return response.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> updateGenres(List<String> genres) async {
    final response = await _dioClient.put(
      '/users/me/genres',
      data: {'genres': genres},
    );
    return response.data as Map<String, dynamic>;
  }
}
