import 'package:dio/dio.dart';

abstract class ApiClientInterface {
  Dio get dio;
  Future<Response<dynamic>> get(String path, {Map<String, dynamic>? queryParameters});
  Future<Response<dynamic>> post(String path, {dynamic data});
  Future<Response<dynamic>> put(String path, {dynamic data});
  Future<Response<dynamic>> delete(String path);
  Future<void> setToken(String? token);
}