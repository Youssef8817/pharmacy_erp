import 'package:json_annotation/json_annotation.dart';

part 'api_response.g.dart';

@JsonSerializable()
class ErrorResponse {
  final String message;
  final Map<String, List<String>>? errors;

  const ErrorResponse({
    required this.message,
    this.errors,
  });

  factory ErrorResponse.fromJson(Map<String, dynamic> json) => _$ErrorResponseFromJson(json);
  Map<String, dynamic> toJson() => _$ErrorResponseToJson(this);

  ErrorResponse copyWith({
    String? message,
    Map<String, List<String>>? errors,
  }) {
    return ErrorResponse(
      message: message ?? this.message,
      errors: errors ?? this.errors,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ErrorResponse &&
          runtimeType == other.runtimeType &&
          message == other.message &&
          errors == other.errors;

  @override
  int get hashCode => Object.hash(message, errors);

  @override
  String toString() => 'ErrorResponse(message: $message, errors: $errors)';
}

@JsonSerializable()
class ApiException {
  final int statusCode;
  final String message;
  final Map<String, List<String>>? errors;

  const ApiException({
    required this.statusCode,
    required this.message,
    this.errors,
  });

  factory ApiException.fromJson(Map<String, dynamic> json) => _$ApiExceptionFromJson(json);
  Map<String, dynamic> toJson() => _$ApiExceptionToJson(this);

  ApiException copyWith({
    int? statusCode,
    String? message,
    Map<String, List<String>>? errors,
  }) {
    return ApiException(
      statusCode: statusCode ?? this.statusCode,
      message: message ?? this.message,
      errors: errors ?? this.errors,
    );
  }

  String get userMessage {
    if (errors != null && errors!.isNotEmpty) {
      return errors!.values.expand((e) => e).join(', ');
    }
    return message;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ApiException &&
          runtimeType == other.runtimeType &&
          statusCode == other.statusCode &&
          message == other.message &&
          errors == other.errors;

  @override
  int get hashCode => Object.hash(statusCode, message, errors);

  @override
  String toString() => 'ApiException(statusCode: $statusCode, message: $message, errors: $errors)';
}