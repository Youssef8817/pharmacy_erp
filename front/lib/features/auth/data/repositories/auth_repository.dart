import 'package:front/core/api_client_interface.dart';
import '../models/auth.dart';

class AuthRepository {
  final ApiClientInterface apiClient;
  AuthRepository(this.apiClient);

  Future<LoginResponse> login(LoginRequest request) async {
    final res = await apiClient.post('/auth/login', data: request.toJson());
    return LoginResponse.fromJson(res.data as Map<String, dynamic>);
  }

  Future<LoginResponse> register(RegisterRequest request) async {
    final res = await apiClient.post('/auth/register', data: request.toJson());
    return LoginResponse.fromJson(res.data as Map<String, dynamic>);
  }

  Future<User> getProfile() async {
    final res = await apiClient.get('/auth/me');
    return User.fromJson(res.data as Map<String, dynamic>);
  }

  Future<void> logout() async {
    await apiClient.post('/auth/logout');
  }

  Future<void> refreshToken() async {
    await apiClient.post('/auth/refresh');
  }
}