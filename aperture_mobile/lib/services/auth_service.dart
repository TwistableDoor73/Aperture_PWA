import '../models/user_model.dart';
import 'api_client.dart';

class LoginResponse {
  final String token;
  final UserModel user;

  const LoginResponse({required this.token, required this.user});
}

class AuthService {
  AuthService(this._client);

  final ApiClient _client;

  Future<LoginResponse> login({required String login, required String password}) async {
    final json = await _client.post('/login', body: {
      'login': login,
      'password': password,
    });

    if (json is! Map<String, dynamic>) {
      throw ApiException('Invalid login response');
    }

    final token = json['token']?.toString() ?? '';
    if (token.isEmpty) {
      throw ApiException('Missing token in login response');
    }

    final userJson = json['user'];
    if (userJson is! Map<String, dynamic>) {
      throw ApiException('Missing user in login response');
    }

    return LoginResponse(
      token: token,
      user: UserModel.fromJson(userJson),
    );
  }

  Future<void> register({
    required String login,
    required String password,
    required String name,
    required String username,
    required String birthdate,
  }) async {
    final payload = <String, dynamic>{
      'username': username,
      'name': name,
      'password': password,
      'birthdate': birthdate,
    };

    if (login.contains('@')) {
      payload['email'] = login;
    } else {
      payload['mobile'] = login;
    }

    await _client.post('/register', body: payload);
  }
}
