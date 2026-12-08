import 'package:dio/dio.dart';

class AuthRepository {
  final Dio dio;
  AuthRepository(this.dio);
  Future<String> login(String email, String password) async {
    final res = await dio.post('/auth/login', data: {'email': email, 'password': password});
    return (res.data as Map<String, dynamic>)['token'] as String;
  }
}
