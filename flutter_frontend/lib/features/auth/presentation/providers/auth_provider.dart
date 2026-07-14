import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_frontend/core/auth_state.dart';
import 'package:flutter_frontend/features/auth/domain/entities/user.dart';
import 'package:flutter_frontend/features/auth/data/repository/auth_repository_impl.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthProvider extends ChangeNotifier {
  final AuthRepositoryImpl _authRepository = AuthRepositoryImpl();

  AuthUser? _user;
  bool _isLoading = false;
  String? _error;
  String? _pendingEmail;
  bool _requiresVerification = false;

  AuthUser? get user => _user;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _user != null;
  String? get error => _error;
  bool get isAdmin => _user?.isAdmin ?? false;
  String? get pendingEmail => _pendingEmail;
  bool get requiresVerification => _requiresVerification;

  Future<void> checkAuthStatus() async {
    _user = await _authRepository.getCurrentUser();
    AuthState.setAuthenticated(_user != null);
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    _requiresVerification = false;
    _pendingEmail = null;
    notifyListeners();

    try {
      final result = await _authRepository.login(email, password);
      if (result is Map<String, dynamic> && result['requiresVerification'] == true) {
        _requiresVerification = true;
        _pendingEmail = result['email'] as String? ?? email;
        _isLoading = false;
        notifyListeners();
        return false;
      }
      _user = result as AuthUser;
      AuthState.setAuthenticated(true);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      final errorData = _extractErrorData(e);
      if (errorData != null && errorData['requiresVerification'] == true) {
        _requiresVerification = true;
        _pendingEmail = errorData['email'] as String? ?? email;
        _isLoading = false;
        notifyListeners();
        return false;
      }
      _error = _extractErrorMessage(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register(String username, String email, String password) async {
    _isLoading = true;
    _error = null;
    _requiresVerification = false;
    _pendingEmail = null;
    notifyListeners();

    try {
      final result = await _authRepository.register(username, email, password);
      if (result is Map<String, dynamic> && result['requiresVerification'] == true) {
        _requiresVerification = true;
        _pendingEmail = result['email'] as String? ?? email;
        _isLoading = false;
        notifyListeners();
        return false;
      }
      _user = result as AuthUser;
      AuthState.setAuthenticated(true);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = _extractErrorMessage(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> verifyOtp(String email, String otp) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _user = await _authRepository.verifyOtp(email, otp);
      AuthState.setAuthenticated(true);
      _requiresVerification = false;
      _pendingEmail = null;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = _extractErrorMessage(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> resendOtp(String email) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _authRepository.resendOtp(email);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = _extractErrorMessage(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> forgotPassword(String email) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _authRepository.forgotPassword(email);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = _extractErrorMessage(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> resetPassword(String token, String password, String confirmPassword) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _authRepository.resetPassword(token, password, confirmPassword);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = _extractErrorMessage(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> googleSignIn() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final GoogleSignIn googleSignIn = GoogleSignIn(
        scopes: ['email', 'profile'],
        serverClientId: '104051299719-kjb7t22hkrqbqgsph9bbaml1gim6nrc0.apps.googleusercontent.com',
      );
      await googleSignIn.signOut();
      final account = await googleSignIn.signIn();
      if (account == null) {
        _isLoading = false;
        notifyListeners();
        return false;
      }
      final authentication = await account.authentication;
      final idToken = authentication.idToken;
      if (idToken == null) {
        _error = 'Failed to get Google ID token';
        _isLoading = false;
        notifyListeners();
        return false;
      }
      _user = await _authRepository.googleSignIn(idToken);
      AuthState.setAuthenticated(true);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = _extractErrorMessage(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await _authRepository.logout();
    _user = null;
    AuthState.setAuthenticated(false);
    notifyListeners();
  }

  Future<bool> updateGenres(List<String> genres) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _user = await _authRepository.updateGenres(genres);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = _extractErrorMessage(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  Map<String, dynamic>? _extractErrorData(dynamic e) {
    if (e is DioException && e.response?.data != null) {
      final data = e.response!.data;
      if (data is Map<String, dynamic>) {
        return data;
      }
    }
    return null;
  }

  String _extractErrorMessage(dynamic e) {
    if (e is DioException && e.response?.data != null) {
      final data = e.response!.data;
      if (data is Map<String, dynamic> && data.containsKey('message')) {
        return data['message'] as String;
      }
      if (data is Map<String, dynamic> && data.containsKey('errors')) {
        final errors = data['errors'] as List;
        if (errors.isNotEmpty) {
          return errors.map((e) => e['message']).join(', ');
        }
      }
    }
    return 'An unexpected error occurred. Please try again.';
  }
}
