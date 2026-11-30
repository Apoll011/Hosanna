import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:crypto/crypto.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:dio/dio.dart';
import 'package:package_info_plus/package_info_plus.dart';

const String kSentinelVisitorIdPrefsKey = 'hosanna_sentinel_visitor_id';

String generateSentinelVisitorId() {
  final random = Random.secure();
  return List<int>.generate(
    10,
    (_) => random.nextInt(256),
  ).map((byte) => byte.toRadixString(16).padLeft(2, '0')).join();
}

class SentinelClient {
  SentinelClient({
    required this.visitorId,
    required this.identifyUrl,
    Dio? identifyDio,
  }) : _identifyDio = identifyDio ?? Dio();

  final String visitorId;
  final String identifyUrl;
  final Dio _identifyDio;
  String? _requestId;
  DateTime? _identifyExpiresAt;
  Future<void>? _identifyInFlight;

  Future<void> identify() async {
    final expiresAt = _identifyExpiresAt;
    if (_requestId != null &&
        (expiresAt == null || DateTime.now().isBefore(expiresAt))) {
      return;
    }
    final pending = _identifyInFlight;
    if (pending != null) return pending;
    final future = _sendIdentify();
    _identifyInFlight = future;
    try {
      await future;
    } finally {
      if (identical(_identifyInFlight, future)) _identifyInFlight = null;
    }
  }

  Future<void> _sendIdentify() async {
    final requestId = _newRequestId();
    final components = await _nativeComponents();
    Object? lastError;
    for (var attempt = 0; attempt < 3; attempt++) {
      try {
        final response = await _identifyDio.post<dynamic>(
          '${identifyUrl.replaceFirst(RegExp(r'/+$'), '')}/identify',
          data: {
            'visitorId': visitorId,
            'requestId': requestId,
            'confidence': 0.52,
            'components': components,
            'url': 'flutter://identify',
            'incognito': false,
          },
          options: Options(
            headers: const {'Content-Type': 'application/json'},
            receiveTimeout: const Duration(seconds: 3),
            sendTimeout: const Duration(seconds: 3),
          ),
        );
        _requestId = requestId;
        _identifyExpiresAt = _readExpiry(response.data);
        return;
      } catch (error) {
        lastError = error;
        if (error is DioException) {
          final status = error.response?.statusCode;
          if (status != null && status != 429 && status < 500) break;
        }
        if (attempt < 2) {
          await Future<void>.delayed(
            Duration(milliseconds: 400 + attempt * 200),
          );
        }
      }
    }
    Error.throwWithStackTrace(
      StateError('Sentinel identification failed: $lastError'),
      StackTrace.current,
    );
  }

  Map<String, dynamic> headers() => {
    'X-Sentinel-Visitor-Id': visitorId,
    'X-Sentinel-Request-Id': ?_requestId,
  };

  DateTime? _readExpiry(Object? body) {
    if (body is! Map) return null;
    final raw = body['expiresAt'];
    if (raw is num) {
      final value = raw.toInt();
      return DateTime.fromMillisecondsSinceEpoch(
        value < 100000000000 ? value * 1000 : value,
        isUtc: true,
      );
    }
    if (raw is String) return DateTime.tryParse(raw)?.toUtc();
    return null;
  }

  Future<Map<String, dynamic>> _nativeComponents() async {
    var locale = 'en';
    var timezone = '';
    try {
      locale = Platform.localeName;
    } catch (_) {}
    try {
      timezone = DateTime.now().timeZoneName;
    } catch (_) {}
    final components = <String, dynamic>{
      'clientRuntime': 'flutter',
      'platform': Platform.operatingSystem,
      'language': locale,
      'languages': [locale],
      'locale': locale,
      'timezone': timezone,
      'timezoneOffset': DateTime.now().timeZoneOffset.inMinutes * -1,
      'touchSupport': true,
      'maxTouchPoints': Platform.isIOS ? 5 : 10,
      'userAgent': 'Hosanna Flutter',
    };
    try {
      final view = ui.PlatformDispatcher.instance.views.first;
      components['screenResolution'] =
          '${(view.physicalSize.width / view.devicePixelRatio).round()}x'
          '${(view.physicalSize.height / view.devicePixelRatio).round()}';
      components['pixelRatio'] = view.devicePixelRatio;
    } catch (_) {}
    try {
      final info = DeviceInfoPlugin();
      if (Platform.isAndroid) {
        final device = await info.androidInfo;
        components['deviceModel'] = device.model;
        components['osVersion'] = device.version.release;
      } else if (Platform.isIOS) {
        final device = await info.iosInfo;
        components['deviceModel'] = device.utsname.machine;
        components['osVersion'] = device.systemVersion;
      }
    } catch (_) {}
    try {
      components['appVersion'] = (await PackageInfo.fromPlatform()).version;
    } catch (_) {}
    return components;
  }

