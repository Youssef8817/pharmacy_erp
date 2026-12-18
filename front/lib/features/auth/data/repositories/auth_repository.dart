import 'package:front/core/api_client_interface.dart';
import 'package:front/core/json_helpers.dart';
import 'package:front/features/auth/data/models/auth.dart';

class AuthRepository {
  final ApiClientInterface _api;

  AuthRepository(this._api);

  Future<LoginResponse> login(LoginRequest request) async {
    final res = await _api.post('/v1/login', data: request.toJson());
    return LoginResponse.fromJson(bodyMap(res.data));
  }

  Future<LoginResponse> register(RegisterRequest request) async {
    final res = await _api.post('/v1/register', data: request.toJson());
    return LoginResponse.fromJson(bodyMap(res.data));
  }

  Future<User> getProfile() async {
    final res = await _api.get('/v1/me');
    final body = bodyMap(res.data);
    // Tolerate both the legacy flat shape and a `{user: ...}` wrapper.
    return User.fromJson(body['user'] is Map ? bodyMap(body['user']) : body);
  }

  Future<void> logout() async {
    await _api.post('/v1/logout');
  }

  /// Rotates the Sanctum token: creates a new one and revokes the current
  /// one server-side. Only valid while the current token still works;
  /// an already-invalid token surfaces a 401 and the caller must re-login.
  Future<void> resetPassword(String email) async {
    await _api.post('/v1/forgot-password', data: {'email': email});
  }

  Future<String> refreshToken() async {
    final res = await _api.post('/v1/refresh');
    final token = asStringOr(bodyMap(res.data)['token'], '');
    if (token.isNotEmpty) {
      await _api.setToken(token);
    }
    return token;
  }
}