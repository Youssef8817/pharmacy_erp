import 'dart:async';
import 'dart:developer' as developer;

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:front/core/exceptions/app_exceptions.dart';
import 'package:front/core/token_storage.dart';

import 'api_client_interface.dart';

/// Dio-backed [ApiClientInterface].
///
/// Responsibilities, in exactly one place each:
/// - attach the bearer token (unless `extra['skipAuth']`),
/// - map every transport failure to a typed [AppException] once,
/// - on a 401 for an authenticated non-auth endpoint, clear the session and
///   notify [onSessionExpired] so the app returns to the login screen.
///
/// The backend uses Laravel Sanctum personal access tokens without expiry,
/// so there is deliberately **no** refresh-token flow: a 401 means the
/// token was revoked/expired server-side and the only recovery is login.
class ApiClient implements ApiClientInterface {
  @override
  final Dio dio;

  @override
  final TokenStorage tokenStorage;

  /// Invoked after the stored token is cleared following a server 401.
  final void Function()? onSessionExpired;

  final String publicApiKey;

  ApiClient({
    required this.dio,
    required this.tokenStorage,
    this.onSessionExpired,
    this.publicApiKey = '',
  }) {
    dio.interceptors.add(_authInterceptor());
    if (kDebugMode) {
      dio.interceptors.add(
        LogInterceptor(
          requestBody: true,
          responseBody: true,
          requestHeader: true,
          responseHeader: false,
          error: true,
          logPrint: (obj) => developer.log(_redact('$obj'), name: 'HttpClient'),
        ),
      );
    }
  }

  static String _redact(String text) {
    return text
        .replaceAllMapped(
          RegExp(r'Bearer\s+\S+', caseSensitive: false),
          (_) => 'Bearer <redacted>',
        )
        .replaceAllMapped(
          RegExp(
            r'("(?:password|password_confirmation|token)"\s*:\s*")[^"]*(")',
          ),
          (m) => '${m[1]}<redacted>${m[2]}',
        );
  }

  Interceptor _authInterceptor() {
    return InterceptorsWrapper(
      onRequest: (options, handler) async {
        if (options.extra['skipAuth'] == true) {
          if (publicApiKey.isNotEmpty) {
            options.headers['X-API-Key'] = publicApiKey;
          }
        } else {
          final token = await tokenStorage.readAccessToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          // Owner multi-pharmacy workspace: the backend resolves the
          // active pharmacy from this header (validated against the
          // caller's accessible pharmacies server-side).
          final pharmacyId = await tokenStorage.readActivePharmacyId();
          if (pharmacyId != null) {
            options.headers['X-Pharmacy-Id'] = '$pharmacyId';
          }
        }
        options.headers['Accept'] = 'application/json';
        if (options.data != null) {
          options.headers['Content-Type'] = 'application/json';
        }
        handler.next(options);
      },
      onError: (error, handler) async {
        final path = error.requestOptions.path;
        final isAuthEndpoint =
            path.endsWith('/login') ||
            path.endsWith('/register') ||
            path.endsWith('/refresh');
        final skipAuth = error.requestOptions.extra['skipAuth'] == true;

        if (error.response?.statusCode == 401 && !isAuthEndpoint && !skipAuth) {
          await tokenStorage.clear();
          onSessionExpired?.call();
          handler.reject(
            DioException(
              requestOptions: error.requestOptions,
              error: const AuthException(
                'Session expired, please sign in again',
                code: 'UNAUTHORIZED',
              ),
              type: DioExceptionType.badResponse,
              response: error.response,
            ),
          );
          return;
        }

        handler.reject(
          DioException(
            requestOptions: error.requestOptions,
            error: _mapDioError(error),
            type: error.type,
            response: error.response,
          ),
        );
      },
    );
  }

  /// Maps a raw [DioException] to a typed [AppException]. Called exactly
  /// once, in the interceptor; the verb helpers below rethrow it as-is.
  AppException _mapDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.badResponse:
        return ApiException.fromDioError(error);
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return NetworkException(
          'Connection timed out',
          code: 'TIMEOUT',
          originalError: error,
          stackTrace: error.stackTrace,
        );
      case DioExceptionType.badCertificate:
        return NetworkException(
          'SSL certificate error',
          code: 'SSL_ERROR',
          originalError: error,
          stackTrace: error.stackTrace,
        );
      case DioExceptionType.cancel:
        return NetworkException(
          'Request cancelled',
          code: 'CANCELLED',
          originalError: error,
          stackTrace: error.stackTrace,
        );
      case DioExceptionType.connectionError:
      case DioExceptionType.unknown:
        return NetworkException(
          'No internet connection',
          code: 'NO_CONNECTION',
          originalError: error,
          stackTrace: error.stackTrace,
        );
    }
  }

  AppException _asAppException(DioException error) {
    final inner = error.error;
    if (inner is AppException) {
      return inner;
    }
    return _mapDioError(error);
  }

  Options? _options(
    Map<String, dynamic>? headers, [
    Map<String, dynamic>? extra,
  ]) {
    if ((headers == null || headers.isEmpty) &&
        (extra == null || extra.isEmpty)) {
      return null;
    }
    return Options(headers: headers, extra: extra);
  }

  @override
  Future<Response<dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
  }) async {
    try {
      return await dio.get<dynamic>(
        path,
        queryParameters: queryParameters,
        cancelToken: cancelToken,
        options: _options(headers, extra),
      );
    } on DioException catch (e) {
      throw _asAppException(e);
    }
  }

  @override
  Future<Response<dynamic>> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
  }) async {
    try {
      return await dio.post<dynamic>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: _options(headers, extra),
      );
    } on DioException catch (e) {
      throw _asAppException(e);
    }
  }

  @override
  Future<Response<dynamic>> put(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
  }) async {
    try {
      return await dio.put<dynamic>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: _options(headers, extra),
      );
    } on DioException catch (e) {
      throw _asAppException(e);
    }
  }

  @override
  Future<Response<dynamic>> delete(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
  }) async {
    try {
      return await dio.delete<dynamic>(
        path,
        queryParameters: queryParameters,
        options: _options(headers, extra),
      );
    } on DioException catch (e) {
      throw _asAppException(e);
    }
  }

  @override
  Future<void> setToken(String? token) async {
    if (token == null) {
      await tokenStorage.clear();
    } else {
      await tokenStorage.writeAccessToken(token);
    }
  }

  @override
  Future<void> clearSession() => tokenStorage.clear();
}
