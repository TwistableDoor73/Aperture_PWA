import '../services/auth_service.dart';

class AuthRepository {
  AuthRepository(this._service);

  final AuthService _service;

  Future<LoginResponse> login({required String login, required String password}) {
    return _service.login(login: login, password: password);
  }

  Future<void> register({
    required String login,
    required String password,
    required String name,
    required String username,
    required String birthdate,
  }) {
    return _service.register(
      login: login,
      password: password,
      name: name,
      username: username,
      birthdate: birthdate,
    );
  }
}
