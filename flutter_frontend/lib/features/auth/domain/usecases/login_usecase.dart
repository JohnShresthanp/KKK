import 'package:flutter_frontend/features/auth/domain/repositories/auth_repository.dart';

class LoginUseCase {
  final AuthRepository repository;

  LoginUseCase(this.repository);

  Future<dynamic> execute(String email, String password) {
    return repository.login(email, password);
  }
}
