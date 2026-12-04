import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:cookie_jar/cookie_jar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hosanna/app/providers.dart';
import 'package:hosanna/core/auth/app_check_service.dart';
import 'package:hosanna/core/auth/auth_session.dart';
import 'package:hosanna/core/auth/captcha_required_exception.dart';
import 'package:hosanna/core/auth/session_store.dart';
import 'package:hosanna/core/config/app_config.dart';
import 'package:hosanna/core/network/api_client.dart';
import 'package:hosanna/core/network/api_exception.dart';
import 'package:hosanna/features/auth/data/auth_repository.dart';
import 'package:hosanna/features/auth/domain/auth_controller.dart';
import 'package:hosanna/features/auth/presentation/auth_ui_utils.dart';
import 'package:hosanna/features/auth/presentation/sign_up_page.dart';
import 'package:hosanna/l10n/generated/app_localizations.dart';

class _Route {
  const _Route({this.statusCode = 200, this.body = const {}});

  const _Route.offline() : statusCode = 0, body = null;

  final int statusCode;
  final Object? body;

  bool get isOffline => statusCode == 0;
}

class _RouteAdapter implements HttpClientAdapter {
  _RouteAdapter(this.routes, {this.sequences = const {}});

  final Map<String, _Route> routes;
  final Map<String, List<_Route>> sequences;
  final List<RequestOptions> requests = [];
  final Map<String, int> _sequenceIndexes = {};

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final sequence = sequences.entries
        .where((e) => options.path.endsWith(e.key))
        .map((e) => MapEntry(e.key, e.value))
        .firstOrNull;
    final route = sequence == null
        ? routes.entries
              .where((e) => options.path.endsWith(e.key))
              .map((e) => e.value)
              .firstOrNull
        : sequence.value[_sequenceIndexes
              .update(sequence.key, (index) => index + 1, ifAbsent: () => 0)
              .clamp(0, sequence.value.length - 1)];
    if (route == null) {
      return ResponseBody.fromString(
        jsonEncode({'message': 'No route for ${options.path}'}),
        404,
        headers: _jsonHeaders,
      );
    }
    if (route.isOffline) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'offline',
      );
    }
    return ResponseBody.fromString(
      jsonEncode(route.body),
      route.statusCode,
      headers: _jsonHeaders,
    );
  }

  @override
  void close({bool force = false}) {}

  static const Map<String, List<String>> _jsonHeaders = {
    Headers.contentTypeHeader: [Headers.jsonContentType],
  };

  RequestOptions request(String pathSuffix) =>
      requests.lastWhere((r) => r.path.endsWith(pathSuffix));

  Map<String, dynamic> body(String pathSuffix) {
    final data = request(pathSuffix).data;
    if (data is Map) return Map<String, dynamic>.from(data);
    return Map<String, dynamic>.from(jsonDecode(data as String) as Map);
  }
}

AppConfig _config({String turnstileUrl = 'https://auth.example.com/captcha'}) =>
    AppConfig(
      apiBaseUrl: 'https://api.example.com',
      authBaseUrl: 'https://auth.example.com',
      turnstileUrl: turnstileUrl,
      origin: 'http://localhost',
    );

Dio _dio(_RouteAdapter adapter) {
  final dio = Dio(BaseOptions(baseUrl: 'https://auth.example.com'))
    ..httpClientAdapter = adapter;
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        final captcha = options.extra[kCaptchaTokenExtraKey];
        if (captcha is String && captcha.isNotEmpty) {
          options.headers['x-captcha-response'] = captcha;
        }
        final appCheck = options.extra[kAppCheckTokenExtraKey];
        if (appCheck is String && appCheck.isNotEmpty) {
          options.headers['x-firebase-appcheck'] = appCheck;
        }
        handler.next(options);
      },
    ),
  );
  return dio;
}

class _FakeAppCheckService extends AppCheckService {
  _FakeAppCheckService(this.token);

  final String? token;

  @override
  Future<String?> getToken() async => token;
}

