import 'package:dio/dio.dart';
import 'package:front/core/token_storage.dart';

/// Minimal HTTP surface used by repositories.
///
/// Implementations throw typed [AppException]s (see
/// `core/exceptions/app_exceptions.dart`); callers must not inspect
/// [DioException]s or message strings.
abstract class ApiClientInterface {
  Dio get dio;

  Future<Response<dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
  });

  Future<Response<dynamic>> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
  });

  Future<Response<dynamic>> put(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
  });

  Future<Response<dynamic>> delete(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
  });

  /// Persists [token] as the session token, or clears the session when null.
  Future<void> setToken(String? token);

  /// Drops the stored session token (logout / expiry).
  Future<void> clearSession();

  /// Exposed for TokenStorage wiring.
  TokenStorage get tokenStorage;
}
