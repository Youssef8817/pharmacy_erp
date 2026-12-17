import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_secure_storage/test/test_flutter_secure_storage_platform.dart';
import 'package:flutter_secure_storage_platform_interface/flutter_secure_storage_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:front/core/api_client_interface.dart';
import 'package:front/core/token_storage.dart';
import 'package:mocktail/mocktail.dart';

/// Configurable [Connectivity] fake: no platform channels involved.
class FakeConnectivity extends Mock implements Connectivity {
  FakeConnectivity([
    List<ConnectivityResult> results = const [ConnectivityResult.wifi],
  ]) {
    when(checkConnectivity).thenAnswer((_) async => results);
    when(() => onConnectivityChanged).thenAnswer((_) => Stream.value(results));
  }
}

/// In-memory secure-storage backed by the plugin's official test
/// platform. [store] is the live backing map the test can assert on.
TokenStorage createTokenStorage(Map<String, String> store) {
  TestWidgetsFlutterBinding.ensureInitialized();
  FlutterSecureStoragePlatform.instance = TestFlutterSecureStoragePlatform(
    store,
  );
  return TokenStorage(const FlutterSecureStorage());
}

void clearSecureStorageMock() {
  FlutterSecureStoragePlatform.instance = TestFlutterSecureStoragePlatform(
    <String, String>{},
  );
}

typedef ApiHandler = Future<Response<dynamic>> Function(
  String method,
  String path,
  Map<String, dynamic>? queryParameters,
  dynamic data,
);

/// Scripted [ApiClientInterface] for repository tests. Implementations
/// can assert on paths and return canned Laravel-shaped payloads.
class FakeApiClient implements ApiClientInterface {
  final ApiHandler handler;
  final List<String> requestedPaths = [];
  String? token;

  FakeApiClient(this.handler);

  Response<dynamic> _response(
    String path,
    dynamic data, {
    int statusCode = 200,
  }) {
    return Response<dynamic>(
      data: data,
      statusCode: statusCode,
      requestOptions: RequestOptions(path: path),
    );
  }

  Future<Response<dynamic>> _call(
    String method,
    String path, {
    Map<String, dynamic>? queryParameters,
    dynamic data,
  }) async {
    requestedPaths.add('$method $path');
    return handler(method, path, queryParameters, data);
  }

  @override
  Dio get dio => throw UnimplementedError('FakeApiClient has no Dio');

  @override
  TokenStorage get tokenStorage =>
      throw UnimplementedError('FakeApiClient has no TokenStorage');

  @override
  Future<Response<dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
  }) => _call('GET', path, queryParameters: queryParameters);

  @override
  Future<Response<dynamic>> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
  }) => _call('POST', path, queryParameters: queryParameters, data: data);

  @override
  Future<Response<dynamic>> put(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
  }) => _call('PUT', path, queryParameters: queryParameters, data: data);

  @override
  Future<Response<dynamic>> delete(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
  }) => _call('DELETE', path, queryParameters: queryParameters);

  @override
  Future<void> setToken(String? value) async => token = value;

  @override
  Future<void> clearSession() async => token = null;

  /// Convenience for handlers that need to fabricate a 200 response.
  Response<dynamic> ok(String path, dynamic data) =>
      _response(path, data, statusCode: 200);
}

/// Dio adapter returning scripted responses for real [ApiClient] tests.
class FakeHttpAdapter implements HttpClientAdapter {
  final Future<ResponseBody> Function(RequestOptions options) handler;

  FakeHttpAdapter(this.handler);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requestStream?.listen((_) {});
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}