  static String _newRequestId() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    final hex = bytes
        .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
        .join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
  }
}

class SentinelInterceptor extends Interceptor {
  SentinelInterceptor({required this.client, required this.dio});

  final SentinelClient client;
  final Dio dio;

  static const _powRetryKey = 'sentinel_pow_retry';

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (!options.path.startsWith('/api/auth/')) {
      handler.next(options);
      return;
    }
    try {
      await client.identify();
      options.headers.addAll(client.headers());
      handler.next(options);
    } catch (error) {
      handler.reject(
        DioException(
          requestOptions: options,
          error: error,
          message: 'Sentinel device identification failed.',
        ),
      );
    }
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) async {
    try {
      final retry = await _retryChallenge(response);
      if (retry == null) {
        handler.next(response);
      } else {
        handler.resolve(retry);
      }
    } catch (error) {
      handler.reject(
        DioException(
          requestOptions: response.requestOptions,
          response: response,
          error: error,
          message: 'Sentinel proof-of-work challenge failed.',
        ),
      );
    }
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final response = err.response;
    if (response == null) {
      handler.next(err);
      return;
    }
    try {
      final retry = await _retryChallenge(response);
      if (retry == null) {
        handler.next(err);
      } else {
        handler.resolve(retry);
      }
    } catch (retryError) {
      handler.next(
        DioException(
          requestOptions: err.requestOptions,
          response: response,
          error: retryError,
          message: 'Sentinel proof-of-work challenge failed.',
        ),
      );
    }
  }

  Future<Response<dynamic>?> _retryChallenge(Response<dynamic> response) async {
    final options = response.requestOptions;
    final retryCount = options.extra[_powRetryKey] as int? ?? 0;
    if (response.statusCode != 423 || retryCount >= 2) {
      return null;
    }
    final challenge =
        _header(response.headers, 'X-Sentinel-PoW-Challenge') ??
        _header(response.headers, 'X-PoW-Challenge');
    if (challenge == null) return null;
    final decoded = jsonDecode(utf8.decode(base64.decode(challenge)));
    if (decoded is! Map ||
        decoded['nonce'] is! String ||
        decoded['difficulty'] is! num) {
      return null;
    }
    final solution = await _solve(
      decoded['nonce'] as String,
      (decoded['difficulty'] as num).toInt(),
    );
    final headers = Map<String, dynamic>.from(options.headers);
    headers.addAll(client.headers());
    headers['X-Sentinel-PoW-Solution'] = base64.encode(
      utf8.encode(jsonEncode(solution)),
    );
    return dio.fetch<dynamic>(
      options.copyWith(
        headers: headers,
        extra: {...options.extra, _powRetryKey: retryCount + 1},
        validateStatus: (status) =>
            status != null && (status < 300 || status == 423),
      ),
    );
  }

  static String? _header(Headers headers, String name) {
    final value = headers.value(name);
    return value == null || value.trim().isEmpty ? null : value.trim();
  }

  static Future<Map<String, Object>> _solve(
    String nonce,
    int difficulty,
  ) async {
    if (difficulty < 0 || difficulty > 256) {
      throw const FormatException('Invalid Sentinel challenge difficulty.');
    }
    for (var counter = 0; counter <= 100000000; counter++) {
      final digest = sha256.convert(utf8.encode('$nonce:$counter')).toString();
      if (_hasLeadingZeroBits(digest, difficulty)) {
        return {'nonce': nonce, 'counter': counter};
      }
      if (counter > 0 && counter % 1000 == 0) {
        await Future<void>.delayed(Duration.zero);
      }
    }
    throw StateError('Sentinel challenge exceeded the solve limit.');
  }

  static bool _hasLeadingZeroBits(String hex, int bits) {
    final fullNibbles = bits ~/ 4;
    final remainingBits = bits % 4;
    for (var index = 0; index < fullNibbles; index++) {
      if (hex[index] != '0') return false;
    }
    if (remainingBits == 0) return true;
    final nibble = int.parse(hex[fullNibbles], radix: 16);
    return nibble < (1 << (4 - remainingBits));
  }
}
