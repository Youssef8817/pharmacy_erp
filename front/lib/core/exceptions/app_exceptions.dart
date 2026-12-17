import 'package:dio/dio.dart';

abstract class AppException implements Exception {
  final String message;
  final String? code;
  final dynamic originalError;
  final StackTrace? stackTrace;

  const AppException(
    this.message, {
    this.code,
    this.originalError,
    this.stackTrace,
  });

  @override
  String toString() =>
      'AppException: $message${code != null ? ' (code: $code)' : ''}';
}

class NetworkException extends AppException {
  const NetworkException(
    super.message, {
    super.code,
    super.originalError,
    super.stackTrace,
  });

  factory NetworkException.fromDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return NetworkException(
          'Connection timeout',
          code: 'TIMEOUT',
          originalError: e,
          stackTrace: e.stackTrace,
        );
      case DioExceptionType.connectionError:
        return NetworkException(
          'No internet connection',
          code: 'NO_CONNECTION',
          originalError: e,
          stackTrace: e.stackTrace,
        );
      case DioExceptionType.badCertificate:
        return NetworkException(
          'SSL certificate error',
          code: 'SSL_ERROR',
          originalError: e,
          stackTrace: e.stackTrace,
        );
      case DioExceptionType.cancel:
        return NetworkException(
          'Request cancelled',
          code: 'CANCELLED',
          originalError: e,
          stackTrace: e.stackTrace,
        );
      default:
        return NetworkException(
          'Network error: ${e.message}',
          code: 'NETWORK_ERROR',
          originalError: e,
          stackTrace: e.stackTrace,
        );
    }
  }
}

class ApiException extends AppException {
  final int? statusCode;
  final Map<String, dynamic>? responseData;

  const ApiException(
    super.message, {
    this.statusCode,
    this.responseData,
    super.code,
    super.originalError,
    super.stackTrace,
  });

  factory ApiException.fromDioError(DioException e) {
    final statusCode = e.response?.statusCode;
    final data = e.response?.data;
    String message = 'API error';
    String code = 'API_ERROR';

    if (data is Map<String, dynamic>) {
      message =
          data['message']?.toString() ??
          data['error']?.toString() ??
          'API error: $statusCode';
      code = data['code']?.toString() ?? 'API_ERROR';
    } else if (e.message != null) {
      message = e.message!;
    }

    switch (statusCode) {
      case 400:
        code = 'VALIDATION_ERROR';
        break;
      case 401:
        code = 'UNAUTHORIZED';
        break;
      case 403:
        code = 'FORBIDDEN';
        break;
      case 404:
        code = 'NOT_FOUND';
        break;
      case 409:
        code = 'CONFLICT';
        break;
      case 422:
        code = 'UNPROCESSABLE_ENTITY';
        break;
      case 429:
        code = 'RATE_LIMITED';
        break;
      case 500:
      case 502:
      case 503:
        code = 'SERVER_ERROR';
        break;
    }

    return ApiException(
      message,
      statusCode: statusCode,
      responseData: data is Map<String, dynamic> ? data : null,
      code: code,
      originalError: e,
      stackTrace: e.stackTrace,
    );
  }

  bool get isUnauthorized => statusCode == 401;
  bool get isForbidden => statusCode == 403;
  bool get isNotFound => statusCode == 404;
  bool get isServerError => statusCode != null && statusCode! >= 500;
  bool get isValidationError => statusCode == 400 || statusCode == 422;

  /// Laravel 422 responses carry `errors: {field: ["msg", ...]}`.
  /// Flattened to `field: msg1, msg2` for display; empty when absent.
  Map<String, String> get fieldErrors {
    final raw = responseData?['errors'];
    if (raw is! Map) return const {};
    return raw.map(
      (key, value) => MapEntry(
        key.toString(),
        value is List ? value.join(', ') : value.toString(),
      ),
    );
  }
}

class AuthException extends AppException {
  const AuthException(
    super.message, {
    super.code,
    super.originalError,
    super.stackTrace,
  });

  factory AuthException.unauthorized() => const AuthException(
    'Session expired, please login again',
    code: 'UNAUTHORIZED',
  );
  bool get isUnauthorized => code == 'UNAUTHORIZED';

  factory AuthException.invalidCredentials() => const AuthException(
    'Invalid email or password',
    code: 'INVALID_CREDENTIALS',
  );
  factory AuthException.tokenExpired() =>
      const AuthException('Token expired', code: 'TOKEN_EXPIRED');
  factory AuthException.tokenRefreshFailed() => const AuthException(
    'Failed to refresh token',
    code: 'TOKEN_REFRESH_FAILED',
  );
}

class StorageException extends AppException {
  const StorageException(
    super.message, {
    super.code,
    super.originalError,
    super.stackTrace,
  });
}

class ValidationException extends AppException {
  final Map<String, String> fieldErrors;

  const ValidationException(
    super.message, {
    required this.fieldErrors,
    super.code,
    super.originalError,
    super.stackTrace,
  });

  factory ValidationException.fromMap(Map<String, dynamic> errors) {
    final fieldErrors = <String, String>{};
    errors.forEach((key, value) {
      fieldErrors[key] = value.toString();
    });
    return ValidationException(
      'Validation failed',
      fieldErrors: fieldErrors,
      code: 'VALIDATION_ERROR',
    );
  }
}

class SyncException extends AppException {
  const SyncException(
    super.message, {
    super.code,
    super.originalError,
    super.stackTrace,
  });
}

class OfflineException extends AppException {
  const OfflineException(
    super.message, {
    super.code,
    super.originalError,
    super.stackTrace,
  });
}

/// User-presentable message for any caught error: the server's message for
/// API failures (plus flattened Laravel field errors), never a raw
/// `toString()` dump of the exception type.
String userMessageOf(Object error) {
  if (error is ApiException) {
    final fieldErrors = error.fieldErrors;
    if (fieldErrors.isEmpty) return error.message;
    final details = fieldErrors.values.join('\n');
    return details.isEmpty ? error.message : details;
  }
  if (error is AppException) return error.message;
  return error.toString();
}
