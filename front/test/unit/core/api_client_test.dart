import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:front/core/api_client.dart';
import 'package:front/core/exceptions/app_exceptions.dart';

import '../../helpers/test_helpers.dart';

ResponseBody _jsonBody(Object? data, int statusCode) {
  return ResponseBody.fromString(
    jsonEncode(data),
    statusCode,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}

void main() {
  group('ApiClient', () {
    late Map<String, String> store;
    late bool sessionExpiredCalled;

    setUp(() {
      store = {};
      sessionExpiredCalled = false;
    });

    tearDown(clearSecureStorageMock);

    ApiClient buildClient(
      Future<ResponseBody> Function(RequestOptions) handler, {
      String publicApiKey = '',
    }) {
      final dio = Dio(BaseOptions(baseUrl: 'http://test.local/api'));
      dio.httpClientAdapter = FakeHttpAdapter(handler);
      return ApiClient(
        dio: dio,
        tokenStorage: createTokenStorage(store),
        onSessionExpired: () => sessionExpiredCalled = true,
        publicApiKey: publicApiKey,
      );
    }

    test('attaches the stored bearer token', () async {
      store['token'] = 'abc123';
      String? seenAuth;
      final client = buildClient((options) async {
        seenAuth = options.headers['Authorization'] as String?;
        return _jsonBody({'ok': true}, 200);
      });

      final res = await client.get('/v1/me');
      expect(res.data, {'ok': true});
      expect(seenAuth, 'Bearer abc123');
    });

    test('attaches the public API key to public feed requests', () async {
      String? seenApiKey;
      String? seenAuth;
      final client = buildClient((options) async {
        seenApiKey = options.headers['X-API-Key'] as String?;
        seenAuth = options.headers['Authorization'] as String?;
        return _jsonBody({'ok': true}, 200);
      }, publicApiKey: 'demo-key');

      await client.get('/public/v1/drugs', extra: {'skipAuth': true});

      expect(seenApiKey, 'demo-key');
      expect(seenAuth, isNull);
    });

    test(
      '401 on a protected route clears the token and notifies once',
      () async {
        store['token'] = 'revoked';
        final client = buildClient(
          (_) async => _jsonBody({'message': 'Unauthenticated'}, 401),
        );

        await expectLater(
          client.get('/v1/me'),
          throwsA(
            isA<AuthException>().having(
              (e) => e.isUnauthorized,
              'isUnauthorized',
              isTrue,
            ),
          ),
        );
        expect(store['token'], isNull);
        expect(sessionExpiredCalled, isTrue);
      },
    );

    test('401 on /login stays an ApiException and keeps the session callback silent', () async {
      final client = buildClient(
        (_) async => _jsonBody({'message': 'Invalid credentials'}, 401),
      );

      await expectLater(
        client.post('/v1/login', data: {'email': 'a@b.c'}),
        throwsA(isA<ApiException>()),
      );
      expect(sessionExpiredCalled, isFalse);
    });

    test('422 surfaces flattened Laravel field errors exactly once', () async {
      final client = buildClient(
        (_) async => _jsonBody({
          'message': 'The given data was invalid.',
          'errors': {
            'items': ['Insufficient stock for drug 9'],
          },
        }, 422),
      );

      try {
        await client.post('/v1/sales', data: {});
        fail('expected ApiException');
      } on ApiException catch (e) {
        expect(e.isValidationError, isTrue);
        expect(e.fieldErrors['items'], contains('Insufficient stock'));
        expect(userMessageOf(e), contains('Insufficient stock'));
      }
    });

    test('connection failure maps to a typed NetworkException', () async {
      final client = buildClient(
        (_) async => throw Exception('Connection failed'),
      );

      await expectLater(
        client.get('/v1/drugs'),
        throwsA(
          isA<NetworkException>().having(
            (e) => e.code,
            'code',
            'NO_CONNECTION',
          ),
        ),
      );
    });
  });
}
