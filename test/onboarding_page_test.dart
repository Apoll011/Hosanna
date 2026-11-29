import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hosanna/core/auth/auth_session.dart';
import 'package:hosanna/core/auth/session_store.dart';
import 'package:hosanna/core/config/app_config.dart';
import 'package:hosanna/core/network/api_client.dart';
import 'package:hosanna/core/network/api_exception.dart';
import 'package:hosanna/features/auth/data/auth_repository.dart';
import 'package:hosanna/features/auth/domain/auth_controller.dart';
import 'package:hosanna/features/onboarding/presentation/onboarding_page.dart';
import 'package:hosanna/features/setup/data/setup_controller.dart';
import 'package:hosanna/l10n/generated/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Route {
  const _Route({this.statusCode = 200, this.body = const {}});

  const _Route.offline()
      : statusCode = 0,
        body = null;

  final int statusCode;
  final Object? body;

  bool get isOffline => statusCode == 0;
}

class _RouteAdapter implements HttpClientAdapter {
  _RouteAdapter(this.routes);

  final Map<String, _Route> routes;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final route = routes.entries
        .where((e) => options.path.endsWith(e.key))
        .map((e) => e.value)
        .firstOrNull;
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
}

class _AuthenticatedController extends AuthController {
  _AuthenticatedController(
    _RouteAdapter adapter, {
    bool emailVerified = true,
  }) : super(
          AuthRepository(
            Dio(BaseOptions(baseUrl: 'https://auth.example.com'))
              ..httpClientAdapter = adapter,
          ),
          SessionStore(),
          TokenStore()..update('valid-token'),
          const AppConfig(
            apiBaseUrl: 'https://api.example.com',
            authBaseUrl: 'https://auth.example.com',
            turnstileUrl: '',
            origin: 'http://localhost',
          ),
        ) {
    state = AuthState(
      status: AuthStatus.authenticated,
      session: AuthSession(
        user: AuthUser(
          id: 'u1',
          name: 'Ana',
          email: 'ana@example.com',
          emailVerified: emailVerified,
        ),
        sessionToken: 'valid-token',
      ),
    );
  }
}

class _FakeSetupController extends SetupController {
  _FakeSetupController() : super(_InMemoryPrefs());

  @override
  Future<void> rememberInviteRole(String? role) async {}
}

class _InMemoryPrefs implements SharedPreferences {
  final Map<String, Object> _data = {};

  @override
  bool? getBool(String key) => _data[key] as bool?;

  @override
  Future<bool> setBool(String key, bool value) async {
    _data[key] = value;
    return true;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> _pumpOnboarding(
  WidgetTester tester,
  _AuthenticatedController controller,
) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authControllerProvider.overrideWith((_) => controller),
        setupControllerProvider.overrideWith((_) => _FakeSetupController()),
      ],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('en'),
        home: OnboardingPage(),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}