AuthController _controller(
  _RouteAdapter adapter, {
  String turnstileUrl = 'https://auth.example.com/captcha',
  TokenStore? tokenStore,
  AppCheckService? appCheck,
}) {
  return AuthController(
    AuthRepository(_dio(adapter)),
    SessionStore(),
    tokenStore ?? TokenStore(),
    _config(turnstileUrl: turnstileUrl),
    appCheck: appCheck,
  );
}

void main() {
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  group('Session & invitation deserialization', () {
    test('handles nested dynamic maps in AuthSession.fromJson', () {
      final raw = <String, dynamic>{
        'session': <dynamic, dynamic>{
          'token': 'tok-123',
          'activeOrganizationId': 'org-1',
          'expiresAt': '2030-01-01T00:00:00.000Z',
          'fcm': 'fcm-abc',
          'notify': false,
        },
        'user': <dynamic, dynamic>{
          'id': 'user-1',
          'name': 'Ana',
          'email': 'ana@example.com',
          'emailVerified': false,
        },
        'organization': <dynamic, dynamic>{
          'id': 'org-1',
          'name': 'Grace Church',
          'slug': 'grace',
        },
      };

      final session = AuthSession.fromJson(raw);

      expect(session.sessionToken, 'tok-123');
      expect(session.hasValidToken, isTrue);
      expect(session.isExpired, isFalse);
      expect(session.activeOrganizationId, 'org-1');
      expect(session.user.id, 'user-1');
      expect(session.user.emailVerified, isFalse);
      expect(session.organization?.name, 'Grace Church');
      expect(session.fcm, 'fcm-abc');
      expect(session.notify, isFalse);
    });

    test(
      'round-trips activeOrganizationId and expiresAt through toJson/fromJson',
      () {
        final expires = DateTime.utc(2030, 5, 1, 12, 0);
        final original = AuthSession(
          user: const AuthUser(
            id: 'u1',
            name: 'Ana',
            email: 'ana@example.com',
            emailVerified: true,
          ),
          sessionToken: 'tok-roundtrip',
          activeOrganizationId: 'org-9',
          organization: const Organization(
            id: 'org-9',
            name: 'Church',
            slug: 'church',
          ),
          expiresAt: expires,
          fcm: 'fcm-1',
          notify: false,
        );

        final restored = AuthSession.fromJson(
          jsonDecode(jsonEncode(original.toJson())) as Map<String, dynamic>,
        );

        expect(restored.sessionToken, 'tok-roundtrip');
        expect(restored.activeOrganizationId, 'org-9');
        expect(restored.expiresAt, expires);
        expect(restored.organization?.slug, 'church');
        expect(restored.fcm, 'fcm-1');
        expect(restored.notify, isFalse);
      },
    );

    test(
      'treats missing or null token as invalid and detects expired sessions',
      () {
        final noToken = AuthSession.fromJson({
          'token': null,
          'user': {'id': 'u1', 'name': 'Ana', 'email': 'ana@example.com'},
        });
        expect(noToken.sessionToken, isEmpty);
        expect(noToken.hasValidToken, isFalse);

        final expired = AuthSession.fromJson({
          'session': {'token': 'tok', 'expiresAt': '2020-01-01T00:00:00.000Z'},
          'user': {'id': 'u1', 'name': 'Ana', 'email': 'ana@example.com'},
        });
        expect(expired.isExpired, isTrue);
      },
    );

    test(
      'OrganizationInvitation.fromJson handles nullable fields and nested org',
      () {
        final inv = OrganizationInvitation.fromJson({
          'id': 'inv-1',
          'email': 'ana@example.com',
          'role': null,
          'organizationId': 'org-1',
          'organization': <dynamic, dynamic>{'name': 'Bethel'},
          'inviterId': null,
          'teamId': null,
          'status': null,
          'expiresAt': '2030-01-02T00:00:00.000Z',
          'createdAt': null,
        });

        expect(inv.id, 'inv-1');
        expect(inv.role, 'member');
        expect(inv.organizationName, 'Bethel');
        expect(inv.inviterId, '');
        expect(inv.teamId, isNull);
        expect(inv.status, 'pending');
        expect(inv.expiresAt, '2030-01-02T00:00:00.000Z');
        expect(inv.createdAt, '');
      },
    );
  });

  group('Registration & explicit sign-in', () {
    test('signUp skips Turnstile and sends x-firebase-appcheck when App Check is available', () async {
      final adapter = _RouteAdapter({
        '/api/auth/sign-up/email': const _Route(
          body: {
            'token': null,
            'user': {
              'id': 'u-new',
              'name': 'Ana',
              'email': 'ana@example.com',
              'emailVerified': false,
            },
          },
        ),
        '/api/auth/sign-in/email': const _Route(
          body: {
            'redirect': false,
            'token': 'appcheck-session-token',
            'user': {
              'id': 'u-new',
              'name': 'Ana',
              'email': 'ana@example.com',
              'emailVerified': false,
            },
          },
        ),
        '/api/auth/organization/get-full-organization': const _Route(body: {}),
        '/api/auth/organization/list': const _Route(body: []),
      });
      final controller = _controller(
        adapter,
        appCheck: _FakeAppCheckService('appcheck-jwt'),
      );
      var signInCaptchaRequested = 0;

      await controller.signUp(
        name: 'Ana',
        email: 'ana@example.com',
        password: 'password123',
        requestSignInCaptcha: () async {
          signInCaptchaRequested++;
          return 'should-not-be-called';
        },
      );

      expect(signInCaptchaRequested, 0);
      expect(
        adapter
            .request('/api/auth/sign-up/email')
            .headers['x-firebase-appcheck'],
        'appcheck-jwt',
      );
      expect(
        adapter
            .request('/api/auth/sign-up/email')
            .headers['x-captcha-response'],
        isNull,
      );
      expect(
        adapter
            .request('/api/auth/sign-in/email')
            .headers['x-firebase-appcheck'],
        'appcheck-jwt',
      );
      expect(controller.state.status, AuthStatus.authenticated);
      expect(controller.state.session?.sessionToken, 'appcheck-session-token');
    });

    test('signIn skips Turnstile and sends x-firebase-appcheck when App Check is available', () async {
      final adapter = _RouteAdapter({
        '/api/auth/sign-in/email': const _Route(
          body: {
            'redirect': false,
            'token': 'appcheck-signin-token',
            'user': {
              'id': 'u1',
              'name': 'Ana',
              'email': 'ana@example.com',
              'emailVerified': true,
            },
          },
        ),
        '/api/auth/organization/get-full-organization': const _Route(body: {}),
        '/api/auth/organization/list': const _Route(body: []),
      });
      final controller = _controller(
        adapter,
        appCheck: _FakeAppCheckService('appcheck-jwt'),
      );

      await controller.signIn(
        email: 'ana@example.com',
        password: 'password123',
      );

      expect(
        adapter
            .request('/api/auth/sign-in/email')
            .headers['x-firebase-appcheck'],
        'appcheck-jwt',
      );
      expect(
        adapter
            .request('/api/auth/sign-in/email')
            .headers['x-captcha-response'],
        isNull,
      );
      expect(controller.state.status, AuthStatus.authenticated);
    });

    test(
      'signIn retries verification failure with a fresh captcha token',
      () async {
        final adapter = _RouteAdapter(
          {
            '/api/auth/organization/get-full-organization': const _Route(
              body: {},
            ),
            '/api/auth/organization/list': const _Route(body: []),
          },
          sequences: {
            '/api/auth/sign-in/email': [
              const _Route(
                statusCode: 403,
                body: {
                  'message': 'Captcha verification failed',
                  'code': 'VERIFICATION_FAILED',
                },
              ),
              const _Route(
                body: {
                  'token': 'fresh-session-token',
                  'user': {
                    'id': 'u1',
                    'name': 'Ana',
                    'email': 'ana@example.com',
                  },
                },
              ),
            ],
          },
        );
        final controller = _controller(adapter);
        var captchaRequests = 0;

        await controller.signIn(
          email: 'ana@example.com',
          password: 'password123',
          captchaToken: 'single-use-token',
          requestCaptcha: () async {
            captchaRequests++;
            return 'fresh-captcha-token';
          },
        );

        expect(captchaRequests, 1);
        expect(
          adapter.requests
              .where(
                (request) => request.path.endsWith('/api/auth/sign-in/email'),
              )
              .map((request) => request.headers['x-captcha-response'])
              .toList(),
          ['single-use-token', 'fresh-captcha-token'],
        );
        expect(controller.state.status, AuthStatus.authenticated);
        expect(controller.state.session?.sessionToken, 'fresh-session-token');
      },
    );

    test('signUp sends termsAcceptedVersion and handles autoSignIn: false via explicit signIn', () async {
      final adapter = _RouteAdapter(
        {
          '/api/auth/sign-up/email': const _Route(
            body: {
              'token': null,
              'user': {
                'id': 'u-new',
                'name': 'Ana',
                'email': 'ana@example.com',
                'emailVerified': false,
              },
            },
          ),
          '/api/auth/organization/get-full-organization': const _Route(
            body: {},
          ),
          '/api/auth/organization/list': const _Route(body: []),
        },
        sequences: {
          '/api/auth/sign-in/email': [
            const _Route(
              statusCode: 403,
              body: {
                'message': 'Captcha verification failed',
                'code': 'VERIFICATION_FAILED',
              },
            ),
            const _Route(
              body: {
                'redirect': false,
                'token': 'fresh-session-token',
                'user': {
                  'id': 'u-new',
                  'name': 'Ana',
                  'email': 'ana@example.com',
                  'emailVerified': false,
                },
              },
            ),
          ],
        },
      );
      final tokenStore = TokenStore();
      final controller = _controller(adapter, tokenStore: tokenStore);
      var signInCaptchaRequested = 0;

      await controller.signUp(
        name: 'Ana',
        email: 'ana@example.com',
        password: 'password123',
        captchaToken: 'captcha-signup',
        requestSignInCaptcha: () async {
          signInCaptchaRequested++;
          return signInCaptchaRequested == 1
              ? 'captcha-signin'
              : 'captcha-signin-retry';
        },
      );

      expect(signInCaptchaRequested, 2);
      expect(
        adapter.body('/api/auth/sign-up/email')['termsAcceptedVersion'],
        kCurrentTermsVersion,
      );
      expect(
        adapter
            .request('/api/auth/sign-up/email')
            .headers['x-captcha-response'],
        'captcha-signup',
      );
      expect(
        adapter.requests
            .where(
              (request) => request.path.endsWith('/api/auth/sign-in/email'),
            )
            .map((request) => request.headers['x-captcha-response'])
            .toList(),
        ['captcha-signin', 'captcha-signin-retry'],
      );
      expect(controller.state.status, AuthStatus.authenticated);
      expect(controller.state.session?.sessionToken, 'fresh-session-token');
      expect(tokenStore.token, 'fresh-session-token');
      expect(await SessionStore().readToken(), 'fresh-session-token');
    });

    test(
      'signUp applies session directly when server returns a token',
      () async {
        final adapter = _RouteAdapter({
          '/api/auth/sign-up/email': const _Route(
            body: {
              'token': 'auto-token',
              'user': {
                'id': 'u-new',
                'name': 'Ana',
                'email': 'ana@example.com',
                'emailVerified': false,
              },
            },
          ),
          '/api/auth/organization/get-full-organization': const _Route(
            body: {},
          ),
          '/api/auth/organization/list': const _Route(body: []),
        });
        final controller = _controller(adapter);
        var signInCaptchaRequested = 0;

        await controller.signUp(
          name: 'Ana',
          email: 'ana@example.com',
          password: 'password123',
          captchaToken: 'captcha-signup',
          requestSignInCaptcha: () async {
            signInCaptchaRequested++;
            return 'unused';
          },
        );

        expect(signInCaptchaRequested, 0);
        expect(controller.state.status, AuthStatus.authenticated);
        expect(controller.state.session?.sessionToken, 'auto-token');
      },
    );

    test('throws CaptchaRequiredException and never hits server when Turnstile is cancelled', () async {
      final adapter = _RouteAdapter({});
      final controller = _controller(adapter);

      await expectLater(
        controller.signUp(
          name: 'Ana',
          email: 'ana@example.com',
          password: 'password123',
          captchaToken: null,
        ),
        throwsA(
          isA<CaptchaRequiredException>().having(
            (e) => e.cancelled,
            'cancelled',
            isTrue,
          ),
        ),
      );
      expect(adapter.requests, isEmpty);
      expect(controller.state.status, isNot(AuthStatus.authenticated));
    });

    test('does not authenticate when explicit signIn captcha is cancelled after signUp', () async {
      final adapter = _RouteAdapter({
        '/api/auth/sign-up/email': const _Route(
          body: {
            'token': null,
            'user': {
              'id': 'u-new',
              'name': 'Ana',
              'email': 'ana@example.com',
              'emailVerified': false,
            },
          },
        ),
      });
      final controller = _controller(adapter);

      await expectLater(
        controller.signUp(
          name: 'Ana',
          email: 'ana@example.com',
          password: 'password123',
          captchaToken: 'captcha-signup',
          requestSignInCaptcha: () async => null,
        ),
        throwsA(isA<CaptchaRequiredException>()),
      );
      expect(controller.state.status, isNot(AuthStatus.authenticated));
      expect(await SessionStore().readToken(), isNull);
    });

    test(
      'surfaces server-side registration rejection as ApiException',
      () async {
        final adapter = _RouteAdapter({
          '/api/auth/sign-up/email': const _Route(
            statusCode: 400,
            body: {
              'message': 'Password too short',
              'code': 'PASSWORD_TOO_SHORT',
            },
          ),
        });
        final controller = _controller(adapter);

        await expectLater(
          controller.signUp(
            name: 'Ana',
            email: 'ana@example.com',
            password: 'short',
            captchaToken: 'captcha-signup',
          ),
          throwsA(
            isA<ApiException>()
                .having((e) => e.code, 'code', 'PASSWORD_TOO_SHORT')
                .having((e) => e.statusCode, 'statusCode', 400),
          ),
        );
        expect(controller.state.status, isNot(AuthStatus.authenticated));
      },
    );

    test('rejects unexpected non-map sign-up response', () async {
      final adapter = _RouteAdapter({
        '/api/auth/sign-up/email': const _Route(body: 'not-a-map'),
      });
      final repo = AuthRepository(_dio(adapter));

      await expectLater(
        repo.signUp(
          name: 'Ana',
          email: 'ana@example.com',
          password: 'password123',
        ),
        throwsA(isA<ApiException>()),
      );
    });
  });

  group('Session lifecycle', () {
    test('registerPushDevice sends the FID field', () async {
      final adapter = _RouteAdapter({
        '/api/notifications/devices': const _Route(body: {'device': {}}),
      });

      await AuthRepository(_dio(adapter))
          .registerPushDevice(fid: 'fid-123', enabled: true, platform: 'ios');

      expect(adapter.request('/api/notifications/devices').method, 'POST');
      expect(adapter.body('/api/notifications/devices'), {
        'fid': 'fid-123',
        'enabled': true,
        'platform': 'ios',
        'appId': 'musician',
      });

      await AuthRepository(_dio(adapter)).disablePushDevice(fid: 'fid-123');

      expect(adapter.request('/api/notifications/devices').method, 'DELETE');
      expect(adapter.body('/api/notifications/devices'), {
        'fid': 'fid-123',
        'enabled': false,
      });
    });

    test('push device operations require exactly one identifier', () async {
      final repository = AuthRepository(_dio(_RouteAdapter({})));

      await expectLater(repository.registerPushDevice(), throwsArgumentError);
      await expectLater(
        repository.disablePushDevice(fid: 'fid', token: 'legacy-token'),
        throwsArgumentError,
      );
    });

    test(
      'signOut clears persisted auth cookies after server success',
      () async {
        final cookieJar = CookieJar();
        final uri = Uri.parse('https://auth.example.com');
        await cookieJar.saveFromResponse(uri, [Cookie('hosanna', 'session')]);
        final adapter = _RouteAdapter({'/api/auth/sign-out': const _Route()});

        await AuthRepository(_dio(adapter), cookieJar: cookieJar).signOut();

        expect(await cookieJar.loadForRequest(uri), isEmpty);
      },
    );

    test(
      'signOut clears persisted auth cookies when server is unreachable',
      () async {
        final cookieJar = CookieJar();
        final uri = Uri.parse('https://auth.example.com');
        await cookieJar.saveFromResponse(uri, [Cookie('hosanna', 'session')]);
        final adapter = _RouteAdapter({
          '/api/auth/sign-out': const _Route.offline(),
        });

        await AuthRepository(_dio(adapter), cookieJar: cookieJar).signOut();

        expect(await cookieJar.loadForRequest(uri), isEmpty);
      },
    );

    test('signIn rejects response with missing session token', () async {
      final adapter = _RouteAdapter({
        '/api/auth/sign-in/email': const _Route(
          body: {
            'token': null,
            'user': {'id': 'u1', 'name': 'Ana', 'email': 'ana@example.com'},
          },
        ),
      });
      final controller = _controller(adapter, turnstileUrl: '');

      await expectLater(
        controller.signIn(email: 'ana@example.com', password: 'password123'),
        throwsA(isA<ApiException>()),
      );
      expect(controller.state.status, isNot(AuthStatus.authenticated));
    });

    test('checkSession does not restore an expired cached session', () async {
      final store = SessionStore();
      await store.writeToken('old-token');
      await store.writeSession(
        AuthSession(
          user: const AuthUser(id: 'u1', name: 'Ana', email: 'ana@example.com'),
          sessionToken: 'old-token',
          expiresAt: DateTime.utc(2020, 1, 1),
        ),
      );
      final adapter = _RouteAdapter({
        '/api/auth/get-session': const _Route.offline(),
      });
      final controller = _controller(adapter);

      await controller.checkSession();

      expect(controller.state.status, AuthStatus.unauthenticated);
      expect(controller.state.session, isNull);
    });

    test(
      'checkSession does not restore a cached session with empty token',
      () async {
        final store = SessionStore();
        await store.writeSession(
          const AuthSession(
            user: AuthUser(id: 'u1', name: 'Ana', email: 'ana@example.com'),
            sessionToken: '',
          ),
        );
        final adapter = _RouteAdapter({
          '/api/auth/get-session': const _Route.offline(),
        });
        final controller = _controller(adapter);

        await controller.checkSession();

        expect(controller.state.status, AuthStatus.unauthenticated);
      },
    );
  });

  group('SignUpPage validation', () {
    testWidgets('enforces 8-character password minimum and terms acceptance', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1200, 1800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final adapter = _RouteAdapter({});
      final controller = _controller(adapter, turnstileUrl: '');

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appConfigProvider.overrideWithValue(_config(turnstileUrl: '')),
            authControllerProvider.overrideWith((_) => controller),
          ],
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: Locale('en'),
            home: SignUpPage(),
          ),
        ),
      );
      await tester.pump();

      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), 'Ana');
      await tester.enterText(fields.at(1), 'ana@example.com');
      await tester.enterText(fields.at(2), '1234567');
      await tester.enterText(fields.at(3), '1234567');

      await tester.ensureVisible(find.byType(FilledButton));
      await tester.tap(find.byType(FilledButton));
      await tester.pump();

      expect(
        find.descendant(
          of: find.byType(AuthErrorBanner),
          matching: find.text('Password must be at least 8 characters.'),
        ),
        findsOneWidget,
      );

      await tester.enterText(fields.at(2), '12345678');
      await tester.enterText(fields.at(3), '12345678');
      await tester.ensureVisible(find.byType(FilledButton));
      await tester.tap(find.byType(FilledButton));
      await tester.pump();

      expect(
        find.text(
          'Please accept the Terms of Service and Privacy Policy to continue.',
        ),
        findsOneWidget,
      );
      expect(adapter.requests, isEmpty);
    });
  });
}
