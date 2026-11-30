import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hosanna/core/network/sentinel_client.dart';

class _Adapter implements HttpClientAdapter {
  _Adapter(this.handle);

  final ResponseBody Function(RequestOptions options) handle;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return handle(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(
  Object body, {
  int status = 200,
  Map<String, List<String>>? headers,
}) => ResponseBody.fromString(
  jsonEncode(body),
  status,
  headers: {
    Headers.contentTypeHeader: [Headers.jsonContentType],
    ...?headers,
  },
);

void main() {
  group('SentinelClient', () {
    test('identifies before auth and attaches modern headers', () async {
      final identifyAdapter = _Adapter(
        (_) => _json({'expiresAt': 4102444800000}),
      );
      final identifyDio = Dio()..httpClientAdapter = identifyAdapter;
      final client = SentinelClient(
        visitorId: '0123456789abcdef0123',
        identifyUrl: 'https://identify.example/api/v1',
        identifyDio: identifyDio,
      );
      final authAdapter = _Adapter((_) => _json({'ok': true}));
      final authDio = Dio(BaseOptions(baseUrl: 'https://auth.example'))
        ..httpClientAdapter = authAdapter;
      authDio.interceptors.add(
        SentinelInterceptor(client: client, dio: authDio),
      );

      await authDio.post<dynamic>('/api/auth/sign-up/email', data: {});

      expect(identifyAdapter.requests, hasLength(1));
      expect(identifyAdapter.requests.single.path, endsWith('/identify'));
      final identifyBody = identifyAdapter.requests.single.data as Map;
      expect(identifyBody['visitorId'], client.visitorId);
      expect(identifyBody['url'], 'react-native://identify');
      expect(
        (identifyBody['components'] as Map)['clientRuntime'],
        'react-native',
      );
      expect(
        (identifyBody['components'] as Map).containsKey('userAgent'),
        false,
      );
      final request = authAdapter.requests.single;
      expect(request.headers['X-Sentinel-Visitor-Id'], client.visitorId);
      expect(request.headers['X-Sentinel-Request-Id'], isNotEmpty);
      expect(request.headers.containsKey('X-Visitor-Id'), isFalse);
    });

    test('does not send auth when identify cannot complete', () async {
      final identifyAdapter = _Adapter(
        (_) => _json({'message': 'not authorized'}, status: 401),
      );
      final client = SentinelClient(
        visitorId: '0123456789abcdef0123',
        identifyUrl: 'https://identify.example/api/v1',
        identifyDio: Dio()..httpClientAdapter = identifyAdapter,
      );
      final authAdapter = _Adapter((_) => _json({'ok': true}));
      final authDio = Dio(BaseOptions(baseUrl: 'https://auth.example'))
        ..httpClientAdapter = authAdapter;
      authDio.interceptors.add(
        SentinelInterceptor(client: client, dio: authDio),
      );

      await expectLater(
        authDio.post<dynamic>('/api/auth/sign-up/email', data: {}),
        throwsA(isA<DioException>()),
      );

      expect(identifyAdapter.requests, hasLength(1));
      expect(authAdapter.requests, isEmpty);
    });

    test('solves a 423 challenge and retries the auth request', () async {
      final identifyAdapter = _Adapter((_) => _json({}));
      final client = SentinelClient(
        visitorId: '0123456789abcdef0123',
        identifyUrl: 'https://identify.example/api/v1',
        identifyDio: Dio()..httpClientAdapter = identifyAdapter,
      );
      final challenge = base64.encode(
        utf8.encode(jsonEncode({'nonce': 'test', 'difficulty': 0})),
      );
      final authAdapter = _Adapter((options) {
        if ((options.extra['sentinel_pow_retry'] as int? ?? 0) == 0) {
          return _json(
            {'message': 'challenge'},
            status: 423,
            headers: {
              'X-PoW-Challenge': [challenge],
              'X-PoW-Reason': ['test'],
            },
          );
        }
        return _json({'ok': true});
      });
      final authDio = Dio(BaseOptions(baseUrl: 'https://auth.example'))
        ..httpClientAdapter = authAdapter;
      authDio.interceptors.add(
        SentinelInterceptor(client: client, dio: authDio),
      );

      final response = await authDio.post<dynamic>(
        '/api/auth/sign-in/social',
        data: {'provider': 'google'},
      );

      expect(response.statusCode, 200);
      expect(authAdapter.requests, hasLength(2));
      expect(
        authAdapter.requests.last.headers['X-Sentinel-PoW-Solution'],
        isNotEmpty,
      );
      expect(
        authAdapter.requests.last.headers['X-Sentinel-Request-Id'],
        isNotEmpty,
      );
    });
  });
}
