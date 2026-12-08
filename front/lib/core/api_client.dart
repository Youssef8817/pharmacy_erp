import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ApiClient {
  final Dio dio;
  final FlutterSecureStorage storage = const FlutterSecureStorage();
  ApiClient({String baseUrl = 'http://127.0.0.1:8000/api'})
      : dio = Dio(BaseOptions(baseUrl: baseUrl, connectTimeout: const Duration(seconds: 15))) {
    dio.interceptors.add(InterceptorsWrapper(onRequest: (o, h) async {
      final t = await storage.read(key: 'token');
      if (t != null) o.headers['Authorization'] = 'Bearer $t';
      return h.next(o);
    }));
  }

  Future<void> setToken(String? t) async {
    if (t == null) {
      await storage.delete(key: 'token');
    } else {
      await storage.write(key: 'token', value: t);
    }
  }
}