void main() {
  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
  });

  group('AuthRepository.listUserInvitations', () {
    test('parses direct array response from Better Auth', () async {
      final adapter = _RouteAdapter({
        '/api/auth/organization/list-user-invitations': const _Route(
          body: [
            {
              'id': 'inv-1',
              'email': 'ana@example.com',
              'role': 'musician',
              'organizationId': 'org-1',
              'organizationName': 'Grace Church',
              'inviterId': 'u-admin',
              'teamId': null,
              'status': 'pending',
              'expiresAt': '2030-01-02T00:00:00.000Z',
              'createdAt': '2026-11-29T00:00:00.000Z',
            },
          ],
        ),
      });
      final repo = AuthRepository(
        Dio(BaseOptions(baseUrl: 'https://auth.example.com'))
          ..httpClientAdapter = adapter,
      );

      final invites = await repo.listUserInvitations();

      expect(invites, hasLength(1));
      expect(invites.first.id, 'inv-1');
      expect(invites.first.organizationName, 'Grace Church');
      expect(invites.first.role, 'musician');
    });

    test('throws ApiException on 403 email verification required', () async {
      final adapter = _RouteAdapter({
        '/api/auth/organization/list-user-invitations': const _Route(
          statusCode: 403,
          body: {
            'code': 'EMAIL_VERIFICATION_REQUIRED_FOR_INVITATION',
            'message': 'Email verification required to view or list invitations',
          },
        ),
      });
      final repo = AuthRepository(
        Dio(BaseOptions(baseUrl: 'https://auth.example.com'))
          ..httpClientAdapter = adapter,
      );

      await expectLater(
        repo.listUserInvitations(),
        throwsA(
          isA<ApiException>()
              .having(
                (e) => e.code,
                'code',
                'EMAIL_VERIFICATION_REQUIRED_FOR_INVITATION',
              )
              .having((e) => e.statusCode, 'statusCode', 403),
        ),
      );
    });
  });

  group('OnboardingPage', () {
    testWidgets('shows pending invitations and accepts an invitation', (tester) async {
      final adapter = _RouteAdapter({
        '/api/auth/organization/list-user-invitations': const _Route(
          body: [
            {
              'id': 'inv-1',
              'email': 'ana@example.com',
              'role': 'musician',
              'organizationId': 'org-1',
              'organizationName': 'Grace Church',
              'inviterId': 'u-admin',
              'status': 'pending',
              'expiresAt': '2030-01-02T00:00:00.000Z',
              'createdAt': '2026-11-29T00:00:00.000Z',
            },
          ],
        ),
        '/api/auth/organization/accept-invitation': const _Route(body: {}),
        '/api/auth/organization/get-full-organization': const _Route(
          body: {
            'id': 'org-1',
            'name': 'Grace Church',
            'slug': 'grace',
            'members': [
              {'userId': 'u1', 'role': 'musician'},
            ],
          },
        ),
        '/api/billing/entitlement': const _Route(body: {'entitled': true}),
      });
      final controller = _AuthenticatedController(adapter);

      await _pumpOnboarding(tester, controller);

      expect(find.text('Grace Church'), findsOneWidget);
      expect(find.text('Accept'), findsOneWidget);

      await tester.ensureVisible(find.text('Accept'));
      await tester.tap(find.text('Accept'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(controller.state.organization?.id, 'org-1');
      expect(controller.state.memberRole, 'musician');
    });

    testWidgets('shows empty state when user has no invitations', (tester) async {
      final adapter = _RouteAdapter({
        '/api/auth/organization/list-user-invitations': const _Route(body: []),
      });
      final controller = _AuthenticatedController(adapter);

      await _pumpOnboarding(tester, controller);

      expect(find.text('No pending invitations'), findsOneWidget);
      expect(find.text('Something went wrong'), findsNothing);
    });

    testWidgets('shows email verification state for unverified user instead of generic error',
        (tester) async {
      final adapter = _RouteAdapter({});
      final controller = _AuthenticatedController(adapter, emailVerified: false);

      await _pumpOnboarding(tester, controller);

      expect(find.text('Verify your email'), findsOneWidget);
      expect(find.text("I've verified"), findsOneWidget);
      expect(find.text('Resend verification email'), findsOneWidget);
      expect(find.text('Something went wrong'), findsNothing);
    });

    testWidgets('shows email verification state when server returns 403 EMAIL_VERIFICATION_REQUIRED_FOR_INVITATION',
        (tester) async {
      final adapter = _RouteAdapter({
        '/api/auth/organization/list-user-invitations': const _Route(
          statusCode: 403,
          body: {
            'code': 'EMAIL_VERIFICATION_REQUIRED_FOR_INVITATION',
            'message': 'Email verification required',
          },
        ),
      });
      final controller = _AuthenticatedController(adapter, emailVerified: true);

      await _pumpOnboarding(tester, controller);

      expect(find.text('Verify your email'), findsOneWidget);
      expect(find.text('Something went wrong'), findsNothing);
    });

    testWidgets('shows server error message on network failure', (tester) async {
      final adapter = _RouteAdapter({
        '/api/auth/organization/list-user-invitations': const _Route.offline(),
      });
      final controller = _AuthenticatedController(adapter);

      await _pumpOnboarding(tester, controller);

      expect(find.text('Try again'), findsOneWidget);
      expect(find.text('Something went wrong'), findsNothing);
    });

    testWidgets('signs out on 401 unauthorized from listUserInvitations', (tester) async {
      final adapter = _RouteAdapter({
        '/api/auth/organization/list-user-invitations': const _Route(
          statusCode: 401,
          body: {'message': 'Unauthorized'},
        ),
        '/api/auth/sign-out': const _Route(body: {}),
      });
      final controller = _AuthenticatedController(adapter);

      await _pumpOnboarding(tester, controller);

      expect(controller.state.status, AuthStatus.unauthenticated);
    });
  });
}
